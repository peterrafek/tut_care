import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/constans/app_icons.dart';
import 'package:tut_care/core/permissions/permission_status_service.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/theme/theme.dart';
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/profile/delete_account/views/delete_account_view.dart';
import 'package:tut_care/presention/profile/privacy/views/privacy_view.dart';
import 'package:tut_care/presention/profile/views/profile_section.dart';
import 'package:tut_care/presention/profile/views/profile_view.dart';

import '../../helpers/pump_app.dart';

const _en = [
  'Privacy & permissions',
  'Permissions',
  'Location',
  'While using',
  'Camera',
  'Microphone',
  'Notifications',
  'Delete account',
];

const _ar = [
  'الخصوصية والأذونات',
  'الأذونات',
  'الموقع',
  'أثناء الاستخدام',
  'الكاميرا',
  'الميكروفون',
  'الإشعارات',
  'حذف الحساب',
];

const _allowed = {'en': 'Allowed', 'ar': 'مسموح'};

Future<TestHarness> _open(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  ThemeMode themeMode = ThemeMode.light,
  Size size = const Size(390, 844),
  String route = RouteNames.privacy,
  void Function(TestHarness services)? before,
}) async {
  final services = await setUpServices(tester);
  before?.call(services);
  setScreenSize(tester, size);
  await pumpApp(
    tester,
    locale: locale,
    themeMode: themeMode,
    initialRoute: route,
  );
  return services;
}

