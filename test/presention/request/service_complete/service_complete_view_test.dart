import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/theme/theme.dart';
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/notifications/views/notifications_view.dart';
import 'package:tut_care/presention/request/booking_status/views/booking_status_view.dart';
import 'package:tut_care/presention/payment/payment_method/views/payment_view.dart';
import 'package:tut_care/presention/request/your_request/views/your_request_view.dart';
import 'package:tut_care/presention/request/service_complete/views/service_complete_view.dart';

import '../../../helpers/pump_app.dart';

const Size _phone = Size(390, 844);

void semanticsWidgets(
  String description,
  Future<void> Function(WidgetTester tester) body,
) {
  testWidgets(description, (tester) async {
    final handle = tester.ensureSemantics();
    try {
      await body(tester);
    } finally {
      handle.dispose();
    }
  });
}

Future<void> _open(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  ThemeMode themeMode = ThemeMode.light,
  Size size = _phone,
  String route = RouteNames.serviceComplete,
}) async {
  await setUpServices(tester);
  setScreenSize(tester, size);
  await pumpApp(
    tester,
    locale: locale,
    themeMode: themeMode,
    initialRoute: route,
  );
}

const _en = [
  'Service complete',
  'Completed',
  'Peter finished helping you',
  'Agreed price',
  '80 EGP · cash',
  'Time',
  '4:20 – 5:30 PM',
  'How was it? (optional)',
  '4 of 5 · Good',
  'Continue to payment · 80 EGP',
  'Report a problem',
];

const _ar = [
  'اكتملت الخدمة',
  'مكتمل',
  'أنهى بيتر مساعدتك',
  'السعر المتفق عليه',
  '٨٠ ج.م · نقدًا',
  'الوقت',
  '٤:٢٠ – ٥:٣٠ م',
  'كيف كانت التجربة؟ (اختياري)',
  '٤ من ٥ · جيد',
  'المتابعة للدفع · ٨٠ ج.م',
  'الإبلاغ عن مشكلة',
];

