import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/location/location_service.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/theme/theme.dart';
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/permissions/location_permission/views/location_permission_view.dart';
import 'package:tut_care/presention/request/your_request/views/your_request_view.dart';

import '../../../helpers/pump_app.dart';

const _en = [
  'Share your location for this request?',
  'Assistants only see your general area until you confirm a booking. Then your meeting point is shared with your assistant.',
  'Allow while using the app',
  'Type an address instead',
];

const _ar = [
  'مشاركة موقعك لهذا الطلب؟',
  'يرى المساعدون منطقتك العامة فقط حتى تؤكد الحجز. بعدها يُشارك مكان اللقاء مع مساعدك.',
  'السماح أثناء استخدام التطبيق',
  'اكتب عنوانًا بدلًا من ذلك',
];

Future<TestHarness> _open(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  ThemeMode themeMode = ThemeMode.light,
  Size size = const Size(390, 844),
}) async {
  final harness = await setUpServices(tester);
  setScreenSize(tester, size);
  await pumpApp(
    tester,
    locale: locale,
    themeMode: themeMode,
    initialRoute: RouteNames.locationPermission,
  );
  return harness;
}

Rect _button(WidgetTester tester, String label) => tester.getRect(
      find.ancestor(of: find.text(label), matching: find.byType(TcButton)),
    );

Finder get _badge => find.byWidgetPredicate(
      (w) =>
          w is Container &&
          w.decoration is BoxDecoration &&
          (w.decoration! as BoxDecoration).shape == BoxShape.circle,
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

      group('Location permission (${locale.languageCode} ${mode.name})', () {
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
            Directionality.of(
              tester.element(find.byType(LocationPermissionView)),
            ),
            arabic ? ui.TextDirection.rtl : ui.TextDirection.ltr,
          );
          expect(
            tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
            colors.bgCanvas,
          );
        });

        testWidgets('the badge is a 96 circle in brand-subtle with the pin', (
          tester,
        ) async {
          await _open(tester, locale: locale, themeMode: mode);
          final r = tester.getRect(_badge);
          expect(r.size, const Size(96, 96));
          expect(r.center.dx, 195);
          expect(
            (tester.widget<Container>(_badge).decoration! as BoxDecoration)
                .color,
            colors.bgBrandSubtle,
          );
          expect(
            tester
                .getRect(
                  find.descendant(of: _badge, matching: find.byType(TcIcon)),
                )
                .size,
            const Size(44, 44),
          );
        });

        testWidgets('badge, title and text are centred and 20 apart', (
          tester,
        ) async {
          await _open(tester, locale: locale, themeMode: mode);
          final badge = tester.getRect(_badge);
          final title = tester.getRect(find.text(copy[0]));
          final text = tester.getRect(find.text(copy[1]));
          expect(title.top - badge.bottom, closeTo(20, 0.01));
          expect(text.top - title.bottom, closeTo(20, 0.01));
          expect(title.center.dx, closeTo(195, 0.5));
          expect(text.center.dx, closeTo(195, 0.5));
          expect(
            tester.widget<Text>(find.text(copy[0])).textAlign,
            TextAlign.center,
          );
        });

        testWidgets('the group sits in the middle above the buttons', (
          tester,
        ) async {
          await _open(tester, locale: locale, themeMode: mode);
          final top = tester.getRect(_badge).top;
          final bottom = tester.getRect(find.text(copy[1])).bottom;
          final buttons = _button(tester, copy[2]).top;
          // Space above the group (from the top of the screen) and below it
          // (down to the buttons) are about the same.
          expect((top - 0) - (buttons - bottom), closeTo(0, 40));
        });

        testWidgets('title and text use the theme colours', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          expect(
            tester.widget<Text>(find.text(copy[0])).style!.color,
            colors.textPrimary,
          );
          expect(
            tester.widget<Text>(find.text(copy[1])).style!.color,
            colors.textSecondary,
          );
        });

        testWidgets('two buttons pinned 12 apart, 56 high', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          final a = _button(tester, copy[2]);
          final b = _button(tester, copy[3]);
          for (final r in [a, b]) {
            expect(r.left, 24);
            expect(r.right, 366);
            expect(r.height, 56);
          }
          expect(b.top - a.bottom, 12);
          expect(b.bottom, 824);
          TcButton button(String l) => tester.widget<TcButton>(
                find.ancestor(
                    of: find.text(l), matching: find.byType(TcButton)),
              );
          expect(button(copy[2]).variant, TcButtonVariant.primary);
          expect(button(copy[3]).variant, TcButtonVariant.tertiary);
        });
      });
    }
  }

  group('Behaviour', () {
    testWidgets('Allow asks for the permission and opens Your request', (
      tester,
    ) async {
      final h = await _open(tester);
      await tester.tap(find.text(_en[2]));
      await settle(tester);
      expect(h.location.requestPermissionCalls, 1);
      expect(find.byType(YourRequestView), findsOneWidget);
    });

    testWidgets('a refusal still opens Your request', (tester) async {
      final h = await _open(tester);
      h.location.permissionResult = LocationPermissionResult.denied;
      await tester.tap(find.text(_en[2]));
      await settle(tester);
      expect(h.location.requestPermissionCalls, 1);
      expect(find.byType(YourRequestView), findsOneWidget);
    });

    testWidgets('"Type an address instead" returns to the address field', (
      tester,
    ) async {
      final h = await setUpServices(tester);
      setScreenSize(tester, const Size(390, 844));
      await pumpApp(tester, initialRoute: RouteNames.requestPerson);
      await tester.enterText(find.byType(TextField).first, 'Read my mail');
      await tester.pump();
      await tester.tap(find.textContaining('Send request'));
      await settle(tester);
      expect(find.byType(LocationPermissionView), findsOneWidget);
      await tester.tap(find.text(_en[3]));
      await settle(tester);
      expect(h.location.requestPermissionCalls, 0);
      expect(find.byType(LocationPermissionView), findsNothing);
      final fields =
          tester.widgetList<TextField>(find.byType(TextField)).toList();
      expect(fields.first.controller!.text, 'Read my mail');
      expect(fields.last.focusNode!.hasFocus, isTrue);
    });

    testWidgets('has no app bar and no back arrow', (tester) async {
      await _open(tester);
      expect(find.byType(TcAppBar), findsNothing);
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
        _button(tester, _en[2]).width,
        lessThanOrEqualTo(TcSizes.contentMaxWidth),
      );
      expect(
        tester.getRect(find.text(_en[1])).width,
        lessThanOrEqualTo(TcSizes.contentMaxWidth),
      );
      expect(tester.getRect(_badge).center.dx, 417);
    });

    testWidgets('scrolls on a short screen instead of clipping', (
      tester,
    ) async {
      await _open(tester, size: const Size(390, 520));
      expect(tester.takeException(), isNull);
      final before = _button(tester, _en[2]);
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -300),
      );
      await tester.pump();
      expect(_button(tester, _en[2]), before);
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
    testWidgets('the question is a header', (tester) async {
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

    testWidgets('tap targets are 48 or more', (tester) async {
      await _open(tester);
      for (final l in [_en[2], _en[3]]) {
        expect(_button(tester, l).height, greaterThanOrEqualTo(48));
      }
    });
  });
}
