import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/theme/theme.dart';
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/request/booking_status/views/booking_status_view.dart';
import 'package:tut_care/presention/request/your_request/views/your_request_view.dart';

import '../../../helpers/pump_app.dart';

const Size _phone = Size(390, 844);

/// A widget test with semantics switched on, switched off again afterwards.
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

/// Opens C28 on its own route.
Future<void> _open(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  ThemeMode themeMode = ThemeMode.light,
  Size size = _phone,
}) async {
  setScreenSize(tester, size);
  await pumpApp(
    tester,
    locale: locale,
    themeMode: themeMode,
    initialRoute: RouteNames.bookingStatus,
  );
}

/// Opens C23, as the app does before C28.
Future<void> _openRequest(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
}) async {
  setScreenSize(tester, _phone);
  await pumpApp(tester, locale: locale, initialRoute: RouteNames.yourRequest);
}

const _en = [
  'Your booking',
  'Peter Sherif',
  '4.8 stars · Visual guidance',
  'Peter is on the way',
  'About 15 minutes · 80 EGP',
  'Meeting point',
  '12 Tahrir St entrance',
  'Share booking details',
  'Send to someone you trust',
  'Report a problem',
  'Safety, payment or no-show',
  'Call Peter',
  'Cancel booking',
];

const _ar = [
  'حجزك',
  'بيتر شريف',
  '٤٫٨ نجوم · إرشاد بصري',
  'بيتر في الطريق',
  'حوالي ١٥ دقيقة · ٨٠ ج.م',
  'مكان اللقاء',
  'مدخل ١٢ شارع التحرير',
  'مشاركة تفاصيل الحجز',
  'أرسلها إلى شخص تثق به',
  'الإبلاغ عن مشكلة',
  'الأمان أو الدفع أو عدم الحضور',
  'اتصل ببيتر',
  'إلغاء الحجز',
];

