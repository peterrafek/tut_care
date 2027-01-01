import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/constans/app_icons.dart';
import 'package:tut_care/core/l10n/app_language.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/speech/speech_service.dart';
import 'package:tut_care/core/theme/theme.dart';
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/profile/help_support/views/help_support_view.dart';
import 'package:tut_care/presention/profile/views/profile_section.dart';
import 'package:tut_care/presention/profile/views/profile_view.dart';

import '../../helpers/pump_app.dart';

/// The design's copy: title, rows (title, subtitle), label, hint, Send.
const _copy = {
  'en': [
    'Help & support',
    'Frequently asked questions',
    'Contact support',
    'Chat or call us',
    'Complaints & suggestions',
    'Tell us what to improve',
    'Report a safety concern',
    'About a booking or person',
    'Send a suggestion',
    'Say or type your message',
    'Send',
  ],
  'ar': [
    'المساعدة والدعم',
    'الأسئلة الشائعة',
    'تواصل مع الدعم',
    'راسلنا أو اتصل بنا',
    'الشكاوى والاقتراحات',
    'أخبرنا بما نحسّنه',
    'الإبلاغ عن مشكلة أمان',
    'بخصوص حجز أو شخص',
    'أرسل اقتراحًا',
    'قل أو اكتب رسالتك',
    'إرسال',
  ],
};

Future<TestHarness> _open(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  ThemeMode themeMode = ThemeMode.light,
  Size size = const Size(390, 844),
  String route = RouteNames.helpSupport,
}) async {
  final services = await setUpServices(tester);
  setScreenSize(tester, size);
  await pumpApp(
    tester,
    locale: locale,
    themeMode: themeMode,
    initialRoute: route,
  );
  return services;
}

Finder get _send => find.ancestor(
      of: find.byType(TcButton),
      matching: find.byType(TcStickyActions),
    );

TcButton _sendButton(WidgetTester tester) =>
    tester.widget<TcButton>(find.byType(TcButton));

Finder get _row => find.byType(TcListRow);

