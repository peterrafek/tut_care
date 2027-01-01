import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/theme/theme.dart' show TcSizes;
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/request/your_request/views/your_request_view.dart';
import 'package:tut_care/presention/request/request_person/views/request_person_view.dart';
import 'package:tut_care/presention/request/request_cancelled/views/request_cancelled_view.dart';
import 'package:tut_care/presention/request/no_one_available/views/no_one_available_view.dart';

import '../../../helpers/pump_app.dart';

const Size _phone = Size(390, 844);

const _en = [
  'Your request',
  'No one is available yet',
  'This can happen late at night or at busy times. Your request is still open.',
  'Keep waiting',
  'Raise my price',
  'Schedule for later',
  'Cancel request',
];

const _ar = [
  'طلبك',
  'لا يوجد أحد متاح بعد',
  'قد يحدث ذلك ليلًا أو في أوقات الزحام. طلبك ما زال مفتوحًا.',
  'استمر في الانتظار',
  'ارفع سعري',
  'جدولة لوقت لاحق',
  'إلغاء الطلب',
];

Future<void> _open(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  ThemeMode themeMode = ThemeMode.light,
  Size size = _phone,
  String route = RouteNames.noOneAvailable,
}) async {
  setScreenSize(tester, size);
  await pumpApp(
    tester,
    locale: locale,
    themeMode: themeMode,
    initialRoute: route,
  );
}

Rect _text(WidgetTester tester, String text) => tester.getRect(find.text(text));

Rect _button(WidgetTester tester, String label) => tester.getRect(
      find.ancestor(of: find.text(label), matching: find.byType(TcButton)),
    );

