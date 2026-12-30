import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/l10n/app_language.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/theme/theme.dart';
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/bookings/views/bookings_view.dart';
import 'package:tut_care/presention/home/views/home_view.dart';
import 'package:tut_care/presention/profile/views/profile_view.dart';
import 'package:tut_care/presention/request/booking_status/views/booking_status_view.dart';
import 'package:tut_care/presention/request/request_person/views/request_person_view.dart';
import 'package:tut_care/presention/smart_scan/views/smart_scan_view.dart';

import '../../helpers/pump_app.dart';

/// Title, Request a person, status, booking, details.
const _copy = {
  'en': [
    'Bookings',
    'Request a person',
    'Confirmed',
    'Peter Sherif · Today, 4:00 PM',
    'Visual guidance · Dokki · 80 EGP',
  ],
  'ar': [
    'الحجوزات',
    'اطلب شخصًا',
    'مؤكد',
    'بيتر شريف · اليوم، ٤:٠٠ م',
    'إرشاد بصري · الدقي · ٨٠ ج.م',
  ],
};

Future<void> _open(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  ThemeMode themeMode = ThemeMode.light,
  Size size = const Size(390, 844),
  String route = RouteNames.bookings,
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

/// The heading, not the tab with the same word.
Finder _heading(String text) => find.descendant(
      of: find.byType(SingleChildScrollView),
      matching: find.text(text),
    );

Finder _box(String text) =>
    find.ancestor(of: find.text(text), matching: find.byType(Material)).first;

Finder _tab(String label) => find.descendant(
      of: find.byType(TcBottomNav),
      matching: find.text(label),
    );

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await settle(tester);
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await loadAppFonts();
  });

  for (final locale in const [Locale('en'), Locale('ar')]) {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      final arabic = locale.languageCode == 'ar';
      final copy = _copy[locale.languageCode]!;

      group('${locale.languageCode} ${mode.name}', () {
        testWidgets('shows the design copy, Bookings selected', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          expect(_heading(copy[0]), findsOneWidget);
          for (final text in copy.skip(1)) {
            expect(find.text(text), findsOneWidget, reason: text);
          }
          expect(
            tester.widget<TcBottomNav>(find.byType(TcBottomNav)).currentIndex,
            1,
          );
          expect(tester.takeException(), isNull);
        });

        testWidgets('colours and direction', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          final ctx = tester.element(find.byType(TcBottomNav));
          final c = ctx.tcColors;
          expect(
            Directionality.of(ctx),
            arabic ? ui.TextDirection.rtl : ui.TextDirection.ltr,
          );
          expect(tester.widget<Material>(_box(copy[1])).color, c.bgBrand);
          expect(
            tester.widget<Text>(find.text(copy[1])).style!.color,
            c.textOnBrand,
          );
          final chip = tester.widget<TcStatusChip>(find.byType(TcStatusChip));
          expect(chip.background, c.bgSuccessSubtle);
          expect(chip.foreground, c.textSuccess);
          final card = tester.getRect(_box(copy[3]));
          final pill = tester.getRect(find.byType(TcStatusChip));
          // 16 inside the 1px outline, at the start.
          expect(
            arabic ? card.right - pill.right : pill.left - card.left,
            17,
          );
        });
      });
    }
  }

  testWidgets('geometry matches the English frame', (tester) async {
    await _open(tester);
    final title = tester.getRect(_heading('Bookings'));
    expect(title.left, 24);
    expect(title.top, 20);
    final request = tester.getRect(_box('Request a person'));
    expect(request, Rect.fromLTWH(24, title.bottom + 13, 342, 152));
    final booking = tester.getRect(_box('Confirmed'));
    expect(booking.top, request.bottom + 14);
    expect(booking.height, 130);
  });

  group('Behaviour', () {
    testWidgets('the confirmed booking opens C28 and Back returns', (
      tester,
    ) async {
      await _open(tester);
      await _tap(tester, find.text('Peter Sherif · Today, 4:00 PM'));
      expect(find.byType(BookingStatusView), findsOneWidget);
      await _tap(tester, find.bySemanticsLabel('Back').hitTestable().first);
      expect(find.byType(BookingsView), findsOneWidget);
      expect(find.byType(BookingStatusView), findsNothing);
    });

    testWidgets('Request a person opens Request a person', (tester) async {
      await _open(tester);
      await _tap(tester, find.text('Request a person'));
      expect(find.byType(RequestPersonView), findsOneWidget);
    });

    for (final from in [
      RouteNames.home,
      RouteNames.profile,
      RouteNames.smartScan,
    ]) {
      testWidgets('the Bookings tab opens Bookings from $from', (tester) async {
        await _open(tester, route: from);
        await _tap(tester, _tab('Bookings'));
        expect(find.byType(BookingsView), findsOneWidget);
      });
    }

    testWidgets('its tabs open Home, Smart Scan and Profile', (tester) async {
      await _open(tester, route: RouteNames.home);
      await _tap(tester, _tab('Bookings'));
      await _tap(tester, _tab('Smart Scan'));
      expect(find.byType(SmartScanView), findsOneWidget);
      await _tap(tester, _tab('Bookings'));
      await _tap(tester, _tab('Profile'));
      expect(find.byType(ProfileView), findsOneWidget);
      await _tap(tester, _tab('Bookings'));
      await _tap(tester, _tab('Home'));
      expect(find.byType(HomeView), findsOneWidget);
      expect(find.byType(BookingsView), findsNothing);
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
      await _open(tester, size: const Size(834, 1194));
      expect(
        tester.getSize(_box('Request a person')).width,
        lessThanOrEqualTo(TcSizes.contentMaxWidth),
      );
    });

    for (final scale in [1.5, 2.0]) {
      testWidgets('text at $scale× fits', (tester) async {
        await setUpServices(tester);
        setScreenSize(tester, const Size(320, 640));
        for (final locale in const [Locale('en'), Locale('ar')]) {
          await pumpApp(
            tester,
            locale: locale,
            initialRoute: RouteNames.bookings,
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

    testWidgets('the title is a header and the booking one button', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      expect(
        tester.getSemantics(_heading('Bookings')),
        matchesSemantics(isHeader: true, label: 'Bookings'),
      );
      final data = tester
          .getSemantics(find.text('Peter Sherif · Today, 4:00 PM'))
          .getSemanticsData();
      for (final text in _copy['en']!.skip(2)) {
        expect(data.label, contains(text));
      }
      expect(data.flagsCollection.isButton, isTrue);
      handle.dispose();
    });
  });
}