/// The mic button in the field.
Finder get _mic => find.byWidgetPredicate(
      (w) => w is TcIcon && w.asset == AppIcons.mic,
    );

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await loadAppFonts();
  });

  // The design's four variants.
  for (final locale in const [Locale('en'), Locale('ar')]) {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      final arabic = locale.languageCode == 'ar';
      final copy = _copy[locale.languageCode]!;
      final variant =
          '${arabic ? 'AR' : 'EN'} ${mode == ThemeMode.dark ? 'dark' : 'light'}';

      group(variant, () {
        testWidgets('shows the design copy', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          for (final text in copy) {
            expect(find.text(text), findsOneWidget, reason: text);
          }
          expect(_row, findsNWidgets(4));
          expect(tester.takeException(), isNull);
        });

        testWidgets('direction, canvas and icons', (tester) async {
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
          expect(
            [
              for (final r in tester.widgetList<TcListRow>(_row)) r.leadingIcon,
            ],
            [
              AppIcons.help,
              AppIcons.message,
              AppIcons.info,
              AppIcons.shieldCheck
            ],
          );
          // Icons at the start, the mic at the end of the field.
          final icon = tester.getRect(find.byType(TcIcon).at(1));
          final card = tester.getRect(find.byType(ProfileSection));
          expect(
            arabic
                ? icon.center.dx > card.center.dx
                : icon.center.dx < card.center.dx,
            isTrue,
          );
          final field = tester.getRect(find.byType(TextField));
          final mic = tester.getRect(
            _mic,
          );
          expect(
            arabic
                ? mic.center.dx < field.center.dx
                : mic.center.dx > field.center.dx,
            isTrue,
          );
        });
      });
    }
  }

  group('Geometry (English, 390 × 844)', () {
    testWidgets('card, field and Send where the design puts them', (
      tester,
    ) async {
      await _open(tester);
      final bar = tester.getRect(find.byType(TcAppBar));
      expect(bar.top, 3);
      final card = tester.getRect(find.byType(ProfileSection));
      expect(card.top - bar.bottom, 16);
      expect(card.left, 24);
      expect(card.right, 390 - 24);
      expect(card.height, 323); // Figma: 127 → 450
      final label = tester.getRect(find.text('Send a suggestion'));
      expect(label.top - card.bottom, 14);
      final field = tester.getRect(find.byType(TextField));
      expect(field.height, 56);
      final send = tester.getRect(_send);
      expect(tester.getRect(find.byType(TcButton)).height, 56);
      expect(tester.getRect(find.byType(TcButton)).bottom, 844 - 20);
      expect(send.bottom, 844);
    });
  });

  group('Behaviour', () {
    testWidgets('Send is disabled until there is text', (tester) async {
      await _open(tester);
      expect(_sendButton(tester).onPressed, isNull);
      await tester.enterText(find.byType(TextField), '   ');
      await tester.pump();
      expect(_sendButton(tester).onPressed, isNull);
      await tester.enterText(find.byType(TextField), 'More drivers at night');
      await tester.pump();
      expect(_sendButton(tester).onPressed, isNotNull);
    });

    testWidgets('Send keeps the suggestion and returns to Profile', (
      tester,
    ) async {
      final services = await _open(tester, route: RouteNames.profile);
      await tester.ensureVisible(find.text('Help & support'));
      await tester.tap(find.text('Help & support'));
      await settle(tester);
      expect(find.byType(HelpSupportView), findsOneWidget);
      await tester.enterText(find.byType(TextField), ' More drivers at night ');
      await tester.pump();
      await tester.tap(find.text('Send'));
      await settle(tester);
      expect(find.byType(HelpSupportView), findsNothing);
      expect(find.byType(ProfileView), findsOneWidget);
      expect(services.suggestions.all, ['More drivers at night']);
    });

    testWidgets('Back returns to Profile without sending', (tester) async {
      final services = await _open(tester, route: RouteNames.profile);
      await tester.ensureVisible(find.text('Help & support'));
      await tester.tap(find.text('Help & support'));
      await settle(tester);
      await tester.enterText(find.byType(TextField), 'Unsent');
      await tester.tap(
        find.descendant(
          of: find.byType(TcAppBar),
          matching: find.byType(IconButton),
        ),
      );
      await settle(tester);
      expect(find.byType(ProfileView), findsOneWidget);
      expect(services.suggestions.all, isEmpty);
    });

    testWidgets('the rows say that they are not available yet', (
      tester,
    ) async {
      await _open(tester);
      for (var i = 0; i < 4; i++) {
        await tester.tap(_row.at(i));
        await settle(tester);
        expect(find.byType(HelpSupportView), findsOneWidget);
        expect(find.text('Not available in this app yet'), findsOneWidget);
        await tester.pump(const Duration(seconds: 5));
        await settle(tester);
      }
    });

    testWidgets('release: Send never pretends that it was sent', (
      tester,
    ) async {
      HelpSupportView.simulateRelease = true;
      addTearDown(() => HelpSupportView.simulateRelease = false);
      final services = await _open(tester);
      await tester.enterText(find.byType(TextField), 'A ramp, please');
      await tester.pump();
      await tester.tap(find.text('Send'));
      await settle(tester);
      expect(find.byType(HelpSupportView), findsOneWidget);
      expect(find.text('Not available in this app yet'), findsOneWidget);
      expect(find.text('A ramp, please'), findsOneWidget);
      expect(services.suggestions.all, isEmpty);
    });

    testWidgets('the mic fills the field in the app language', (tester) async {
      final services = await _open(tester, locale: const Locale('ar'));
      await tester.enterText(find.byType(TextField), 'أريد');
      await tester.tap(_mic);
      await tester.pump();
      expect(services.speech.lastLanguageCode, 'ar');
      services.speech.hear('سائقين أكثر');
      await tester.pump();
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'أريد سائقين أكثر',
      );
      expect(_sendButton(tester).onPressed, isNotNull);
      services.speech.finish();
      await tester.pump();
    });

    testWidgets('a denied microphone offers Settings', (tester) async {
      final services = await _open(tester);
      services.speech.prepareResult = SpeechFailure.permissionDenied;
      await tester.tap(_mic);
      await settle(tester);
      expect(
        find.text('Allow microphone access to use voice input.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Settings'));
      await settle(tester);
      expect(services.speech.openSettingsCalls, 1);
    });
  });

  group('Layout', () {
    for (final w in [320.0, 390.0, 834.0]) {
      testWidgets('no overflow at $w wide in English and Arabic', (
        tester,
      ) async {
        for (final locale in const [Locale('en'), Locale('ar')]) {
          await _open(tester, locale: locale, size: Size(w, 844));
          expect(tester.takeException(), isNull, reason: '$locale');
        }
      });
    }

    testWidgets('does not stretch on a tablet', (tester) async {
      await _open(tester, size: const Size(834, 1194));
      expect(
        tester.getSize(find.byType(ProfileSection)).width,
        lessThanOrEqualTo(TcSizes.contentMaxWidth),
      );
      expect(
        tester.getSize(find.byType(TcButton)).width,
        lessThanOrEqualTo(TcSizes.contentMaxWidth),
      );
    });

    testWidgets('scrolls to the field on a small phone', (tester) async {
      await _open(tester, size: const Size(320, 568));
      await tester.ensureVisible(find.byType(TextField));
      await tester.pump();
      expect(
        tester.getRect(find.byType(TextField)).bottom,
        lessThanOrEqualTo(tester.getRect(_send).top),
      );
    });

    for (final scale in [1.5, 2.0]) {
      testWidgets('text at $scale× fits', (tester) async {
        await setUpServices(tester);
        setScreenSize(tester, const Size(390, 844));
        for (final language in AppLanguage.values) {
          await pumpApp(
            tester,
            locale: language.locale,
            initialRoute: RouteNames.helpSupport,
            wrap: (child) => Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(scale)),
                child: child,
              ),
            ),
          );
          expect(tester.takeException(), isNull, reason: language.code);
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
      await tester.enterText(find.byType(TextField), 'Hi');
      await tester.pump();
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('text contrast meets the guideline', (tester) async {
      final handle = tester.ensureSemantics();
      await _open(tester, themeMode: ThemeMode.dark);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });

    testWidgets('the title is a header and the field is labelled', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      expect(
        tester.getSemantics(find.text('Help & support')),
        matchesSemantics(isHeader: true, label: 'Help & support'),
      );
      expect(
        find.bySemanticsLabel(RegExp('^Send a suggestion')),
        findsWidgets,
      );
      handle.dispose();
    });

    testWidgets('each row reads its title and subtitle as one button', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      final data = tester.getSemantics(_row.at(1)).getSemanticsData();
      expect(data.label, contains('Contact support'));
      expect(data.label, contains('Chat or call us'));
      expect(data.flagsCollection.isButton, isTrue);
      handle.dispose();
    });
  });
}