Color? _circleColor(WidgetTester tester) {
  final box = tester
      .widgetList<Container>(find.byType(Container))
      .map((c) => c.decoration)
      .whereType<BoxDecoration>()
      .firstWhere((d) => d.shape == BoxShape.circle);
  return box.color;
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await loadAppFonts();
  });

  group('Copy', () {
    testWidgets('shows the English screen', (tester) async {
      await _open(tester);
      for (final text in _en) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
    });

    testWidgets('shows the Arabic screen', (tester) async {
      await _open(tester, locale: const Locale('ar'));
      for (final text in _ar) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
    });
  });

  group('UI', () {
    testWidgets('stacks the four buttons as in Figma (English)', (
      tester,
    ) async {
      await _open(tester);
      final keep = _button(tester, _en[3]);
      final raise = _button(tester, _en[4]);
      final schedule = _button(tester, _en[5]);
      final cancel = _button(tester, _en[6]);
      for (final r in [keep, raise, schedule, cancel]) {
        expect(r.left, 24);
        expect(r.right, 366);
        expect(r.height, 56);
      }
      expect(keep.top, 564);
      expect(raise.top, 632);
      expect(schedule.top, 700);
      expect(cancel.top, 768);
      expect(cancel.bottom, 824);
    });

    testWidgets('centres the circle, title and text above the buttons', (
      tester,
    ) async {
      await _open(tester);
      final circle = tester.getRect(
        find.byWidgetPredicate(
          (w) =>
              w is Container &&
              w.decoration is BoxDecoration &&
              (w.decoration! as BoxDecoration).shape == BoxShape.circle,
        ),
      );
      expect(circle.width, 96);
      expect(circle.height, 96);
      expect(circle.center.dx, 195);
      // 198 here: the test has no status bar, so the bar ends 39 higher than
      // in Figma (217) and the centred block moves up by half of that.
      expect(circle.top, closeTo(198, 2));
      final title = _text(tester, _en[1]);
      expect(title.center.dx, closeTo(195, 1));
      expect(title.top, greaterThan(circle.bottom));
      final message = _text(tester, _en[2]);
      expect(message.center.dx, closeTo(195, 1));
      expect(message.left, greaterThanOrEqualTo(24));
      expect(message.right, lessThanOrEqualTo(366));
      expect(message.bottom, lessThan(547));
    });

    testWidgets('uses the warning colours in light and dark', (tester) async {
      await _open(tester);
      expect(_circleColor(tester), const Color(0xFFFFF4CC));
      await _open(tester, themeMode: ThemeMode.dark);
      expect(_circleColor(tester), const Color(0xFF3A3218));
    });

    testWidgets('button variants follow the design', (tester) async {
      await _open(tester);
      TcButton button(String label) => tester.widget<TcButton>(
            find.ancestor(
                of: find.text(label), matching: find.byType(TcButton)),
          );
      expect(button(_en[3]).variant, TcButtonVariant.primary);
      expect(button(_en[4]).variant, TcButtonVariant.secondary);
      expect(button(_en[5]).variant, TcButtonVariant.secondary);
      expect(button(_en[6]).variant, TcButtonVariant.tertiary);
    });

    testWidgets('follows the theme', (tester) async {
      await _open(tester);
      final light =
          tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor;
      await _open(tester, themeMode: ThemeMode.dark);
      final dark =
          tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor;
      expect(light, isNot(dark));
    });
  });

  group('RTL', () {
    testWidgets('Arabic is right to left with the back arrow at the right', (
      tester,
    ) async {
      await _open(tester, locale: const Locale('ar'));
      final context = tester.element(find.byType(NoOneAvailableView));
      expect(Directionality.of(context), ui.TextDirection.rtl);
      final back = tester.getRect(find.bySemanticsLabel('رجوع').first);
      expect(back.center.dx, greaterThan(195));
    });

    testWidgets('Arabic buttons keep the same stack', (tester) async {
      await _open(tester, locale: const Locale('ar'));
      expect(_button(tester, _ar[3]).top, 564);
      expect(_button(tester, _ar[6]).bottom, 824);
      expect(_text(tester, _ar[1]).center.dx, closeTo(195, 1));
    });
  });

  group('Layout', () {
    for (final width in [320.0, 390.0, 834.0]) {
      testWidgets('no overflow at $width wide', (tester) async {
        await _open(tester, size: Size(width, 844));
        expect(tester.takeException(), isNull);
        await _open(tester, locale: const Locale('ar'), size: Size(width, 844));
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('does not stretch on a tablet', (tester) async {
      await _open(tester, size: const Size(834, 1112));
      expect(_button(tester, _en[3]).width, lessThan(834));
      expect(
        _button(tester, _en[3]).width,
        lessThanOrEqualTo(TcSizes.contentMaxWidth),
      );
    });

    testWidgets('the buttons stay pinned on a short screen', (tester) async {
      await _open(tester, size: const Size(390, 600));
      expect(tester.takeException(), isNull);
      expect(_button(tester, _en[6]).bottom, lessThanOrEqualTo(600));
    });

    testWidgets('scrolls instead of overflowing at 1.5x text', (tester) async {
      setScreenSize(tester, _phone);
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpApp(
        tester,
        locale: const Locale('en'),
        themeMode: ThemeMode.light,
        initialRoute: RouteNames.noOneAvailable,
      );
      expect(tester.takeException(), isNull);
      expect(find.text(_en[1]), findsOneWidget);
    });
  });

  group('Navigation', () {
    testWidgets('Back leaves the screen', (tester) async {
      await _open(tester, route: RouteNames.notifications);
      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .pushNamed(RouteNames.noOneAvailable);
      await settle(tester);
      expect(find.byType(NoOneAvailableView), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Back').hitTestable().first);
      await settle(tester);
      expect(find.byType(NoOneAvailableView), findsNothing);
    });

    for (final (i, screen) in [
      (3, YourRequestView),
      (4, RequestPersonView),
      (6, RequestCancelledView),
    ]) {
      testWidgets('${_en[i]} opens $screen', (tester) async {
        await setUpServices(tester);
        await _open(tester);
        await tester.tap(find.text(_en[i]));
        await settle(tester);
        expect(find.byType(screen), findsOneWidget);
        expect(find.byType(NoOneAvailableView), findsNothing);
      });
    }

    testWidgets('scheduling is not available yet', (tester) async {
      await _open(tester);
      await tester.tap(find.text(_en[5]));
      await settle(tester);
      expect(find.byType(NoOneAvailableView), findsOneWidget);
      expect(find.text('Not available in this app yet'), findsOneWidget);
    });
  });

  group('Accessibility', () {
    testWidgets('the title is a header and buttons are 48 or more', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      expect(
        tester.getSemantics(find.text(_en[1])),
        matchesSemantics(
          label: _en[1],
          isHeader: true,
          textDirection: ui.TextDirection.ltr,
        ),
      );
      for (final label in _en.sublist(3)) {
        expect(_button(tester, label).height, greaterThanOrEqualTo(48));
      }
      handle.dispose();
    });

    testWidgets('the decorative icon is hidden from screen readers', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      expect(
        find.bySemanticsLabel(RegExp('users', caseSensitive: false)),
        findsNothing,
      );
      handle.dispose();
    });
  });
}
