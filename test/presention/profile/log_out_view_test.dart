import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/l10n/app_language.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/theme/theme.dart';
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tut_care/core/cache/shared_preferences_helper.dart';
import 'package:tut_care/core/global_cubit/global_cubit.dart';
import 'package:tut_care/presention/onboarding/welcome/views/welcome_view.dart';
import 'package:tut_care/presention/profile/log_out/views/log_out_view.dart';
import 'package:tut_care/presention/profile/views/profile_view.dart';

import '../../helpers/global_fixture.dart';
import '../../helpers/pump_app.dart';

/// The design's copy: title, message, Log out, Cancel.
const _copy = {
  'en': [
    'Log out of Tut Care?',
    'Your settings are saved to your account. You’ll need your phone number '
        'to sign in again.',
    'Log out',
    'Cancel',
  ],
  'ar': [
    'تسجيل الخروج من توت كير؟',
    'إعداداتك محفوظة في حسابك. ستحتاج رقم هاتفك لتسجيل الدخول مرة أخرى.',
    'تسجيل الخروج',
    'إلغاء',
  ],
};

Future<void> _open(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  ThemeMode themeMode = ThemeMode.light,
  Size size = const Size(390, 844),
  String route = RouteNames.logOut,
}) async {
  await setUpServices(tester);
  final prefs = (await tester.runAsync(SharedPreferences.getInstance))!;
  final cubit = GlobalFixture(SharedPreferencesHelper(prefs)).cubit;
  addTearDown(cubit.close);
  setScreenSize(tester, size);
  await pumpApp(
    tester,
    locale: locale,
    themeMode: themeMode,
    initialRoute: route,
    // Welcome, where logging out leads, reads the app's GlobalCubit.
    wrap: (child) => BlocProvider<GlobalCubit>.value(
      value: cubit,
      child: child,
    ),
  );
}

/// The white (light) or raised (dark) card.
Finder get _card => find.descendant(
      of: find.byType(LogOutView),
      matching: find.byType(DecoratedBox),
    );

Finder _button(String label) =>
    find.ancestor(of: find.text(label), matching: find.byType(TcButton));