Finder _row(String title) =>
    find.ancestor(of: find.text(title), matching: find.byType(TcListRow));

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
      final allowed = _allowed[locale.languageCode]!;
      final variant = '${arabic ? 'AR' : 'EN'} ${dark ? 'dark' : 'light'}';

      group(variant, () {
        testWidgets('shows only the design copy', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          for (final t in copy) {
            expect(find.text(t), findsOneWidget, reason: t);
          }
          expect(find.text(allowed), findsNWidgets(3));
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

        testWidgets('four permission rows; Delete account on its own', (
          tester,
        ) async {
          await _open(tester, locale: locale, themeMode: mode);
          final sections = find.byType(ProfileSection);
          expect(sections, findsNWidgets(2));
          expect(
            find.descendant(
              of: sections.first,
              matching: find.byType(TcListRow),
            ),
            findsNWidgets(4),
          );
          expect(
            find.descendant(of: sections.last, matching: find.text(copy[7])),
            findsOneWidget,
          );
          final icons = [
            for (final i in [2, 4, 5, 6, 7])
              tester.widget<TcListRow>(_row(copy[i])).leadingIcon,
          ];
          expect(icons, [
            AppIcons.mapPin,
            AppIcons.camera,
            AppIcons.mic,
            AppIcons.bell,
            AppIcons.cross,
          ]);
        });

        testWidgets('values are brand-coloured, at the end side', (
          tester,
        ) async {
          await _open(tester, locale: locale, themeMode: mode);
          final value = tester.getRect(find.text(copy[3]));
          final title = tester.getRect(find.text(copy[2]));
          expect(
            arabic ? value.right < title.left : value.left > title.right,
            isTrue,
          );
          final ctx = tester.element(find.text(copy[3]));
          expect(
            tester.widget<Text>(find.text(copy[3])).style!.color,
            ctx.tcColors.textBrand,
          );
        });
      });
    }
  }

  group('Geometry (English, 390 × 844)', () {
    testWidgets('label, card and the pinned Delete account', (tester) async {
      await _open(tester);
      final bar = tester.getRect(find.byType(TcAppBar));
      expect(bar.top, 3);
      final label = tester.getRect(find.text(_en[1]));
      expect(label.top - bar.bottom, 16);
      for (final i in [2, 4, 5, 6]) {
        expect(tester.getRect(_row(_en[i])).height, 64, reason: _en[i]);
      }
      final delete = tester.getRect(_row(_en[7]));
      expect(delete.height, 64);
      // Card outline 1 + 24 to the bottom of the screen.
      expect(844 - delete.bottom, 1 + 24);
      expect(delete.left, 25);
      expect(delete.right, 365);
    });
  });

  group('Behaviour', () {
    testWidgets('values come from the phone', (tester) async {
      await _open(
        tester,
        before: (s) => s.permissions.states
          ..[AppPermission.location] = AppPermissionState.allowed
          ..[AppPermission.camera] = AppPermissionState.notAllowed,
      );
      expect(find.text('While using'), findsNothing);
      expect(find.text('Allowed'), findsNWidgets(3));
      expect(find.text('Not allowed'), findsOneWidget);
      final camera = tester.getRect(_row('Camera'));
      expect(
        tester.getRect(find.text('Not allowed')).center.dy,
        closeTo(camera.center.dy, 1),
      );
    });

    testWidgets('Arabic: not allowed reads «غير مسموح»', (tester) async {
      await _open(
        tester,
        locale: const Locale('ar'),
        before: (s) => s.permissions.states[AppPermission.microphone] =
            AppPermissionState.notAllowed,
      );
      expect(find.text('غير مسموح'), findsOneWidget);
    });

    for (final i in [2, 4, 5, 6]) {
      testWidgets('${_en[i]} opens the phone settings', (tester) async {
        final services = await _open(tester);
        await tester.tap(_row(_en[i]));
        await settle(tester);
        expect(services.permissions.openSettingsCalls, 1);
      });
    }

    testWidgets('returning from Settings shows the change', (tester) async {
      final services = await _open(tester);
      await tester.tap(_row('Camera'));
      await settle(tester);
      services.permissions.states[AppPermission.camera] =
          AppPermissionState.notAllowed;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await settle(tester);
      expect(find.text('Not allowed'), findsOneWidget);
    });

    testWidgets('Delete account opens its screen', (tester) async {
      final services = await _open(tester);
      await tester.tap(_row('Delete account'));
      await settle(tester);
      expect(find.byType(DeleteAccountView), findsOneWidget);
      expect(services.permissions.openSettingsCalls, 0);
    });

    testWidgets('Profile → Privacy & permissions → Back', (tester) async {
      await _open(tester, route: RouteNames.profile);
      await tester.ensureVisible(find.text('Privacy & permissions'));
      await tester.pump();
      await tester.tap(find.text('Privacy & permissions'));
      await settle(tester);
      expect(find.byType(PrivacyView), findsOneWidget);
      await tester.tap(find.byType(IconButton).first);
      await settle(tester);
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
          initialRoute: RouteNames.privacy,
        );
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('small phone (320 × 568): permissions scroll above it', (
      tester,
    ) async {
      await _open(tester, size: const Size(320, 568));
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(_row('Notifications'));
      await tester.pump();
      expect(
        tester.getRect(_row('Notifications')).bottom,
        lessThanOrEqualTo(tester.getRect(_row('Delete account')).top),
      );
    });

    testWidgets('does not stretch on a tablet', (tester) async {
      await _open(tester, size: const Size(834, 1194));
      for (final t in ['Location', 'Delete account']) {
        expect(
          tester.getSize(_row(t)).width,
          lessThanOrEqualTo(TcSizes.contentMaxWidth),
        );
      }
    });

    for (final scale in [1.5, 2.0]) {
      testWidgets('text at $scale× fits', (tester) async {
        await setUpServices(tester);
        setScreenSize(tester, const Size(390, 844));
        for (final locale in const [Locale('en'), Locale('ar')]) {
          await pumpApp(
            tester,
            locale: locale,
            initialRoute: RouteNames.privacy,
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

    testWidgets('each permission row reads its name and status', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      final data = tester.getSemantics(_row('Location'));
      expect(data.label, contains('Location'));
      expect(data.label, contains('While using'));
      handle.dispose();
    });

    testWidgets('title and section name are headers', (tester) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      for (final t in [_en[0], _en[1]]) {
        expect(
          tester.getSemantics(find.text(t)),
          matchesSemantics(isHeader: true, label: t),
          reason: t,
        );
      }
      handle.dispose();
    });
  });
}
