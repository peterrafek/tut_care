import 'dart:convert';
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/speech/speech_service.dart';
import 'package:tut_care/core/theme/theme.dart';
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/profile/edit_profile/views/edit_profile_view.dart';
import 'package:tut_care/presention/profile/views/profile_avatar.dart';
import 'package:tut_care/presention/profile/views/profile_view.dart';

import '../../helpers/fake_http.dart';
import '../../helpers/pump_app.dart';

const _en = [
  'Edit profile',
  'Change photo',
  'Name',
  'Ahmed Hassan',
  'Mobile number',
  '+20 10 1234 5678',
  'Home area',
  'Dokki, Giza',
  'Save changes',
];

const _ar = [
  'تعديل الملف',
  'تغيير الصورة',
  'الاسم',
  'أحمد حسن',
  'رقم الموبايل',
  '+20 10 1234 5678',
  'منطقة السكن',
  'الدقي، الجيزة',
  'حفظ التغييرات',
];

/// A 1×1 PNG, so the avatar has a real picture to decode.
final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

Future<TestHarness> _open(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  ThemeMode themeMode = ThemeMode.light,
  Size size = const Size(390, 844),
  String route = RouteNames.editProfile,
}) async {
  final services = await setUpServices(
    tester,
    storedValues: signedInPerson(locale),
  );
  setScreenSize(tester, size);
  await pumpApp(
    tester,
    locale: locale,
    themeMode: themeMode,
    initialRoute: route,
  );
  return services;
}

/// The input box of the field labelled [label].
Finder _field(String label) => find.descendant(
      of: find.ancestor(
          of: find.text(label), matching: find.byType(TcTextField)),
      matching: find.byType(TextField),
    );

TextField _input(WidgetTester tester, String label) =>
    tester.widget<TextField>(_field(label));

/// The mic inside the field labelled [label].
Finder _mic(String label) => find.descendant(
      of: find.ancestor(
          of: find.text(label), matching: find.byType(TcTextField)),
      matching: find.byType(InkResponse),
    );

Finder get _save =>
    find.ancestor(of: find.text(_en[8]), matching: find.byType(TextButton));

/// Lets the request to the fake server and the saving run.
Future<void> _finishSaving(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await settle(tester);
  }
}