Finder _card(Finder inner) =>
    find.ancestor(of: inner, matching: find.byType(Container)).last;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await loadAppFonts();
  });

  group('UI', () {
    for (final entry in {
      const Locale('en'): _en,
      const Locale('ar'): _ar,
    }.entries) {
      testWidgets('shows the booking in ${entry.key.languageCode}', (
        tester,
      ) async {
        await _open(tester, locale: entry.key);
        for (final copy in entry.value) {
          expect(find.text(copy), findsWidgets, reason: copy);
        }
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('has the same parts in every variant', (tester) async {
      // One structure for all four variants: both buttons on the assistant
      // card, the share and report rows, the call and cancel buttons.
      for (final theme in const [ThemeMode.light, ThemeMode.dark]) {
        await _open(tester, themeMode: theme);
        expect(find.byType(TcListRow), findsNWidgets(2));
        expect(find.bySemanticsLabel('Call Peter'), findsWidgets);
        expect(find.byType(TcButton), findsNWidgets(2));
      }
    });

    testWidgets('lays the cards out as in Figma (English, 390 wide)', (
      tester,
    ) async {
      await _open(tester);

      final header = tester.getRect(_card(find.text('Peter Sherif')));
      expect(header.left, closeTo(24, 0.5));
      expect(header.right, closeTo(366, 0.5));
      expect(header.height, closeTo(111, 1));

      final status = tester.getRect(
        find
            .ancestor(
              of: find.text('Peter is on the way'),
              matching: find.byType(Container),
            )
            .first,
      );
      expect(status.height, closeTo(102, 0.5));
      expect(status.top - header.bottom, closeTo(16, 0.5));

      final meeting = tester.getRect(_card(find.text('Meeting point')));
      expect(meeting.top - status.bottom, closeTo(16, 0.5));
      expect(meeting.height, closeTo(86, 1));

      // The label wraps onto two lines, as in the design.
      expect(tester.getSize(find.text('Meeting point')).height, closeTo(48, 1));

      // List rows are 74 tall and 16 apart.
      final share = tester.getRect(find.byType(TcListRow).first);
      final report = tester.getRect(find.byType(TcListRow).last);
      expect(share.height, closeTo(74, 0.5));
      expect(report.top - share.bottom, closeTo(16, 0.5));
      expect(share.top - meeting.bottom, closeTo(16, 0.5));
      expect(tester.takeException(), isNull);
    });

    testWidgets('the call and chat buttons are 56 round buttons', (
      tester,
    ) async {
      await _open(tester);
      for (final label in const ['Call Peter', 'Message Peter']) {
        final inkWells = find.descendant(
          of: find.bySemanticsLabel(label).first,
          matching: find.byType(InkWell),
        );
        expect(inkWells, findsOneWidget, reason: label);
        final size = tester.getSize(inkWells);
        expect(size, const Size.square(56), reason: label);
      }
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

          // The status card is the brand colour with text on it.
          final status = tester.widget<Material>(
            find
                .ancestor(
                  of: find.text(copy[3]),
                  matching: find.byType(Material),
                )
                .first,
          );
          expect(status.color, colors.bgBrand);
          expect(
            tester.widget<Text>(find.text(copy[3])).style!.color,
            colors.textOnBrand,
          );

          // The cards are raised, with a subtle outline.
          for (final inner in [copy[1], copy[5]]) {
            final decoration = tester
                .widget<Container>(_card(find.text(inner)))
                .decoration! as BoxDecoration;
            expect(decoration.color, colors.bgSurfaceRaised, reason: inner);
            expect(
              (decoration.border! as Border).top.color,
              colors.borderSubtle,
              reason: inner,
            );
            expect(decoration.boxShadow, isNotEmpty, reason: inner);
          }

          // The chat button is filled, the call button quiet.
          Color circle(String label) => tester
              .widget<Material>(
                find
                    .descendant(
                      of: find.bySemanticsLabel(label).first,
                      matching: find.byType(Material),
                    )
                    .first,
              )
              .color!;
          expect(circle(copy[11]), colors.bgBrandSubtle);
          expect(
            circle(locale.languageCode == 'ar' ? 'راسل بيتر' : 'Message Peter'),
            colors.bgBrand,
          );

          // Call is the primary button.
          final call = tester.widget<TextButton>(
            find.ancestor(
              of: find.text(copy[11]),
              matching: find.byType(TextButton),
            ),
          );
          expect(call.style!.backgroundColor!.resolve({}), colors.bgBrand);
          expect(tester.takeException(), isNull);
        });
      }
    }

    testWidgets('follows a light/dark switch while it is open', (tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      await _open(tester, themeMode: ThemeMode.system);

      Color? canvas() =>
          tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor;
      expect(canvas(), TcColors.light.bgCanvas);

      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      await settle(tester);
      expect(canvas(), TcColors.dark.bgCanvas);
    });
  });

  group('Arabic is right to left', () {
    testWidgets('runs right to left with the back button at the end', (
      tester,
    ) async {
      await _open(tester, locale: const Locale('ar'));
      expect(
        Directionality.of(tester.element(find.byType(BookingStatusView))),
        ui.TextDirection.rtl,
      );
      expect(
        tester.getCenter(find.bySemanticsLabel('رجوع')).dx,
        greaterThan(300),
      );
    });

    testWidgets('swaps the buttons on the assistant card', (tester) async {
      Offset centre(String label) =>
          tester.getCenter(find.bySemanticsLabel(label).first);

      await _open(tester);
      final enCall = centre('Call Peter').dx;
      final enChat = centre('Message Peter').dx;
      expect(enCall, lessThan(enChat));
      expect(enChat, greaterThan(300));
    });

    testWidgets('puts the Arabic call button left of the chat button', (
      tester,
    ) async {
      await _open(tester, locale: const Locale('ar'));
      final call =
          tester.getCenter(find.bySemanticsLabel('اتصل ببيتر').first).dx;
      final chat = tester.getCenter(find.bySemanticsLabel('راسل بيتر')).dx;
      // Chat comes first in reading order, so it is leftmost in RTL.
      expect(chat, lessThan(call));
      expect(call, lessThan(200));
    });

    testWidgets('the name is on the right of the assistant card', (
      tester,
    ) async {
      await _open(tester, locale: const Locale('ar'));
      expect(tester.getRect(find.text('بيتر شريف')).right, closeTo(349, 1));
      // The status badge is first, 20 in from the card edge, with the text 16
      // after it.
      expect(
        tester.getRect(find.text('بيتر في الطريق')).right,
        closeTo(274, 1),
      );
    });

    testWidgets('the meeting label is on the right, the place on the left', (
      tester,
    ) async {
      await _open(tester, locale: const Locale('ar'));
      final label = tester.getCenter(find.text('مكان اللقاء')).dx;
      final value = tester.getCenter(find.text('مدخل ١٢ شارع التحرير')).dx;
      expect(label, greaterThan(value));
      // One line in Arabic, so the card is shorter than in English.
      expect(
        tester.getRect(_card(find.text('مكان اللقاء'))).height,
        closeTo(66, 1),
      );
    });
  });

  group('Layout', () {
    const sizes = {
      'small phone': Size(320, 640),
      'phone': Size(390, 844),
      'tablet': Size(834, 1194),
    };
    for (final size in sizes.entries) {
      for (final locale in const [Locale('en'), Locale('ar')]) {
        testWidgets('no overflow on a ${size.key} in ${locale.languageCode}', (
          tester,
        ) async {
          await _open(tester, locale: locale, size: size.value);
          expect(tester.takeException(), isNull);
        });
      }
    }

    testWidgets('does not stretch across a tablet', (tester) async {
      await _open(tester, size: const Size(834, 1194));
      final card = tester.getRect(_card(find.text('Peter Sherif')));
      expect(card.width, lessThanOrEqualTo(TcSizes.contentMaxWidth));
      expect(card.center.dx, closeTo(417, 1));
      expect(
        tester.getSize(find.byType(TextButton).first).width,
        lessThanOrEqualTo(TcSizes.contentMaxWidth),
      );
    });

    testWidgets('keeps Call and Cancel pinned while the booking scrolls', (
      tester,
    ) async {
      await _open(tester, size: const Size(390, 500));
      final before = tester.getTopLeft(find.text('Call Peter').last).dy;
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -500),
      );
      await settle(tester);
      expect(tester.getTopLeft(find.text('Call Peter').last).dy, before);
      expect(
        tester.getTopLeft(find.text('Report a problem')).dy,
        lessThan(before),
      );
      expect(tester.takeException(), isNull);
    });

    for (final locale in const [Locale('en'), Locale('ar')]) {
      testWidgets(
        'large text scrolls instead of overflowing (${locale.languageCode})',
        (tester) async {
          tester.platformDispatcher.textScaleFactorTestValue = 2.0;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          await _open(tester, locale: locale);
          expect(tester.takeException(), isNull);
          expect(find.byType(SingleChildScrollView), findsWidgets);
        },
      );
    }
  });

  group('Opening and closing', () {
    testWidgets('Accept on the first offer of C23 opens C28', (tester) async {
      await _openRequest(tester);
      expect(find.byType(BookingStatusView), findsNothing);

      await tester.tap(find.text('Accept').first);
      await settle(tester);

      expect(find.byType(BookingStatusView), findsOneWidget);
      expect(find.text('Your booking'), findsOneWidget);
      expect(find.text('Peter is on the way'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the Arabic Accept opens the Arabic booking', (tester) async {
      await _openRequest(tester, locale: const Locale('ar'));
      await tester.tap(find.text('قبول ٨٠ ج.م').first);
      await settle(tester);

      expect(find.byType(BookingStatusView), findsOneWidget);
      expect(find.text('حجزك'), findsOneWidget);
    });

    testWidgets('Back returns to C23', (tester) async {
      await _openRequest(tester);
      await tester.tap(find.text('Accept').first);
      await settle(tester);

      await tester.tap(
        find.bySemanticsLabel('Back').hitTestable().first,
        warnIfMissed: false,
      );
      await settle(tester);

      expect(find.byType(BookingStatusView), findsNothing);
      expect(find.byType(YourRequestView), findsOneWidget);
      expect(find.text('2 offers so far'), findsOneWidget);
    });

    testWidgets('Back in Arabic returns to C23', (tester) async {
      await _openRequest(tester, locale: const Locale('ar'));
      await tester.tap(find.text('قبول ٨٠ ج.م').first);
      await settle(tester);

      await tester.tap(
        find.bySemanticsLabel('رجوع').hitTestable().first,
        warnIfMissed: false,
      );
      await settle(tester);

      expect(find.byType(BookingStatusView), findsNothing);
      expect(find.byType(YourRequestView), findsOneWidget);
    });

    testWidgets('the second offer\'s Accept does not open C28', (tester) async {
      await _openRequest(tester);
      final accepts = find.text('Accept');
      expect(accepts, findsNWidgets(2));
      await tester.ensureVisible(accepts.last);
      await settle(tester);
      await tester.tap(accepts.last);
      await settle(tester);

      // There is no design for a booking with Kareem.
      expect(find.byType(BookingStatusView), findsNothing);
      expect(find.byType(YourRequestView), findsOneWidget);
    });

    testWidgets('C28 can be opened and closed again', (tester) async {
      await _openRequest(tester);
      for (var i = 0; i < 2; i++) {
        await tester.tap(find.text('Accept').first);
        await settle(tester);
        expect(find.byType(BookingStatusView), findsOneWidget);
        await tester.tap(
          find.bySemanticsLabel('Back').hitTestable().first,
          warnIfMissed: false,
        );
        await settle(tester);
        expect(find.byType(BookingStatusView), findsNothing);
      }
    });

    testWidgets('the actions that need a backend stay on the screen', (
      tester,
    ) async {
      await _open(tester);
      for (final label in const [
        'Share booking details',
        'Report a problem',
        'Cancel booking',
      ]) {
        await tester.tap(find.text(label));
        await settle(tester);
        expect(find.byType(BookingStatusView), findsOneWidget, reason: label);
      }
      await tester.tap(find.text('Call Peter').last);
      await settle(tester);
      expect(find.byType(BookingStatusView), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('Accessibility', () {
    semanticsWidgets('the screen title is a header', (tester) async {
      await _open(tester);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Your booking')),
        isSemantics(label: 'Your booking', isHeader: true),
      );
    });

    semanticsWidgets('the buttons are buttons with labels', (tester) async {
      await _open(tester);
      for (final label in const ['Back', 'Message Peter', 'Cancel booking']) {
        expect(
          tester.getSemantics(find.bySemanticsLabel(label).first),
          isSemantics(label: label, isButton: true, hasTapAction: true),
          reason: label,
        );
      }
      // The icon button and the pinned button both say "Call Peter".
      expect(find.bySemanticsLabel('Call Peter'), findsNWidgets(2));
    });

    semanticsWidgets('Arabic labels are Arabic', (tester) async {
      await _open(tester, locale: const Locale('ar'));
      for (final label in const ['رجوع', 'راسل بيتر', 'إلغاء الحجز']) {
        expect(
          tester.getSemantics(find.bySemanticsLabel(label).first),
          isSemantics(label: label, isButton: true, hasTapAction: true),
          reason: label,
        );
      }
    });

    semanticsWidgets('the status is read as one item', (tester) async {
      await _open(tester);
      final status = tester.getSemantics(
        find.bySemanticsLabel(RegExp('Peter is on the way')),
      );
      expect(status.label, contains('About 15 minutes · 80 EGP'));
    });

    semanticsWidgets('the meeting point is read as its label and its place', (
      tester,
    ) async {
      await _open(tester);
      final meeting = tester.getSemantics(
        find.bySemanticsLabel(RegExp('Meeting point')),
      );
      expect(meeting.label, contains('12 Tahrir St entrance'));
    });

    semanticsWidgets('the rows are buttons read with their subtitle', (
      tester,
    ) async {
      await _open(tester);
      for (final label in const ['Share booking details', 'Report a problem']) {
        final row = tester.getSemantics(
          find.bySemanticsLabel(RegExp(label)).first,
        );
        expect(row.label, contains(label));
        expect(row, isSemantics(isButton: true), reason: label);
      }
    });

    semanticsWidgets('tap targets are at least 48 × 48', (tester) async {
      await _open(tester);
      for (final finder in [
        find.bySemanticsLabel('Back'),
        find.bySemanticsLabel('Message Peter'),
        find.bySemanticsLabel('Cancel booking'),
        find.byType(TcListRow).first,
        find.byType(TcListRow).last,
      ]) {
        final size = tester.getSize(finder.first);
        expect(size.width, greaterThanOrEqualTo(48));
        expect(size.height, greaterThanOrEqualTo(48));
      }
    });

    testWidgets('text grows with the text size setting', (tester) async {
      await _open(tester);
      final normal = tester.getSize(find.text('Peter is on the way')).height;

      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _open(tester);
      final large = tester.getSize(find.text('Peter is on the way')).height;
      expect(large, greaterThan(normal * 1.3));
    });
  });
}
