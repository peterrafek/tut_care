import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/theme/theme.dart' show TcSizes;
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/request/booking_status/views/booking_status_view.dart';
import 'package:tut_care/presention/request/report_sheet/views/report_sheet.dart';
import 'package:tut_care/presention/request/service_complete/views/service_complete_view.dart';

import '../../../helpers/pump_app.dart';

const _en = [
  'Report a problem with Peter',
  'Didn’t show up',
  'Asked for more money',
  'Made me feel unsafe',
  'Something else',
  'Block Peter',
  'He won’t see your future requests',
  'Call support now',
  'Cancel',
];

const _ar = [
  'الإبلاغ عن مشكلة مع بيتر',
  'لم يحضر',
  'طلب مبلغًا أكبر',
  'شعرت بعدم الأمان',
  'شيء آخر',
  'حظر بيتر',
  'لن يرى طلباتك القادمة',
  'اتصل بالدعم الآن',
  'إلغاء',
];

/// Opens the sheet over C28 and waits for it to settle.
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
    initialRoute: RouteNames.bookingStatus,
  );
  await tester.tap(
    find.text(
      locale.languageCode == 'ar' ? 'الإبلاغ عن مشكلة' : 'Report a problem',
    ),
  );
  await settle(tester);
}

Rect _button(WidgetTester tester, String label) => tester.getRect(
      find.ancestor(of: find.text(label), matching: find.byType(TcButton)),
    );

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await loadAppFonts();
  });

  group('Copy', () {
    testWidgets('shows the English sheet', (tester) async {
      await _open(tester);
      for (final t in _en) {
        expect(find.text(t), findsOneWidget, reason: t);
      }
    });

    testWidgets('shows the Arabic sheet', (tester) async {
      await _open(tester, locale: const Locale('ar'));
      for (final t in _ar) {
        expect(find.text(t), findsOneWidget, reason: t);
      }
    });
  });

  group('UI', () {
    testWidgets('lays the sheet out as in Figma (English)', (tester) async {
      await _open(tester);
      final sheet = tester.getRect(find.byType(ReportSheet));
      // The sheet runs to the bottom of the screen.
      expect(sheet.bottom, 844);
      expect(sheet.left, 0);
      expect(sheet.right, 390);
      // The title sits 16 under the handle; the card 16 under the title.
      final title = tester.getRect(find.text(_en[0]));
      final first = tester.getRect(find.text(_en[1]));
      final fourth = tester.getRect(find.text(_en[4]));
      expect(title.left, 24);
      // Rows are 65 apart (64 plus the 1px line).
      expect(tester.getRect(find.text(_en[2])).center.dy - first.center.dy, 65);
      expect(fourth.center.dy - first.center.dy, 195);
      expect(first.left, 41);
    });

    testWidgets('the card is 24 to 366 wide and 262 high', (tester) async {
      await _open(tester);
      final card = tester.getRect(
        find
            .ancestor(
              of: find.text(_en[1]),
              matching: find.byWidgetPredicate(
                (w) =>
                    w is Container &&
                    w.decoration is BoxDecoration &&
                    (w.decoration! as BoxDecoration).borderRadius != null,
              ),
            )
            .last,
      );
      expect(card.left, 24);
      expect(card.right, 366);
      expect(card.height, 262);
    });

    testWidgets('stacks the red button and Cancel as in Figma', (tester) async {
      await _open(tester);
      final call = _button(tester, _en[7]);
      final cancel = _button(tester, _en[8]);
      expect(call.left, 24);
      expect(call.right, 366);
      expect(call.height, 56);
      expect(cancel.top - call.bottom, 16);
      expect(cancel.height, 56);
      // 32 under Cancel.
      expect(844 - cancel.bottom, 32);
    });

    testWidgets('the call button is #DC2626 in light and dark', (tester) async {
      Color? fill() => tester
          .widget<TextButton>(
            find.descendant(
              of: find.ancestor(
                of: find.text(_en[7]),
                matching: find.byType(TcButton),
              ),
              matching: find.byType(TextButton),
            ),
          )
          .style!
          .backgroundColor!
          .resolve({});
      await _open(tester);
      expect(fill(), const Color(0xFFDC2626));
      await _open(tester, themeMode: ThemeMode.dark);
      expect(fill(), const Color(0xFFDC2626));
    });

    testWidgets('the block row has a lock, text and a 56 wide switch', (
      tester,
    ) async {
      await _open(tester);
      final block = tester.getRect(find.text(_en[5]));
      expect(block.left, 96);
      final sw = tester.getRect(find.byType(TcSwitch));
      expect(sw.width, 56);
      expect(sw.height, 32);
      expect(sw.right, 350);
    });

    testWidgets('the switch is off, then on after a tap, then off', (
      tester,
    ) async {
      await _open(tester);
      bool value() => tester.widget<TcSwitch>(find.byType(TcSwitch)).value;
      expect(value(), isFalse);
      await tester.tap(find.text(_en[5]));
      await tester.pump();
      expect(value(), isTrue);
      await tester.tap(find.byType(TcSwitch));
      await tester.pump();
      expect(value(), isFalse);
    });
  });

  group('RTL', () {
    testWidgets('Arabic is right to left, chevrons at the left', (
      tester,
    ) async {
      await _open(tester, locale: const Locale('ar'));
      final context = tester.element(find.byType(ReportSheet));
      expect(Directionality.of(context), ui.TextDirection.rtl);
      final text = tester.getRect(find.text(_ar[1]));
      expect(text.right, closeTo(349, 1));
      final title = tester.getRect(find.text(_ar[0]));
      expect(title.right, closeTo(366, 1));
      // The switch moves to the left, the lock to the right.
      expect(tester.getRect(find.byType(TcSwitch)).left, 40);
    });
  });

  group('Layout', () {
    for (final w in [320.0, 390.0, 834.0]) {
      testWidgets('no overflow at $w wide', (tester) async {
        await _open(tester, size: Size(w, 844));
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
        await _open(tester, locale: const Locale('ar'), size: Size(w, 844));
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('does not stretch on a tablet', (tester) async {
      await _open(tester, size: const Size(834, 1112));
      final sheet = tester.getRect(find.byType(ReportSheet));
      expect(sheet.width, lessThanOrEqualTo(TcSizes.contentMaxWidth));
    });

    testWidgets('scrolls on a short screen without overflowing', (
      tester,
    ) async {
      await _open(tester, size: const Size(390, 520));
      expect(tester.takeException(), isNull);
      expect(find.byType(SingleChildScrollView), findsWidgets);
    });

    testWidgets('large text does not overflow', (tester) async {
      setScreenSize(tester, const Size(390, 844));
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpApp(
        tester,
        locale: const Locale('en'),
        themeMode: ThemeMode.light,
        initialRoute: RouteNames.bookingStatus,
      );
      await tester.ensureVisible(find.text('Report a problem'));
      await tester.pump();
      await tester.tap(find.text('Report a problem'));
      await settle(tester);
      expect(tester.takeException(), isNull);
      expect(find.text(_en[0]), findsOneWidget);
    });
  });

  group('Opening and closing', () {
    testWidgets('C28 "Report a problem" opens the sheet; Cancel closes it', (
      tester,
    ) async {
      await _open(tester);
      expect(find.byType(ReportSheet), findsOneWidget);
      await tester.tap(find.text(_en[8]));
      await settle(tester);
      expect(find.byType(ReportSheet), findsNothing);
      expect(find.byType(BookingStatusView), findsOneWidget);
    });

    testWidgets('C30 "Report a problem" opens the sheet', (tester) async {
      setScreenSize(tester, const Size(390, 844));
      await pumpApp(
        tester,
        locale: const Locale('en'),
        themeMode: ThemeMode.light,
        initialRoute: RouteNames.serviceComplete,
      );
      await tester.tap(find.text('Report a problem'));
      await settle(tester);
      expect(find.byType(ReportSheet), findsOneWidget);
      expect(find.text(_en[0]), findsOneWidget);
      await tester.tap(find.text(_en[8]));
      await settle(tester);
      expect(find.byType(ServiceCompleteView), findsOneWidget);
    });

    testWidgets('tapping outside the sheet closes it', (tester) async {
      await _open(tester);
      await tester.tapAt(const Offset(195, 40));
      await settle(tester);
      expect(find.byType(ReportSheet), findsNothing);
    });

    for (final i in [1, 2, 3, 4, 7]) {
      testWidgets('${_en[i]}: not available yet, said in the sheet', (
        tester,
      ) async {
        await _open(tester);
        expect(find.byType(TcBanner), findsNothing);
        await tester.tap(find.text(_en[i]));
        await settle(tester);
        expect(find.byType(ReportSheet), findsOneWidget);
        expect(
          find.text('Not available in this app yet').hitTestable(),
          findsOneWidget,
        );
      });
    }

    testWidgets('/reportSheet opens the sheet on its own', (tester) async {
      setScreenSize(tester, const Size(390, 844));
      await pumpApp(
        tester,
        locale: const Locale('en'),
        themeMode: ThemeMode.light,
        initialRoute: RouteNames.reportSheet,
      );
      await settle(tester);
      expect(find.byType(ReportSheet), findsOneWidget);
    });
  });

  group('Accessibility', () {
    testWidgets('the title is a header and targets are 48 or more', (
      tester,
    ) async {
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
      for (final l in [_en[7], _en[8]]) {
        expect(_button(tester, l).height, greaterThanOrEqualTo(48));
      }
      for (final l in _en.sublist(1, 5)) {
        final row = tester.getRect(
          find.ancestor(of: find.text(l), matching: find.byType(TcListRow)),
        );
        expect(row.height, greaterThanOrEqualTo(48));
      }
      handle.dispose();
    });

    testWidgets('the block row is announced as one switch', (tester) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      final node = tester.getSemantics(find.text(_en[5]));
      expect(node.label, '${_en[5]}\n${_en[6]}');
      expect(node.flagsCollection.isToggled != ui.Tristate.none, isTrue);
      expect(node.flagsCollection.isToggled, ui.Tristate.isFalse);
      expect(node.getSemanticsData().hasAction(ui.SemanticsAction.tap), isTrue);
      handle.dispose();
    });
  });
}