/// Profile, scrolled to Log out, then Log out tapped.
Future<void> _fromProfile(WidgetTester tester) async {
  await _open(tester, route: RouteNames.profile);
  await tester.ensureVisible(find.text('Log out'));
  await tester.pump();
  await tester.tap(find.text('Log out'));
  await settle(tester);
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await loadAppFonts();
  });

  // The design's four variants.
  for (final locale in const [Locale('en'), Locale('ar')]) {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      final arabic = locale.languageCode == 'ar';
      final copy = _copy[locale.languageCode]!;
      final variant =
          '${arabic ? 'AR' : 'EN'} ${mode == ThemeMode.dark ? 'dark' : 'light'}';

      group(variant, () {
        testWidgets('shows the design copy', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          for (final text in copy) {
            expect(find.text(text), findsOneWidget, reason: text);
          }
          expect(find.byType(TcButton), findsNWidgets(2));
          expect(tester.takeException(), isNull);
        });

        testWidgets('colours and direction', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          final ctx = tester.element(find.byType(LogOutView));
          final colors = ctx.tcColors;
          expect(
            tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
            colors.bgOverlay,
          );
          final card =
              tester.widget<DecoratedBox>(_card).decoration as BoxDecoration;
          expect(card.color, colors.bgSurfaceRaised);
          // The same red in both themes.
          final logOut = tester.element(
            find.descendant(
              of: _button(copy[2]),
              matching: find.byType(Text),
            ),
          );
          expect(logOut.tcColors.bgDanger, const Color(0xFFDC2626));
          expect(
            tester.widget<TcButton>(_button(copy[2])).variant,
            TcButtonVariant.danger,
          );
          expect(
            tester.widget<TcButton>(_button(copy[3])).variant,
            TcButtonVariant.secondary,
          );
          expect(
            Directionality.of(ctx),
            arabic ? ui.TextDirection.rtl : ui.TextDirection.ltr,
          );
          // The title starts at the card's start side.
          final title = tester.getRect(find.text(copy[0]));
          final box = tester.getRect(_card);
          expect(
            arabic ? box.right - title.right : title.left - box.left,
            closeTo(24, 1),
          );
        });
      });
    }
  }

  group('Geometry (390 × 844)', () {
    testWidgets('English: a 350 × 324 card centred, 24 padding, 16 gaps', (
      tester,
    ) async {
      await _open(tester);
      final card = tester.getRect(_card);
      expect(card, const Rect.fromLTRB(20, 260, 370, 584));
      final radius =
          ((tester.widget<DecoratedBox>(_card).decoration as BoxDecoration)
                  .borderRadius! as BorderRadius)
              .topLeft
              .x;
      expect(radius, TcRadius.xl);
      final title = tester.getRect(find.text(_copy['en']![0]));
      final message = tester.getRect(find.text(_copy['en']![1]));
      final logOut = tester.getRect(_button('Log out'));
      final cancel = tester.getRect(_button('Cancel'));
      expect(title.top, card.top + 24);
      expect(message.top - title.bottom, 16);
      expect(logOut.top - message.bottom, 16);
      expect(cancel.top - logOut.bottom, 16);
      expect(card.bottom - cancel.bottom, 24);
      expect(logOut, const Rect.fromLTRB(44, 432, 346, 488));
      expect(cancel, const Rect.fromLTRB(44, 504, 346, 560));
    });

    testWidgets('Arabic: the shorter message makes a 310-high card', (
      tester,
    ) async {
      await _open(tester, locale: const Locale('ar'));
      final card = tester.getRect(_card);
      expect(card.height, closeTo(310, 1));
      expect(card.center.dy, closeTo(422, 0.5));
    });
  });

  group('Behaviour', () {
    testWidgets('Profile → Log out opens S11', (tester) async {
      await _fromProfile(tester);
      expect(find.byType(LogOutView), findsOneWidget);
      expect(find.text('Log out of Tut Care?'), findsOneWidget);
    });

    testWidgets('Cancel returns to Profile', (tester) async {
      await _fromProfile(tester);
      await tester.tap(_button('Cancel'));
      await settle(tester);
      expect(find.byType(LogOutView), findsNothing);
      expect(find.byType(ProfileView), findsOneWidget);
    });

    testWidgets('Cancel opens Profile when S11 was opened on its own', (
      tester,
    ) async {
      await _open(tester);
      await tester.tap(_button('Cancel'));
      await settle(tester);
      expect(find.byType(ProfileView), findsOneWidget);
    });

    testWidgets('Log out opens Welcome with nothing behind it', (
      tester,
    ) async {
      await _fromProfile(tester);
      await tester.tap(_button('Log out'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await settle(tester);
      await settle(tester);
      expect(find.byType(WelcomeView), findsOneWidget);
      expect(find.byType(LogOutView, skipOffstage: false), findsNothing);
      expect(find.byType(ProfileView, skipOffstage: false), findsNothing);
      final navigator = Navigator.of(tester.element(find.byType(WelcomeView)));
      expect(navigator.canPop(), isFalse);
    });

    testWidgets('Log out in Arabic opens Welcome in Arabic', (
      tester,
    ) async {
      await _open(tester, locale: const Locale('ar'));
      await tester.tap(_button('تسجيل الخروج'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await settle(tester);
      expect(find.byType(WelcomeView), findsOneWidget);
      expect(
        Directionality.of(tester.element(find.byType(WelcomeView))),
        ui.TextDirection.rtl,
      );
    });
  });

  group('Layout', () {
    for (final w in [320.0, 390.0, 834.0]) {
      testWidgets('no overflow at $w wide in every language', (tester) async {
        for (final language in AppLanguage.values) {
          await _open(tester, locale: language.locale, size: Size(w, 844));
          expect(tester.takeException(), isNull, reason: language.code);
        }
      });
    }

    testWidgets('does not stretch on a tablet', (tester) async {
      await _open(tester, size: const Size(1194, 834));
      expect(
        tester.getSize(_card).width,
        lessThanOrEqualTo(TcSizes.contentMaxWidth),
      );
    });

    for (final scale in [1.5, 2.0]) {
      testWidgets('text at $scale× fits and scrolls to Cancel', (
        tester,
      ) async {
        await setUpServices(tester);
        setScreenSize(tester, const Size(320, 568));
        for (final locale in const [Locale('en'), Locale('ar')]) {
          await pumpApp(
            tester,
            locale: locale,
            initialRoute: RouteNames.logOut,
            wrap: (child) => Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(scale)),
                child: child,
              ),
            ),
          );
          expect(tester.takeException(), isNull, reason: '$locale');
          final cancel = _button(_copy[locale.languageCode]![3]);
          await tester.ensureVisible(cancel);
          await tester.pump();
          expect(tester.getRect(cancel).bottom, lessThanOrEqualTo(568));
        }
      });
    }
  });

  group('Accessibility', () {
    testWidgets('tap targets are at least 48 × 48 and labelled', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('text contrast meets the guideline ($mode)', (tester) async {
        final handle = tester.ensureSemantics();
        await _open(tester, themeMode: mode);
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        handle.dispose();
      });
    }

    testWidgets('the title is a header and names the screen', (tester) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      expect(
        tester.getSemantics(find.text('Log out of Tut Care?')),
        matchesSemantics(isHeader: true, label: 'Log out of Tut Care?'),
      );
      final scope = tester.getSemantics(
        find.ancestor(of: _card, matching: find.byType(Semantics)).first,
      );
      expect(scope.getSemanticsData().flagsCollection.namesRoute, isTrue);
      handle.dispose();
    });

    testWidgets('both buttons are announced as buttons', (tester) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      for (final label in ['Log out', 'Cancel']) {
        final data = tester.getSemantics(find.text(label)).getSemanticsData();
        expect(data.label, contains(label));
        expect(data.flagsCollection.isButton, isTrue, reason: label);
      }
      handle.dispose();
    });
  });
}
