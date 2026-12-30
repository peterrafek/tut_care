import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/api/auth/auth_models.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/presention/auth/verification_code/views_model/verification_cubit.dart';
import 'package:tut_care/core/theme/theme.dart';
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/auth/phone/views/phone_view.dart';
import 'package:tut_care/presention/auth/verification_code/views/verification_code_view.dart';
import 'package:tut_care/presention/auth/your_name/views/your_name_view.dart';

import '../../../helpers/pump_app.dart';

const _en = [
  'Enter the code',
  'The code fills in automatically',
  'When your phone supports it, we read the SMS for you. No need to switch apps.',
  'Resend code',
  'Change number',
  'Verify',
];

const _ar = [
  'أدخل الكود',
  'يُكتب الكود تلقائيًا',
  'إذا كان هاتفك يدعم ذلك، نقرأ الرسالة لك. لا حاجة لتغيير التطبيق.',
  'إعادة إرسال الكود',
  'تغيير الرقم',
  'تأكيد',
];

Future<void> _open(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  ThemeMode themeMode = ThemeMode.light,
  Size size = const Size(390, 844),
}) async {
  setScreenSize(tester, size);
  await pumpApp(
    tester,
    locale: locale,
    themeMode: themeMode,
    home: VerificationCodeView(args: _args()),
  );
}

/// The code was sent just now and may be sent again at once.
VerificationArgs _args() => VerificationArgs(
      phone: '+201012345678',
      challenge: const OtpChallenge(expiresIn: 300, resendAfter: 0),
      sentAt: DateTime.now(),
      language: 'en',
    );

Rect _button(WidgetTester tester, String label) => tester.getRect(
      find.ancestor(of: find.text(label), matching: find.byType(TcButton)),
    );

Finder get _field => find.byType(TextField);

