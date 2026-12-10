import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/theme/theme.dart';
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/auth/phone/views/phone_view.dart';
import 'package:tut_care/presention/onboarding/role/views/role_view.dart';

import '../../../helpers/pump_app.dart';

const _en = [
  'How will you use Tut Care?',
  'I need assistance',
  'Book a person to help you, or use AI to read and describe things.',
  'I want to help',
  'Offer paid, in-person assistance. Requires ID and document review.',
  'Continue',
];

const _ar = [
  'كيف ستستخدم توت كير؟',
  'أحتاج إلى مساعدة',
  'احجز شخصًا لمساعدتك، أو استخدم الذكاء الاصطناعي لقراءة الأشياء ووصفها.',
  'أريد أن أساعد',
  'قدّم مساعدة مدفوعة بشكل شخصي. يتطلب ذلك مراجعة الهوية والمستندات.',
  'متابعة',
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
    initialRoute: RouteNames.role,
  );
}

Finder _card(String title) => find.ancestor(
      of: find.text(title),
      matching: find.byType(TcSelectableCard),
    );

Rect _cardRect(WidgetTester tester, String title) =>
    tester.getRect(_card(title));

bool _selected(WidgetTester tester, String title) =>
    tester.widget<TcSelectableCard>(_card(title)).selected;

Rect _continue(WidgetTester tester, String label) => tester.getRect(
      find.ancestor(of: find.text(label), matching: find.byType(TcButton)),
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

      group('Role (${locale.languageCode} ${mode.name})', () {
        testWidgets('shows the copy and nothing else', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          for (final t in copy) {
            expect(find.text(t), findsOneWidget, reason: t);
          }
        });

        testWidgets('has the right direction and canvas colour', (
          tester,
        ) async {
          await _open(tester, locale: locale, themeMode: mode);
          expect(
            Directionality.of(tester.element(find.byType(RoleView))),
            arabic ? ui.TextDirection.rtl : ui.TextDirection.ltr,
          );
          expect(
            tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
            colors.bgCanvas,
          );
        });

        testWidgets('two cards 200+ high, 40 apart, edge to edge', (
          tester,
        ) async {
          await _open(tester, locale: locale, themeMode: mode);
          final a = _cardRect(tester, copy[1]);
          final b = _cardRect(tester, copy[3]);
          for (final r in [a, b]) {
            expect(r.left, 24);
            expect(r.right, 366);
            expect(r.height, greaterThanOrEqualTo(200));
          }
          expect(b.top - a.bottom, 40);
        });

        testWidgets('"I need assistance" starts selected', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          expect(_selected(tester, copy[1]), isTrue);
          expect(_selected(tester, copy[3]), isFalse);
          // Selected = brand-subtle fill and the strong border.
          final box = tester.widget<Container>(
            find
                .descendant(
                  of: _card(copy[1]),
                  matching: find.byType(Container),
                )
                .first,
          );
          final deco = box.decoration! as BoxDecoration;
          expect(deco.color, colors.bgBrandSubtle);
          expect((deco.border! as Border).top.color, colors.borderStrong);
        });

        testWidgets('choosing "I want to help" moves the selection', (
          tester,
        ) async {
          await _open(tester, locale: locale, themeMode: mode);
          await tester.tap(find.text(copy[3]));
          await tester.pump();
          expect(_selected(tester, copy[3]), isTrue);
          expect(_selected(tester, copy[1]), isFalse);
        });

        testWidgets('Continue is pinned at the bottom, 56 high', (
          tester,
        ) async {
          await _open(tester, locale: locale, themeMode: mode);
          final r = _continue(tester, copy[5]);
          expect(r.height, 56);
          expect(r.left, 24);
          expect(r.right, 366);
          expect(r.bottom, 824);
        });

        testWidgets('the app bar has the title and a back arrow at the start', (
          tester,
        ) async {
          await _open(tester, locale: locale, themeMode: mode);
          expect(find.text(copy[0]), findsOneWidget);
          final back = tester.getRect(
            find.bySemanticsLabel(arabic ? 'رجوع' : 'Back').first,
          );
          if (arabic) {
            expect(back.center.dx, greaterThan(195));
          } else {
            expect(back.center.dx, lessThan(195));
          }
        });
      });
    }
  }

  group('Behaviour', () {
    testWidgets('Back leaves the screen', (tester) async {
      setScreenSize(tester, const Size(390, 844));
      await pumpApp(tester, initialRoute: RouteNames.phone);
      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .pushNamed(RouteNames.role);
      await settle(tester);
      expect(find.byType(RoleView), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Back').hitTestable().first);
      await settle(tester);
      expect(find.byType(RoleView), findsNothing);
    });

    testWidgets('Continue with "I need assistance" opens Phone number', (
      tester,
    ) async {
      await _open(tester);
      await tester.tap(find.text(_en[5]));
      await settle(tester);
      expect(find.byType(PhoneView), findsOneWidget);
    });

    testWidgets('Continue with "I want to help" stays for now', (tester) async {
      await _open(tester);
      await tester.tap(find.text(_en[3]));
      await tester.pump();
      await tester.tap(find.text(_en[5]));
      await settle(tester);
      expect(find.byType(RoleView), findsOneWidget);
    });

    testWidgets('the choice can be changed back and forth', (tester) async {
      await _open(tester);
      await tester.tap(find.text(_en[3]));
      await tester.pump();
      await tester.tap(find.text(_en[1]));
      await tester.pump();
      expect(_selected(tester, _en[1]), isTrue);
      expect(_selected(tester, _en[3]), isFalse);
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
      final cardWidth = _cardRect(tester, _en[1]).width;
      expect(cardWidth, lessThanOrEqualTo(TcSizes.contentMaxWidth));
      expect(
        _continue(tester, _en[5]).width,
        lessThanOrEqualTo(TcSizes.contentMaxWidth),
      );
    });

    testWidgets('scrolls on a short screen and keeps Continue', (
      tester,
    ) async {
      await _open(tester, size: const Size(390, 520));
      expect(tester.takeException(), isNull);
      final before = _continue(tester, _en[5]);
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -300),
      );
      await tester.pump();
      expect(_continue(tester, _en[5]), before);
    });

    testWidgets('large text grows the cards without overflow', (tester) async {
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

    testWidgets('cards read as radio buttons with a position', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      final a = tester.getSemantics(_card(_en[1])).getSemanticsData();
      expect(a.label, contains(_en[1]));
      expect(a.hint, contains('1 of 2'));
      expect(a.flagsCollection.isChecked, ui.CheckedState.isTrue);
      final b = tester.getSemantics(_card(_en[3])).getSemanticsData();
      expect(b.hint, contains('2 of 2'));
      expect(b.flagsCollection.isChecked, ui.CheckedState.isFalse);
      handle.dispose();
    });

    testWidgets('tap targets are 48 or more', (tester) async {
      await _open(tester);
      expect(_continue(tester, _en[5]).height, greaterThanOrEqualTo(48));
      for (final t in [_en[1], _en[3]]) {
        expect(_cardRect(tester, t).height, greaterThanOrEqualTo(48));
      }
    });
  });
}
