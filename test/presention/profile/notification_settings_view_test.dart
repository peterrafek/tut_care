import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/cache/notification_settings_store.dart';
import 'package:tut_care/core/di/di.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/theme/theme.dart';
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/profile/notification_settings/views/notification_settings_view.dart';
import 'package:tut_care/presention/profile/views/profile_section.dart';
import 'package:tut_care/presention/profile/views/profile_view.dart';

import '../../helpers/pump_app.dart';

const _en = [
  'Notifications',
  'Bookings',
  'Offers & counteroffers',
  'Booking updates',
  'Confirmed, on the way, arrived',
  'Reminders',
  '1 hour before scheduled help',
  'Other',
  'News & offers',
  'How',
  'Sound',
  'Vibration',
];

const _ar = [
  'الإشعارات',
  'الحجوزات',
  'العروض والعروض المضادة',
  'تحديثات الحجز',
  'تأكيد، في الطريق، وصل',
  'التذكيرات',
  'قبل الموعد بساعة',
  'أخرى',
  'الأخبار والعروض',
  'الطريقة',
  'الصوت',
  'الاهتزاز',
];

/// Rows with a switch, top to bottom, and how they start.
const _switches = [2, 3, 5, 8, 10, 11];
const _defaults = [true, true, true, false, true, true];

Future<NotificationSettingsStore> _open(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  ThemeMode themeMode = ThemeMode.light,
  Size size = const Size(390, 844),
  Map<String, Object> stored = const {},
  String route = RouteNames.notificationSettings,
}) async {
  await setUpServices(tester, storedValues: stored);
  final store = getIt<NotificationSettingsStore>();
  setScreenSize(tester, size);
  await pumpApp(
    tester,
    locale: locale,
    themeMode: themeMode,
    initialRoute: route,
  );
  return store;
}

Finder _row(String title) =>
    find.ancestor(of: find.text(title), matching: find.byType(TcListRow));

Finder _switch(String title) =>
    find.descendant(of: _row(title), matching: find.byType(TcSwitch));