/// The six boxes drawn from the field.
Finder get _boxes => find.byWidgetPredicate(
      (w) =>
          w is Container &&
          w.decoration is BoxDecoration &&
          (w.decoration! as BoxDecoration).border is Border &&
          w.constraints?.minHeight == 64,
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
      final copy = arabic ? _ar : _en;
      final colors = mode == ThemeMode.light ? TcColors.light : TcColors.dark;

      group('Verification code (${locale.languageCode} ${mode.name})', () {
        testWidgets('shows the copy and nothing else', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          for (final t in copy) {
            expect(find.text(t), findsOneWidget, reason: t);
          }
          expect(
            find.textContaining(arabic ? 'تم إرسال الكود إلى' : 'Code sent to'),
            findsOneWidget,
          );
        });

        testWidgets('has the right direction and canvas colour', (
          tester,
        ) async {
          await _open(tester, locale: locale, themeMode: mode);
          expect(
            Directionality.of(
              tester.element(find.byType(VerificationCodeView)),
            ),
            arabic ? ui.TextDirection.rtl : ui.TextDirection.ltr,
          );
          expect(
            tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
            colors.bgCanvas,
          );
        });

        testWidgets('the number keeps its order, even in Arabic', (
          tester,
        ) async {
          await _open(tester, locale: locale, themeMode: mode);
          final text = tester
              .widget<Text>(
                find.textContaining(
                  arabic ? 'تم إرسال الكود إلى' : 'Code sent to',
                ),
              )
              .data!;
          expect(text, contains('\u2066+20 10•• ••• 678\u2069'));
          expect(
            tester
                .widget<Text>(find.textContaining(arabic ? 'تم' : 'Code sent'))
                .style!
                .color,
            colors.textSecondary,
          );
        });

        testWidgets('six boxes, 64 high, 8 apart, edge to edge', (
          tester,
        ) async {
          await _open(tester, locale: locale, themeMode: mode);
          final rects = [
            for (final e in _boxes.evaluate())
              tester.getRect(find.byWidget(e.widget)),
          ];
          expect(rects, hasLength(6));
          final sorted = [...rects]..sort((a, b) => a.left.compareTo(b.left));
          expect(sorted.first.left, 24);
          expect(sorted.last.right, 366);
          for (final r in sorted) {
            expect(r.height, 64);
          }
          for (var i = 1; i < sorted.length; i++) {
            expect(sorted[i].left - sorted[i - 1].right, closeTo(8, 0.01));
          }
        });

        testWidgets('the first box has the focus ring', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          final first = _boxes.evaluate().map((e) => e.widget as Container);
          final borders = [
            for (final c in first)
              ((c.decoration! as BoxDecoration).border! as Border).top,
          ];
          expect(borders.where((b) => b.width == 3).length, 1);
          expect(
            borders.firstWhere((b) => b.width == 3).color,
            colors.borderFocus,
          );
          expect(
            borders.firstWhere((b) => b.width == 1.5).color,
            colors.borderDefault,
          );
        });

        testWidgets('the banner is the info type under the boxes', (
          tester,
        ) async {
          await _open(tester, locale: locale, themeMode: mode);
          final banner = tester.getRect(find.byType(TcBanner));
          expect(banner.left, 24);
          expect(banner.right, 366);
          expect(
            tester.widget<TcBanner>(find.byType(TcBanner)).type,
            TcBannerType.info,
          );
          final box = tester.widget<DecoratedBox>(
            find
                .descendant(
                  of: find.byType(TcBanner),
                  matching: find.byType(DecoratedBox),
                )
                .first,
          );
          expect(
            (box.decoration as BoxDecoration).color,
            colors.bgBrandSubtle,
          );
        });

        testWidgets('Verify is pinned at the bottom, 56 high', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          final r = _button(tester, copy[5]);
          expect(r.height, 56);
          expect(r.left, 24);
          expect(r.right, 366);
          expect(r.bottom, 824);
          expect(
            tester
                .widget<TcButton>(
                  find.ancestor(
                    of: find.text(copy[5]),
                    matching: find.byType(TcButton),
                  ),
                )
                .variant,
            TcButtonVariant.primary,
          );
        });

        testWidgets('Resend and Change number are text buttons', (
          tester,
        ) async {
          await _open(tester, locale: locale, themeMode: mode);
          for (final l in [copy[3], copy[4]]) {
            expect(
              tester
                  .widget<TcButton>(
                    find.ancestor(
                      of: find.text(l),
                      matching: find.byType(TcButton),
                    ),
                  )
                  .variant,
              TcButtonVariant.tertiary,
            );
          }
          expect(
            _button(tester, copy[4]).top - _button(tester, copy[3]).bottom,
            16,
          );
        });
      });
    }
  }

  group('Code field', () {
    testWidgets('typing fills the boxes in order', (tester) async {
      await _open(tester);
      await tester.enterText(_field, '123');
      await tester.pump();
      for (final d in ['1', '2', '3']) {
        expect(find.text(d), findsOneWidget);
      }
    });

    testWidgets('moves the focus ring to the next empty box', (tester) async {
      await _open(tester);
      await tester.enterText(_field, '12');
      await tester.pump();
      final boxes =
          _boxes.evaluate().map((e) => e.widget as Container).toList();
      final widths = [
        for (final c in boxes)
          ((c.decoration! as BoxDecoration).border! as Border).top.width,
      ];
      expect(widths, [1.5, 1.5, 3, 1.5, 1.5, 1.5]);
    });

    testWidgets('stops at six digits and keeps the ring on the last', (
      tester,
    ) async {
      await _open(tester);
      await tester.enterText(_field, '1234567');
      await tester.pump();
      expect(find.text('7'), findsNothing);
      expect(find.text('6'), findsOneWidget);
      final boxes =
          _boxes.evaluate().map((e) => e.widget as Container).toList();
      expect(
        ((boxes.last.decoration! as BoxDecoration).border! as Border).top.width,
        3,
      );
    });

    testWidgets('letters are ignored and Arabic digits are accepted', (
      tester,
    ) async {
      await _open(tester, locale: const Locale('ar'));
      await tester.enterText(_field, 'ab1٢');
      await tester.pump();
      // Arabic digits are turned into 0-9 for the server.
      expect(find.text('1'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('a'), findsNothing);
    });

    testWidgets('uses the number keyboard and one-time-code autofill', (
      tester,
    ) async {
      await _open(tester);
      final f = tester.widget<TextField>(_field);
      expect(f.keyboardType, TextInputType.number);
      expect(f.autofillHints, contains(AutofillHints.oneTimeCode));
      expect(f.autofocus, isTrue);
    });
  });

  group('Behaviour', () {
    testWidgets('Verify with a short code asks for all 6 digits', (
      tester,
    ) async {
      await _open(tester);
      await tester.enterText(_field, '123');
      await tester.tap(find.text(_en[5]));
      await settle(tester);
      expect(find.text('Enter the 6-digit code.'), findsOneWidget);
      expect(find.byType(YourNameView), findsNothing);
    });

    testWidgets('Change number goes back to the phone screen', (tester) async {
      setScreenSize(tester, const Size(390, 844));
      await pumpApp(tester, initialRoute: RouteNames.phone);
      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .pushNamed(RouteNames.verificationCode, arguments: _args());
      await settle(tester);
      await tester.ensureVisible(find.text(_en[4]));
      await tester.tap(find.text(_en[4]));
      await settle(tester);
      expect(find.byType(VerificationCodeView), findsNothing);
      expect(find.byType(PhoneView), findsOneWidget);
    });

    testWidgets('Back leaves the screen', (tester) async {
      setScreenSize(tester, const Size(390, 844));
      await pumpApp(tester, initialRoute: RouteNames.phone);
      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .pushNamed(RouteNames.verificationCode, arguments: _args());
      await settle(tester);
      await tester.tap(find.bySemanticsLabel('Back').hitTestable().first);
      await settle(tester);
      expect(find.byType(VerificationCodeView), findsNothing);
    });

    testWidgets('Resend code asks the server (offline here: an error)', (
      tester,
    ) async {
      await _open(tester);
      await tester.tap(find.text(_en[3]));
      await settle(tester);
      expect(find.byType(VerificationCodeView), findsOneWidget);
      expect(find.textContaining('No internet connection'), findsOneWidget);
    });
  });

  group('Layout', () {
    for (final w in [320.0, 390.0, 834.0]) {
      testWidgets('no overflow at $w wide', (tester) async {
        await _open(tester, size: Size(w, 844));
        expect(tester.takeException(), isNull);
        await _open(tester, locale: const Locale('ar'), size: Size(w, 844));
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('does not stretch on a tablet', (tester) async {
      await _open(tester, size: const Size(834, 1112));
      expect(
        tester.getRect(find.byType(TcBanner)).width,
        lessThanOrEqualTo(TcSizes.contentMaxWidth),
      );
      expect(
        _button(tester, _en[5]).width,
        lessThanOrEqualTo(TcSizes.contentMaxWidth),
      );
    });

    testWidgets('keeps Verify while the keyboard is up', (tester) async {
      setScreenSize(tester, const Size(390, 844));
      tester.view.viewInsets = const FakeViewPadding(bottom: 300 * 3);
      addTearDown(tester.view.resetViewInsets);
      await pumpApp(tester, home: VerificationCodeView(args: _args()));
      expect(tester.takeException(), isNull);
      expect(find.text(_en[5]), findsOneWidget);
    });

    testWidgets('large text does not overflow', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _open(tester);
      expect(tester.takeException(), isNull);
      await _open(tester, locale: const Locale('ar'));
      expect(tester.takeException(), isNull);
    });
  });

  group('Accessibility', () {
    testWidgets('the app bar title is a header', (tester) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      expect(
        tester.getSemantics(find.text(_en[0])),
        matchesSemantics(
          label: _en[0],
          isHeader: true,
          textDirection: ui.TextDirection.ltr,
        ),
      );
      handle.dispose();
    });

    testWidgets('the code is one field named "6-digit code"', (tester) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      expect(find.bySemanticsLabel('6-digit code'), findsWidgets);
      expect(find.byType(TextField), findsOneWidget);
      handle.dispose();
    });

    testWidgets('the banner is read as one message', (tester) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      final node = tester.getSemantics(find.text(_en[1]));
      expect(node.label, contains(_en[1]));
      expect(node.label, contains(_en[2]));
      handle.dispose();
    });

    testWidgets('tap targets are 48 or more', (tester) async {
      await _open(tester);
      for (final l in [_en[3], _en[4], _en[5]]) {
        expect(_button(tester, l).height, greaterThanOrEqualTo(48));
      }
      for (final e in _boxes.evaluate()) {
        expect(
          tester.getRect(find.byWidget(e.widget)).height,
          greaterThanOrEqualTo(48),
        );
      }
    });
  });
}
