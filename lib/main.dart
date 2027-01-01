import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tut_care/core/accessibility/app_preferences_cubit.dart';
import 'package:tut_care/core/cache/cached_files.dart';
import 'package:tut_care/core/cache/local_user_data.dart';
import 'package:tut_care/core/di/di.dart';
import 'package:tut_care/core/global_cubit/global_cubit.dart';
import 'package:tut_care/core/global_cubit/global_intent.dart';
import 'package:tut_care/tut_care_app.dart';

import 'my_bloc_observer.dart';
import 'package:tut_care/core/l10n/app_language.dart';

void main() async {
  final WidgetsBinding widgetsBinding =
      WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  await ScreenUtil.ensureScreenSize();
  await EasyLocalization.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  Bloc.observer = MyBlocObserver();
  await configureDependencies();
  unawaited(getIt.get<CachedFiles>().clearPicked());
  // Photos and documents on screen are kept decoded in memory.
  getIt.get<LocalUserData>().onClear(
        () => PaintingBinding.instance.imageCache
          ..clear()
          ..clearLiveImages(),
      );

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider<GlobalCubit>(
          create: (context) => getIt.get<GlobalCubit>()
            ..doIntent(intent: GlobalInitializationIntent()),
        ),
        // App-wide appearance & accessibility (theme, text size, motion…).
        BlocProvider<AppPreferencesCubit>.value(
          value: getIt.get<AppPreferencesCubit>(),
        ),
      ],
      child: EasyLocalization(
        supportedLocales: AppLanguage.supportedLocales,
        path: 'assets/translations',
        fallbackLocale: const Locale('en'),
        // Copy that exists only in English and Arabic so far shows in English
        // in the other languages, not as its key.
        useFallbackTranslations: true,
        child: const TutCareApp(),
      ),
    ),
  );
}