bool _saveEnabled(WidgetTester tester, {String label = 'Save changes'}) =>
    tester
        .widget<TextButton>(
          find.ancestor(
            of: find.text(label),
            matching: find.byType(TextButton),
          ),
        )
        .onPressed !=
    null;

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
            tester.widget<Scaffold>(find.byType(Scaffold).last).backgroundColor,
            ctx.tcColors.bgCanvas,
          );
        });

        testWidgets('avatar 88 with initials, centred', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          final avatar = tester.getRect(find.byType(ProfileAvatar));
          expect(avatar.size, const Size(88, 88));
          expect(avatar.center.dx, 195);
          expect(find.text(arabic ? 'أ ح' : 'AH'), findsOneWidget);
        });

        testWidgets('Change photo is brand Label/Large', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          final ctx = tester.element(find.text(copy[1]));
          final style = tester.widget<Text>(find.text(copy[1])).style!;
          expect(style.color, ctx.tcColors.textBrand);
          expect(style.fontSize, 18);
        });

        testWidgets('three 82-high fields; mics on Name and Home area', (
          tester,
        ) async {
          await _open(tester, locale: locale, themeMode: mode);
          for (final label in [copy[2], copy[4], copy[6]]) {
            expect(tester.getSize(_field(label)).height, 82, reason: label);
          }
          expect(_mic(copy[2]), findsOneWidget);
          expect(_mic(copy[4]), findsNothing);
          expect(_mic(copy[6]), findsOneWidget);
          final mic = tester.getCenter(_mic(copy[2]));
          final field = tester.getRect(_field(copy[2]));
          expect(
            arabic ? mic.dx < field.center.dx : mic.dx > field.center.dx,
            isTrue,
          );
        });

        testWidgets('the number reads left to right at the start', (
          tester,
        ) async {
          await _open(tester, locale: locale, themeMode: mode);
          final input = _input(tester, copy[4]);
          expect(input.textDirection, ui.TextDirection.ltr);
          expect(input.textAlign, arabic ? TextAlign.right : TextAlign.left);
        });

        testWidgets('Save changes is a full-width primary button', (
          tester,
        ) async {
          await _open(tester, locale: locale, themeMode: mode);
          final save = tester.getRect(
            find.ancestor(
              of: find.text(copy[8]),
              matching: find.byType(TextButton),
            ),
          );
          expect(save.height, 56);
          expect(save.left, 24);
          expect(save.right, 366);
          expect(_saveEnabled(tester, label: copy[8]), isTrue);
        });
      });
    }
  }

  group('Geometry (English, 390 × 844)', () {
    testWidgets('photo, link and fields follow the frame', (tester) async {
      await _open(tester);
      final bar = tester.getRect(find.byType(TcAppBar));
      final avatar = tester.getRect(find.byType(ProfileAvatar));
      // The app bar is nudged 3 down; the photo stays 19 below its usual
      // bottom.
      expect(bar.top, 3);
      expect(avatar.top - bar.bottom, 16);
      final link = tester.getRect(
        find.ancestor(of: find.text(_en[1]), matching: find.byType(InkWell)),
      );
      expect(link.height, 48);
      expect(link.top - avatar.bottom, 13);
      final label = tester.getRect(find.text(_en[2]));
      expect(label.top - link.bottom, 17);
      final first = tester.getRect(_field(_en[2]));
      final second = tester.getRect(_field(_en[4]));
      final third = tester.getRect(_field(_en[6]));
      expect(first.top - label.bottom, 8);
      expect(second.top - first.top, 126);
      expect(third.top - second.top, 126);
      expect(first.left, 24);
      expect(first.right, 366);
    });

    testWidgets('Save sits 20 above the bottom', (tester) async {
      await _open(tester);
      expect(tester.getRect(_save).bottom, 844 - 20);
    });
  });

  group('Behaviour', () {
    testWidgets('fields start with the saved profile', (tester) async {
      final services = await setUpServices(tester);
      await services.profile.saveAccount(phone: '+20 11 2233 4455');
      await services.profile.save(name: 'Sara Ali', area: 'Maadi');
      setScreenSize(tester, const Size(390, 844));
      await pumpApp(tester, initialRoute: RouteNames.editProfile);
      expect(find.text('Sara Ali'), findsOneWidget);
      expect(find.text('+20 11 2233 4455'), findsOneWidget);
      expect(find.text('Maadi'), findsOneWidget);
      expect(find.text('SA'), findsOneWidget);
    });

    testWidgets('Save is disabled without a name', (tester) async {
      await _open(tester);
      await tester.enterText(_field(_en[2]), '  ');
      await tester.pump();
      expect(_saveEnabled(tester), isFalse);
      await tester.enterText(_field(_en[2]), 'Mona');
      await tester.pump();
      expect(_saveEnabled(tester), isTrue);
    });

    testWidgets('the sign-in number is shown but cannot be changed', (
      tester,
    ) async {
      await _open(tester);
      expect(_input(tester, _en[4]).enabled, isFalse);
      expect(_input(tester, _en[2]).enabled, isTrue);
    });

    testWidgets('without a saved profile the fields are empty', (tester) async {
      await setUpServices(tester);
      await pumpApp(tester, initialRoute: RouteNames.editProfile);
      for (final label in [_en[2], _en[4], _en[6]]) {
        expect(_input(tester, label).controller!.text, isEmpty, reason: label);
      }
      expect(find.text('Enter your full name'), findsOneWidget);
      expect(_saveEnabled(tester), isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a name the server did not save is not kept', (tester) async {
      final services = await _open(tester);
      await tester.enterText(_field(_en[2]), 'Mona Zaki');
      await tester.pump();

      await tester.tap(_save);
      await _finishSaving(tester);
      expect(find.textContaining('No internet connection'), findsOneWidget);
      expect(find.byType(EditProfileView), findsOneWidget);
      expect(services.profile.name, 'Ahmed Hassan');

      testServer = (_) => FakeReply.json(500, const {'success': false});
      await tester.tap(_save);
      await _finishSaving(tester);
      expect(
        find.textContaining('We couldn\u2019t save your name'),
        findsOneWidget,
      );
      expect(services.profile.name, 'Ahmed Hassan');
      // The name is still there to try again.
      expect(find.text('Mona Zaki'), findsOneWidget);
      expect(_saveEnabled(tester), isTrue);
    });

    testWidgets('the initials follow the name', (tester) async {
      await _open(tester);
      await tester.enterText(_field(_en[2]), 'mona zaki');
      await tester.pump();
      expect(find.text('MZ'), findsOneWidget);
    });

    testWidgets('Save keeps the profile and Profile shows it', (tester) async {
      final services = await _open(tester, route: RouteNames.profile);
      final sent = <Object?>[];
      testServer = (request) {
        sent.add((request.method, request.path, request.data));
        return FakeReply.json(200, ok(const <String, Object?>{}));
      };
      await tester.tap(find.text('Edit profile'));
      await settle(tester);
      await tester.enterText(_field(_en[2]), 'Mona Zaki');
      await tester.enterText(_field(_en[6]), 'Zamalek');
      await tester.pump();
      await tester.tap(_save);
      await _finishSaving(tester);
      expect(sent.toString(), "[(PATCH, /users/me, {name: Mona Zaki})]");
      expect(find.byType(EditProfileView), findsNothing);
      expect(find.byType(ProfileView), findsOneWidget);
      expect(services.profile.name, 'Mona Zaki');
      expect(services.profile.phone, '+20 10 1234 5678');
      expect(services.profile.area, 'Zamalek');
      expect(find.text('Mona Zaki'), findsOneWidget);
      expect(find.text('MZ'), findsOneWidget);
      expect(find.textContaining('+20 10•• ••• 678'), findsOneWidget);
    });

    testWidgets('Change photo shows the photo; Save keeps it', (tester) async {
      final services = await _open(tester);
      services.photos.result = _png;
      await tester.tap(find.text(_en[1]));
      await settle(tester);
      expect(services.photos.calls, 1);
      expect(
        find.descendant(
          of: find.byType(ProfileAvatar),
          matching: find.byType(Image),
        ),
        findsOneWidget,
      );
      expect(services.profile.photo, isNull);
      await tester.tap(_save);
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await settle(tester);
      expect(services.profile.photo, _png);
    });

    testWidgets('cancelling the photo picker keeps the initials', (
      tester,
    ) async {
      final services = await _open(tester);
      await tester.tap(find.text(_en[1]));
      await settle(tester);
      expect(services.photos.calls, 1);
      expect(find.text('AH'), findsOneWidget);
    });

    testWidgets('the Name mic dictates into Name', (tester) async {
      final services = await _open(tester);
      await tester.tap(_mic(_en[2]));
      await settle(tester);
      expect(services.speech.startCalls, 1);
      expect(services.speech.lastLanguageCode, 'en');
      services.speech.hear('Ali');
      await settle(tester);
      expect(find.text('Ahmed Hassan Ali'), findsOneWidget);
      // Tapping again stops.
      await tester.tap(_mic(_en[2]));
      await settle(tester);
      expect(services.speech.stopCalls, 1);
    });

    testWidgets('the Home area mic listens in Arabic in Arabic', (
      tester,
    ) async {
      final services = await _open(tester, locale: const Locale('ar'));
      await tester.tap(_mic(_ar[6]));
      await settle(tester);
      expect(services.speech.lastLanguageCode, 'ar');
      services.speech.hear('المهندسين', isFinal: true);
      await settle(tester);
      expect(find.text('الدقي، الجيزة المهندسين'), findsOneWidget);
    });

    testWidgets('mic says "Stop voice input" while listening', (tester) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      await tester.tap(_mic(_en[6]));
      await settle(tester);
      expect(find.bySemanticsLabel('Stop voice input'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('a refused microphone offers Settings', (tester) async {
      final services = await _open(tester);
      services.speech.prepareResult = SpeechFailure.permissionDenied;
      await tester.tap(_mic(_en[2]));
      await settle(tester);
      expect(
        find.text('Allow microphone access to use voice input.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Settings'));
      await settle(tester);
      expect(services.speech.openSettingsCalls, 1);
    });

    testWidgets('Back returns to Profile without saving', (tester) async {
      final services = await _open(tester, route: RouteNames.profile);
      await tester.tap(find.text('Edit profile'));
      await settle(tester);
      await tester.enterText(_field(_en[2]), 'Mona Zaki');
      await tester.tap(find.byType(IconButton).first);
      await settle(tester);
      expect(find.byType(ProfileView), findsOneWidget);
      expect(services.profile.name, 'Ahmed Hassan');
      expect(find.text('Ahmed Hassan'), findsOneWidget);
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
          initialRoute: RouteNames.editProfile,
        );
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('small phone (320 × 568) scrolls to Home area', (tester) async {
      await _open(tester, size: const Size(320, 568));
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(_field(_en[6]));
      await tester.pump();
      expect(
        tester.getRect(_field(_en[6])).bottom,
        lessThanOrEqualTo(tester.getRect(find.byType(TcStickyActions)).top),
      );
    });

    testWidgets('does not stretch on a tablet', (tester) async {
      await _open(tester, size: const Size(834, 1194));
      expect(
        tester.getSize(_field(_en[2])).width,
        lessThanOrEqualTo(TcSizes.contentMaxWidth),
      );
      expect(
        tester.getSize(_save).width,
        lessThanOrEqualTo(TcSizes.contentMaxWidth),
      );
    });

    for (final scale in [1.5, 2.0]) {
      testWidgets('text at $scale× fits', (tester) async {
        await setUpServices(tester);
        setScreenSize(tester, const Size(390, 844));
        for (final locale in const [Locale('en'), Locale('ar')]) {
          await pumpApp(
            tester,
            locale: locale,
            initialRoute: RouteNames.editProfile,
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

    testWidgets('title is a header; fields and buttons are named', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      expect(
        tester.getSemantics(find.text(_en[0])),
        matchesSemantics(isHeader: true, label: _en[0]),
      );
      for (final t in [_en[1], _en[2], _en[4], _en[6], _en[8]]) {
        expect(find.bySemanticsLabel(RegExp(t)), findsWidgets, reason: t);
      }
      expect(find.bySemanticsLabel('Start voice input'), findsNWidgets(2));
      handle.dispose();
    });

    testWidgets('Arabic labels are Arabic', (tester) async {
      final handle = tester.ensureSemantics();
      await _open(tester, locale: const Locale('ar'));
      for (final t in [_ar[1], _ar[2], _ar[4], _ar[6], _ar[8]]) {
        expect(find.bySemanticsLabel(RegExp(t)), findsWidgets, reason: t);
      }
      handle.dispose();
    });
  });
}
