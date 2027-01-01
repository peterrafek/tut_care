import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'api/client/session_store.dart';
import 'core/accessibility/app_preferences.dart';
import 'core/di/di.dart';
import 'core/router/session_end_listener.dart';
import 'core/accessibility/app_preferences_cubit.dart';
import 'core/accessibility/tap_guard.dart';
import 'core/accessibility/tc_accessibility_scope.dart';
import 'core/global_cubit/global_cubit.dart';
import 'core/global_cubit/global_state.dart';
import 'core/l10n/tc_digits.dart';
import 'core/router/app_routes.dart';
import 'core/router/route_names.dart';
import 'core/theme/theme.dart';

class TutCareApp extends StatelessWidget {
  const TutCareApp({super.key});

  /// Lets the session listener navigate without a BuildContext.
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static final TapGuardObserver _tapGuard = TapGuardObserver();

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      // Figma frames are 390 × 844.
      designSize: const Size(390, 844),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) => BlocBuilder<GlobalCubit, GlobalState>(
        buildWhen: (previous, current) =>
            current is LoadedRedirectedScreen ||
            current is ChangeLanguageIndexState,
        // The app opens on the Splash screen (C01) while GlobalCubit loads
        // the session; Splash then moves on to `redirectedScreen`.
        builder: (context, state) =>
            BlocBuilder<AppPreferencesCubit, AppPreferences>(
          builder: (context, preferences) {
            // Arabic → Cairo + taller line heights; RTL comes from the
            // locale via the Material localizations delegates.
            final isArabic = context.isArabic;
            return MaterialApp(
              title: 'Tut Care',
              debugShowCheckedModeBanner: false,
              theme: TcTheme.light(isArabic: isArabic),
              darkTheme: TcTheme.dark(isArabic: isArabic),
              themeMode: preferences.themeMode,
              navigatorKey: navigatorKey,
              navigatorObservers: [_tapGuard],
              onGenerateRoute: AppRoutes.onGenerateRoute,
              initialRoute: RouteNames.splash,
              localizationsDelegates: context.localizationDelegates,
              supportedLocales: context.supportedLocales,
              locale: context.locale,
              builder: (context, child) =>
                  BlocListener<GlobalCubit, GlobalState>(
                // The session check finished after the app had opened, or a
                // fresh config requires an update: go where it says.
                listenWhen: (previous, current) => current is LateRedirectState,
                listener: (context, state) {
                  final destination = (state as LateRedirectState).destination;
                  navigatorKey.currentState?.pushNamedAndRemoveUntil(
                    destination.route,
                    (_) => false,
                    arguments: destination.arguments,
                  );
                },
                child: SessionEndListener(
                  navigatorKey: navigatorKey,
                  session: getIt<SessionStore>(),
                  child: TcAccessibilityScope(
                    preferences: preferences,
                    child: TapGuard(
                      observer: _tapGuard,
                      child: child ?? const SizedBox.shrink(),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
