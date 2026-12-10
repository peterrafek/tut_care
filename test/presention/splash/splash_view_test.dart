import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/cache/shared_preferences_helper.dart';
import 'package:tut_care/core/constans/app_images.dart';
import 'package:tut_care/core/global_cubit/global_cubit.dart';
import 'package:tut_care/core/global_cubit/global_state.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/secure_storage/secure_storage.dart';
import 'package:tut_care/core/theme/theme.dart';
import 'package:tut_care/presention/onboarding/role/views/role_view.dart';
import 'package:tut_care/presention/splash/views/splash_view.dart';

import '../../helpers/pump_app.dart';

/// The splash screen never reads the token itself; the cubit does.
class _FakeSecureStorage implements SecureStorage {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

/// Any simple screen will do as "where the session sends the user".
const _next = RouteNames.role;

Future<GlobalCubit> _open(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  ThemeMode themeMode = ThemeMode.light,
  Size size = const Size(390, 844),
  String? redirectTo,
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = (await tester.runAsync(SharedPreferences.getInstance))!;
  final cubit = GlobalCubit(
    _FakeSecureStorage(),
    SharedPreferencesHelper(prefs),
  )..redirectedScreen = redirectTo;
  addTearDown(cubit.close);

  setScreenSize(tester, size);
  await pumpApp(
    tester,
    locale: locale,
    themeMode: themeMode,
    initialRoute: RouteNames.splash,
    wrap: (child) => BlocProvider<GlobalCubit>.value(
      value: cubit,
      child: child,
    ),
  );
  return cubit;
}

Finder get _logo => find.byWidgetPredicate(
      (w) =>
          w is Image &&
          w.image is AssetImage &&
          (w.image as AssetImage).assetName == AppImages.tutCareLogo,
    );

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await loadAppFonts();
  });

  // The same checks in all four variants of the design.
  for (final locale in const [Locale('en'), Locale('ar')]) {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      final arabic = locale.languageCode == 'ar';
      final colors = mode == ThemeMode.light ? TcColors.light : TcColors.dark;

      group('Splash (${locale.languageCode} ${mode.name})', () {
        testWidgets('shows only the logo on the canvas colour', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          expect(_logo, findsOneWidget);
          expect(find.byType(Text), findsNothing);
          expect(
            tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
            colors.bgCanvas,
          );
        });

        testWidgets('logo is 200 x 200, centred, 4px above the middle', (
          tester,
        ) async {
          await _open(tester, locale: locale, themeMode: mode);
          final r = tester.getRect(_logo);
          expect(r.size, const Size(200, 200));
          expect(r.center.dx, 195);
          expect(r.top, closeTo((844 - 200) * (1 - 0.0134) / 2, 0.01));
        });

        testWidgets('is announced as "Tut Care, loading"', (tester) async {
          final handle = tester.ensureSemantics();
          await _open(tester, locale: locale, themeMode: mode);
          final label = arabic ? 'Tut Care، جارٍ التحميل' : 'Tut Care, loading';
          expect(find.bySemanticsLabel(label), findsOneWidget);
          expect(
            Directionality.of(tester.element(find.byType(SplashView))),
            arabic ? ui.TextDirection.rtl : ui.TextDirection.ltr,
          );
          handle.dispose();
        });

        testWidgets('system bars follow the theme', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          final region = tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
            find.byType(AnnotatedRegion<SystemUiOverlayStyle>).first,
          );
          expect(region.value.systemNavigationBarColor, colors.bgCanvas);
          expect(
            region.value.statusBarIconBrightness,
            mode == ThemeMode.dark ? Brightness.light : Brightness.dark,
          );
        });
      });
    }
  }

  group('Behaviour', () {
    testWidgets('stays while the session is loading', (tester) async {
      await _open(tester);
      expect(find.byType(SplashView), findsOneWidget);
      expect(find.byType(RoleView), findsNothing);
    });

    testWidgets('moves on when the session finishes loading', (tester) async {
      final cubit = await _open(tester);
      cubit.redirectedScreen = _next;
      // ignore: invalid_use_of_protected_member
      cubit.emit(LoadedRedirectedScreen());
      await settle(tester);
      // Let the page transition finish so the old route is removed.
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(RoleView), findsOneWidget);
      expect(find.byType(SplashView, skipOffstage: false), findsNothing);
    });

    testWidgets('moves on at once when it was ready before it appeared', (
      tester,
    ) async {
      await _open(tester, redirectTo: _next);
      expect(find.byType(RoleView), findsOneWidget);
    });
  });

  group('Layout', () {
    for (final w in [320.0, 390.0, 834.0]) {
      testWidgets('no overflow at $w wide and the logo stays 200', (
        tester,
      ) async {
        await _open(tester, size: Size(w, 844));
        expect(tester.takeException(), isNull);
        expect(tester.getRect(_logo).size, const Size(200, 200));
        expect(tester.getRect(_logo).center.dx, w / 2);
      });
    }

    testWidgets('keeps the proportional position on a short screen', (
      tester,
    ) async {
      await _open(tester, size: const Size(390, 600));
      expect(
        tester.getRect(_logo).top,
        closeTo((600 - 200) * (1 - 0.0134) / 2, 0.01),
      );
    });

    testWidgets('does not change with large text', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _open(tester);
      expect(tester.getRect(_logo).size, const Size(200, 200));
      expect(tester.takeException(), isNull);
    });
  });
}