bool _on(WidgetTester tester, String title) =>
    tester.widget<TcSwitch>(_switch(title)).value;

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
      final dark = mode == ThemeMode.dark;
      final copy = arabic ? _ar : _en;
      final variant = '${arabic ? 'AR' : 'EN'} ${dark ? 'dark' : 'light'}';

      group(variant, () {
        testWidgets('shows only the design copy', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          for (final t in copy) {
            expect(find.text(t), findsOneWidget, reason: t);
          }
          expect(tester.takeException(), isNull);
        });

        testWidgets('direction and canvas', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          final ctx = tester.element(find.byType(TcAppBar));
          expect(
            Directionality.of(ctx),
            arabic ? ui.TextDirection.rtl : ui.TextDirection.ltr,
          );
          expect(
            tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
            ctx.tcColors.bgCanvas,
          );
        });

        testWidgets('three cards of 3, 1 and 2 rows', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          final sections = find.byType(ProfileSection);
          expect(sections, findsNWidgets(3));
          for (final (i, n) in [(0, 3), (1, 1), (2, 2)]) {
            expect(
              find.descendant(
                of: sections.at(i),
                matching: find.byType(TcListRow),
              ),
              findsNWidgets(n),
            );
          }
        });

        testWidgets('switches sit at the end, icons at the start', (
          tester,
        ) async {
          await _open(tester, locale: locale, themeMode: mode);
          for (final i in _switches) {
            final row = tester.getRect(_row(copy[i]));
            final sw = tester.getRect(_switch(copy[i]));
            final title = tester.getRect(find.text(copy[i]));
            if (arabic) {
              expect(sw.right, lessThan(title.left), reason: copy[i]);
              expect(sw.left - row.left, 16, reason: copy[i]);
            } else {
              expect(sw.left, greaterThan(title.right), reason: copy[i]);
              expect(row.right - sw.right, 16, reason: copy[i]);
            }
          }
        });

        testWidgets('all on except News & offers', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          for (var i = 0; i < _switches.length; i++) {
            final title = copy[_switches[i]];
            expect(_on(tester, title), _defaults[i], reason: title);
          }
        });
      });
    }
  }

  group('Geometry (English, 390 × 844)', () {
    testWidgets('labels, cards and rows follow the frame', (tester) async {
      await _open(tester);
      final bar = tester.getRect(find.byType(TcAppBar));
      expect(bar.top, 3);
      final bookings = tester.getRect(find.text(_en[1]));
      expect(bookings.top - bar.bottom, 16);
      Rect row(int i) => tester.getRect(_row(_en[i]));
      expect(row(2).top - bookings.bottom, 14 + 1);
      expect(row(2).left, 25);
      expect(row(2).right, 365);
      expect(row(2).height, 72);
      expect(row(3).height, 98);
      expect(row(5).height, 98);
      expect(row(8).height, 64);
      expect(row(10).height, 64);
      // Row → card edge → heading → card → row: 1 + 15 + 22 + 14 + 1.
      expect(row(8).top - row(5).bottom, 1 + 15 + 22 + 14 + 1);
    });
  });

  group('Behaviour', () {
    for (var n = 0; n < _switches.length; n++) {
      final title = _en[_switches[n]];
      testWidgets('"$title" switches and is remembered', (tester) async {
        final store = await _open(tester);
        await tester.tap(_row(title));
        await settle(tester);
        expect(_on(tester, title), !_defaults[n]);
        // Opening the screen again shows the saved choice.
        await pumpApp(tester, initialRoute: RouteNames.notificationSettings);
        expect(_on(tester, title), !_defaults[n]);
        expect(
          [
            store.offers,
            store.bookingUpdates,
            store.reminders,
            store.news,
            store.sound,
            store.vibration,
          ][n],
          !_defaults[n],
        );
      });
    }

    testWidgets('saved choices are shown', (tester) async {
      await _open(tester, stored: {'notifyNews': true, 'notifySoundOff': true});
      expect(_on(tester, _en[8]), isTrue);
      expect(_on(tester, _en[10]), isFalse);
      expect(_on(tester, _en[11]), isTrue);
    });

    testWidgets('Profile → Notifications → Back', (tester) async {
      await _open(tester, route: RouteNames.profile);
      await tester.tap(find.text('Notifications'));
      await settle(tester);
      expect(find.byType(NotificationSettingsView), findsOneWidget);
      await tester.tap(find.byType(IconButton).first);
      await settle(tester);
      expect(find.byType(NotificationSettingsView), findsNothing);
      expect(find.byType(ProfileView), findsOneWidget);
    });
  });

  group('Layout', () {
    for (final w in [320.0, 390.0, 834.0]) {
      testWidgets('no overflow at $w wide', (tester) async {
        await _open(tester, size: Size(w, 844));
        expect(tester.takeException(), isNull);
        await pumpApp(
          tester,
          locale: const Locale('ar'),
          initialRoute: RouteNames.notificationSettings,
        );
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('does not stretch on a tablet', (tester) async {
      await _open(tester, size: const Size(834, 1194));
      expect(
        tester.getSize(_row(_en[2])).width,
        lessThanOrEqualTo(TcSizes.contentMaxWidth),
      );
    });

    for (final scale in [1.5, 2.0]) {
      testWidgets('text at $scale× fits and scrolls to Vibration', (
        tester,
      ) async {
        await setUpServices(tester);
        setScreenSize(tester, const Size(390, 844));
        for (final locale in const [Locale('en'), Locale('ar')]) {
          await pumpApp(
            tester,
            locale: locale,
            initialRoute: RouteNames.notificationSettings,
            wrap: (child) => Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(scale)),
                child: child,
              ),
            ),
          );
          expect(tester.takeException(), isNull);
          final last = locale.languageCode == 'ar' ? _ar[11] : _en[11];
          await tester.ensureVisible(_row(last));
          await tester.pump();
          expect(tester.getRect(_row(last)).bottom, lessThanOrEqualTo(844));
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

    testWidgets('each row is one switch with its state', (tester) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      for (var i = 0; i < _switches.length; i++) {
        final data = tester.getSemantics(_row(_en[_switches[i]]));
        expect(
          data.getSemanticsData().flagsCollection.isToggled,
          _defaults[i] ? ui.Tristate.isTrue : ui.Tristate.isFalse,
          reason: _en[_switches[i]],
        );
        expect(data.label, contains(_en[_switches[i]]));
      }
      handle.dispose();
    });

    testWidgets('title and section names are headers', (tester) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      for (final t in [_en[0], _en[1], _en[7], _en[9]]) {
        expect(
          tester.getSemantics(find.text(t)),
          matchesSemantics(isHeader: true, label: t),
          reason: t,
        );
      }
      handle.dispose();
    });

    testWidgets('Arabic labels are Arabic', (tester) async {
      final handle = tester.ensureSemantics();
      await _open(tester, locale: const Locale('ar'));
      for (final i in _switches) {
        expect(
          find.bySemanticsLabel(RegExp(_ar[i])),
          findsWidgets,
          reason: _ar[i],
        );
      }
      handle.dispose();
    });
  });
}