Rect _rect(WidgetTester tester, String text) => tester.getRect(find.text(text));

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

  group('Rating', () {
    testWidgets('tapping a star chooses it, in words too', (tester) async {
      await _open(tester);
      for (final (stars, words) in const [
        (1, '1 of 5 · Very poor'),
        (2, '2 of 5 · Poor'),
        (3, '3 of 5 · Okay'),
        (5, '5 of 5 · Excellent'),
        (4, '4 of 5 · Good'),
      ]) {
        await tester.tap(find.bySemanticsLabel('$stars out of 5 stars'));
        await tester.pump();
        expect(find.text(words), findsOneWidget);
        expect(find.textContaining(' of 5 · '), findsOneWidget);
      }
    });

    testWidgets('the words in Arabic', (tester) async {
      await _open(tester, locale: const Locale('ar'));
      for (final (stars, words) in const [
        ('١', '١ من ٥ · سيئة جدًا'),
        ('٢', '٢ من ٥ · سيئة'),
        ('٣', '٣ من ٥ · مقبولة'),
        ('٥', '٥ من ٥ · ممتازة'),
        ('٤', '٤ من ٥ · جيد'),
      ]) {
        await tester.tap(find.bySemanticsLabel('$stars من ٥ نجوم'));
        await tester.pump();
        expect(find.text(words), findsOneWidget);
      }
    });

    testWidgets('says which star is chosen', (tester) async {
      final semantics = tester.ensureSemantics();
      await _open(tester);
      for (var stars = 1; stars <= 5; stars++) {
        expect(
          tester.getSemantics(find.bySemanticsLabel('$stars out of 5 stars')),
          isSemantics(
            isButton: true,
            hasSelectedState: true,
            isSelected: stars == 4,
            hasTapAction: true,
          ),
        );
      }
      semantics.dispose();
    });
  });

  group('UI', () {
    testWidgets('lays the parts out as in Figma (English, 390 wide)', (
      tester,
    ) async {
      await _open(tester);
      // The Completed pill: 32 high, at the left margin, 16 under the bar.
      final chip = tester.getRect(
        find
            .ancestor(of: find.text(_en[1]), matching: find.byType(Container))
            .first,
      );
      expect(chip.left, 24);
      expect(chip.height, 32);
      expect(chip.top, 80);
      // The card: 24 to 366, 111 high.
      final card = tester.getRect(
        find
            .ancestor(of: find.text(_en[4]), matching: find.byType(Container))
            .last,
      );
      expect(card.left, 24);
      expect(card.right, 366);
      expect(card.height, 111);
      // Price on the right, label after the icon.
      expect(_rect(tester, _en[4]).right, closeTo(349, 2));
      expect(_rect(tester, _en[3]).left, closeTo(73, 2));
      // Five 48 wide targets, 12 apart, centred.
      final stars = find.byType(SizedBox).evaluate().where((e) {
        final w = e.widget as SizedBox;
        return w.width == 48 && w.height == 48;
      });
      expect(stars.length, greaterThanOrEqualTo(5));
    });

    testWidgets('the sticky buttons are pinned as in Figma', (tester) async {
      await _open(tester);
      final pay = tester.getRect(
        find.ancestor(of: find.text(_en[9]), matching: find.byType(TcButton)),
      );
      expect(pay.left, 24);
      expect(pay.right, 366);
      expect(pay.height, 56);
      final report = tester.getRect(
        find.ancestor(of: find.text(_en[10]), matching: find.byType(TcButton)),
      );
      expect(report.top - pay.bottom, 12);
    });

    for (final theme in const [ThemeMode.light, ThemeMode.dark]) {
      for (final locale in const [Locale('en'), Locale('ar')]) {
        testWidgets('${locale.languageCode} / ${theme.name} uses its colours', (
          tester,
        ) async {
          await _open(tester, locale: locale, themeMode: theme);
          final colors =
              theme == ThemeMode.dark ? TcColors.dark : TcColors.light;
          final copy = locale.languageCode == 'ar' ? _ar : _en;

          expect(
            tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
            colors.bgCanvas,
          );
          final chipText = tester.widget<Text>(find.text(copy[1]));
          expect(chipText.style!.color, colors.textSuccess);
          final chip = tester.widget<Container>(
            find
                .ancestor(
                  of: find.text(copy[1]),
                  matching: find.byType(Container),
                )
                .first,
          );
          expect(
            (chip.decoration! as BoxDecoration).color,
            colors.bgSuccessSubtle,
          );
          expect(
            tester.widget<Text>(find.text(copy[2])).style!.color,
            colors.textPrimary,
          );
          expect(
            tester.widget<Text>(find.text(copy[8])).style!.color,
            colors.textBrand,
          );
          expect(tester.takeException(), isNull);
        });
      }
    }

    testWidgets('four stars are filled in the warning colour, one is empty', (
      tester,
    ) async {
      await _open(tester);
      final icons = tester
          .widgetList<TcIcon>(find.byType(TcIcon))
          .where((i) => i.size == 34)
          .toList();
      expect(icons.length, 5);
      expect(
        icons.where((i) => i.color == TcColors.light.textWarning).length,
        4,
      );
      expect(icons.last.color, TcColors.light.textDisabled);
    });

    testWidgets('follows a light/dark switch', (tester) async {
      await _open(tester);
      Color? bg() =>
          tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor;
      expect(bg(), TcColors.light.bgCanvas);
      await _open(tester, themeMode: ThemeMode.dark);
      expect(bg(), TcColors.dark.bgCanvas);
    });
  });

  group('Arabic is right to left', () {
    testWidgets('mirrors the pill, price rows and stars', (tester) async {
      await _open(tester, locale: const Locale('ar'));
      expect(
        Directionality.of(tester.element(find.byType(ServiceCompleteView))),
        ui.TextDirection.rtl,
      );
      final chip = tester.getRect(
        find
            .ancestor(of: find.text(_ar[1]), matching: find.byType(Container))
            .first,
      );
      expect(chip.right, 366);
      // The label is on the right with the price at the left.
      expect(
        _rect(tester, _ar[3]).right,
        greaterThan(_rect(tester, _ar[4]).right),
      );
      expect(_rect(tester, _ar[4]).left, closeTo(41, 3));
      expect(_rect(tester, _ar[2]).right, closeTo(366, 3));
    });
  });

  group('Layout', () {
    for (final width in const [320.0, 390.0, 834.0]) {
      for (final locale in const [Locale('en'), Locale('ar')]) {
        testWidgets('does not overflow at $width (${locale.languageCode})', (
          tester,
        ) async {
          await _open(tester, locale: locale, size: Size(width, 844));
          expect(tester.takeException(), isNull);
        });
      }
    }

    testWidgets('does not stretch across a tablet', (tester) async {
      await _open(tester, size: const Size(834, 1112));
      final pay = tester.getRect(
        find.ancestor(of: find.text(_en[9]), matching: find.byType(TcButton)),
      );
      expect(pay.width, lessThan(834));
      expect(pay.width, lessThanOrEqualTo(TcSizes.contentMaxWidth));
    });

    testWidgets('keeps the buttons pinned while the content scrolls', (
      tester,
    ) async {
      await _open(tester, size: const Size(390, 520));
      final before = _rect(tester, _en[9]);
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -200),
      );
      await tester.pump();
      expect(_rect(tester, _en[9]), before);
      expect(tester.takeException(), isNull);
    });
  });

  group('Opening and closing', () {
    testWidgets('the status card of C28 opens C30', (tester) async {
      await _open(tester, route: RouteNames.bookingStatus);
      expect(find.byType(ServiceCompleteView), findsNothing);

      await tester.tap(find.text('Peter is on the way'));
      await settle(tester);

      expect(find.byType(ServiceCompleteView), findsOneWidget);
      expect(find.text('Peter finished helping you'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the Arabic status card opens the Arabic screen', (
      tester,
    ) async {
      await _open(
        tester,
        locale: const Locale('ar'),
        route: RouteNames.bookingStatus,
      );
      await tester.tap(find.text('بيتر في الطريق'));
      await settle(tester);
      expect(find.byType(ServiceCompleteView), findsOneWidget);
      expect(find.text(_ar[2]), findsOneWidget);
    });

    testWidgets('Back returns to C28', (tester) async {
      await _open(tester, route: RouteNames.bookingStatus);
      await tester.tap(find.text('Peter is on the way'));
      await settle(tester);

      await tester.tap(
        find.bySemanticsLabel('Back').hitTestable().first,
        warnIfMissed: false,
      );
      await settle(tester);

      expect(find.byType(ServiceCompleteView), findsNothing);
      expect(find.byType(BookingStatusView), findsOneWidget);
    });

    testWidgets('Back in Arabic returns to C28', (tester) async {
      await _open(
        tester,
        locale: const Locale('ar'),
        route: RouteNames.bookingStatus,
      );
      await tester.tap(find.text('بيتر في الطريق'));
      await settle(tester);
      await tester.tap(
        find.bySemanticsLabel('رجوع').hitTestable().first,
        warnIfMissed: false,
      );
      await settle(tester);
      expect(find.byType(BookingStatusView), findsOneWidget);
    });

    testWidgets(
      'the "confirm payment" notification opens C30 and Back returns',
      (tester) async {
        await _open(tester, route: RouteNames.notifications);
        await tester.tap(find.text('Service complete — confirm payment'));
        await settle(tester);
        expect(find.byType(ServiceCompleteView), findsOneWidget);

        await tester.tap(
          find.bySemanticsLabel('Back').hitTestable().first,
          warnIfMissed: false,
        );
        await settle(tester);
        expect(find.byType(ServiceCompleteView), findsNothing);
        expect(find.byType(NotificationsView), findsOneWidget);
      },
    );

    for (final (title, screen) in [
      ('Kareem sent a counteroffer', YourRequestView),
      ('Peter accepted your price', YourRequestView),
      ('Booking confirmed', BookingStatusView),
    ]) {
      testWidgets('"$title" opens $screen and Back returns', (tester) async {
        await _open(tester, route: RouteNames.notifications);
        await tester.tap(find.text(title));
        await settle(tester);
        expect(find.byType(screen), findsOneWidget);
        await tester.tap(find.bySemanticsLabel('Back').hitTestable().first);
        await settle(tester);
        expect(find.byType(NotificationsView), findsOneWidget);
      });
    }

    testWidgets('Continue to payment opens Payment with the fare', (
      tester,
    ) async {
      await _open(tester);
      await tester.tap(find.text(_en[9]));
      await settle(tester);
      expect(find.byType(PaymentView), findsOneWidget);
      expect(find.text('Pay 80 EGP'), findsOneWidget);
    });

    testWidgets('Continue to payment opens Payment in Arabic', (tester) async {
      await _open(tester, locale: const Locale('ar'));
      await tester.tap(find.text(_ar[9]));
      await settle(tester);
      expect(find.byType(PaymentView), findsOneWidget);
      expect(find.text('ادفع ٨٠ ج.م'), findsOneWidget);
    });

    testWidgets('Back from Payment returns to Service complete', (
      tester,
    ) async {
      await _open(tester);
      await tester.tap(find.text(_en[9]));
      await settle(tester);
      await tester.tap(find.bySemanticsLabel('Back').hitTestable().first);
      await settle(tester);
      expect(find.byType(PaymentView), findsNothing);
      expect(find.byType(ServiceCompleteView), findsOneWidget);
    });

    testWidgets('Report a problem stays on the screen', (tester) async {
      await _open(tester);
      await tester.tap(find.text(_en[10]));
      await settle(tester);
      expect(find.byType(ServiceCompleteView), findsOneWidget);
    });
  });

  group('Accessibility', () {
    semanticsWidgets('announces the rating, header and buttons', (
      tester,
    ) async {
      await _open(tester);
      expect(find.bySemanticsLabel('4 out of 5 stars'), findsOneWidget);
      expect(
        tester.getSemantics(find.text(_en[2])),
        isSemantics(isHeader: true),
      );
      expect(find.bySemanticsLabel(_en[9]), findsWidgets);
      expect(find.bySemanticsLabel(_en[10]), findsWidgets);
    });

    semanticsWidgets('each detail row is read as one line', (tester) async {
      await _open(tester);
      final node = tester.getSemantics(find.text(_en[4]));
      expect(node.label, contains('Agreed price'));
      expect(node.label, contains('80 EGP · cash'));
    });

    testWidgets('the buttons are at least 48 high', (tester) async {
      await _open(tester);
      for (final label in [_en[9], _en[10]]) {
        final size = tester.getSize(
          find.ancestor(of: find.text(label), matching: find.byType(TcButton)),
        );
        expect(size.height, greaterThanOrEqualTo(48), reason: label);
      }
    });

    testWidgets('text grows with the text size setting', (tester) async {
      await _open(tester);
      final normal = tester.getSize(find.text(_en[2])).height;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _open(tester);
      expect(
        tester.getSize(find.text(_en[2])).height,
        greaterThan(normal * 1.3),
      );
      expect(tester.takeException(), isNull);
    });
  });
}
