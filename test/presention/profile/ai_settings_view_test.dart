import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/cache/ai_settings_store.dart';
import 'package:tut_care/core/di/di.dart';
import 'package:tut_care/core/l10n/app_language.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/theme/theme.dart';
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/profile/ai_settings/views/ai_settings_view.dart';
import 'package:tut_care/presention/share_screen/views/share_screen_view.dart';
import 'package:tut_care/presention/profile/ai_settings/views/assistant_card.dart';
import 'package:tut_care/presention/profile/views/profile_view.dart';

import '../../helpers/pump_app.dart';

const _copy = {
  'en': [
    'AI Settings',
    'Your assistant',
    'The name you choose is the voice you hear and what the assistant calls '
        'itself.',
    'Adel',
    'Sherif',
    'Hanan',
    'Mona',
    'Warm · male',
    'Calm · male',
    'Clear · female',
    'Bright · female',
    'Speaking speed',
    'Slower',
    'Faster',
    'Answers',
    'Short',
    'Detailed',
    'Read answers aloud',
    'Starts automatically',
    'Share my screen',
    'Let Adel read what’s on your screen',
    'Smart glasses',
    'Only when a supported device is connected',
    'Off',
  ],
  'ar': [
    'إعدادات الذكاء الاصطناعي',
    'مساعدك',
    'الاسم الذي تختاره هو الصوت الذي تسمعه واسم المساعد.',
    'عادل',
    'شريف',
    'حنان',
    'مني',
    'دافئ · ذكر',
    'هادئ · ذكر',
    'واضح · أنثى',
    'مشرق · أنثى',
    'سرعة الكلام',
    'أبطأ',
    'أسرع',
    'الإجابات',
    'قصيرة',
    'مفصلة',
    'قراءة الإجابات بصوت عالٍ',
    'يبدأ تلقائيًا',
    'مشاركة شاشتي',
    'دع عادل يقرأ ما على شاشتك',
    'النظارات الذكية',
    'فقط عند توصيل جهاز مدعوم',
    'متوقف',
  ],
};

Future<void> _open(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  ThemeMode themeMode = ThemeMode.light,
  Size size = const Size(390, 1168),
  String route = RouteNames.aiSettings,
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

Finder _card(String name) => find.ancestor(
      of: find.text(name),
      matching: find.byType(AssistantCard),
    );

bool _selected(WidgetTester tester, String name) =>
    tester.widget<AssistantCard>(_card(name)).selected;

AiSettingsStore get _store => getIt<AiSettingsStore>();

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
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
        testWidgets('shows the design copy', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          for (final text in copy) {
            expect(find.text(text), findsOneWidget, reason: text);
          }
          expect(find.byType(AssistantCard), findsNWidgets(4));
          expect(tester.takeException(), isNull);
        });

        testWidgets('direction, canvas and mirroring', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          final ctx = tester.element(find.byType(AiSettingsView));
          expect(
            Directionality.of(tester.element(find.byType(TcAppBar))),
            arabic ? ui.TextDirection.rtl : ui.TextDirection.ltr,
          );
          expect(
            tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
            ctx.tcColors.bgCanvas,
          );
          final card = tester.getRect(_card(copy[3]));
          final name = tester.getRect(find.text(copy[3]));
          expect(
            arabic ? name.right > card.center.dx : name.left < card.center.dx,
            isTrue,
          );
          final slower = tester.getRect(find.text(copy[12]));
          final faster = tester.getRect(find.text(copy[13]));
          expect(slower.left, arabic ? greaterThan(faster.right) : 24);
          expect(faster.left, arabic ? 24 : greaterThan(slower.right));
        });
      });
    }
  }

  testWidgets('geometry matches the English frame', (tester) async {
    await _open(tester);
    final top = tester.getRect(find.byType(TcAppBar)).bottom;
    // Frame positions minus its 44 status bar.
    expect(tester.getRect(find.text('Your assistant')).top, top + 16);
    final adel = tester.getRect(_card('Adel'));
    expect(adel, const Rect.fromLTWH(24, 183, 342, 86));
    expect(tester.getRect(_card('Sherif')).top, adel.bottom + 12);
    expect(tester.getRect(_card('Sherif')).height, 83);
    final answers = tester.getRect(
      find
          .ancestor(of: find.text('Short'), matching: find.byType(Material))
          .first,
    );
    expect(answers.height, 52);
    expect(answers.left, 24);
  });

  group('Behaviour', () {
    testWidgets(
        'choosing an assistant selects it and renames the screen '
        'sharing line', (tester) async {
      await _open(tester);
      await _tap(tester, find.text('Hanan'));
      expect(_selected(tester, 'Hanan'), isTrue);
      expect(_selected(tester, 'Adel'), isFalse);
      expect(_store.assistant, AiAssistant.hanan);
      expect(find.text('Let Hanan read what’s on your screen'), findsOneWidget);
    });

    testWidgets('Arabic uses the verb that fits the assistant', (tester) async {
      await _open(tester, locale: const Locale('ar'));
      await _tap(tester, find.text('حنان'));
      expect(find.text('دع حنان تقرأ ما على شاشتك'), findsOneWidget);
    });

    testWidgets('play does not change the choice', (tester) async {
      await _open(tester);
      await _tap(tester, find.bySemanticsLabel('Play Mona’s voice'));
      expect(_store.assistant, AiAssistant.adel);
      expect(find.text('Not available in this app yet'), findsOneWidget);
    });

    testWidgets('Share my screen opens Share Screen', (tester) async {
      await _open(tester);
      await _tap(tester, find.text('Share my screen'));
      await settle(tester);
      expect(find.byType(ShareScreenView), findsOneWidget);
    });

    testWidgets('Smart glasses are not available yet', (tester) async {
      await _open(tester);
      await _tap(tester, find.text('Smart glasses'));
      await settle(tester);
      expect(find.text('Not available in this app yet'), findsOneWidget);
    });

    testWidgets('the slider changes the speed', (tester) async {
      await _open(tester);
      await tester.drag(find.byType(Slider), const Offset(400, 0));
      await settle(tester);
      expect(_store.speed, 2);
      expect(find.text('2.0×'), findsOneWidget);
    });

    testWidgets('Short, Detailed and Read answers aloud are saved', (
      tester,
    ) async {
      await _open(tester);
      await _tap(tester, find.text('Short'));
      expect(_store.detailedAnswers, isFalse);
      await _tap(tester, find.text('Detailed'));
      expect(_store.detailedAnswers, isTrue);
      await _tap(tester, find.text('Read answers aloud'));
      expect(_store.readAloud, isFalse);
    });

    for (final row in ['Assistant', 'Speaking speed']) {
      testWidgets('Profile → $row → Back, and Profile shows the choices', (
        tester,
      ) async {
        await _open(tester, route: RouteNames.profile);
        await _tap(tester, find.text(row));
        expect(find.byType(AiSettingsView), findsOneWidget);
        await _tap(tester, find.text('Mona'));
        await tester.drag(find.byType(Slider), const Offset(400, 0));
        await settle(tester);
        await _tap(
          tester,
          find.descendant(
            of: find.byType(TcAppBar),
            matching: find.byType(IconButton),
          ),
        );
        expect(find.byType(ProfileView), findsOneWidget);
        expect(find.text('Mona'), findsOneWidget);
        expect(find.textContaining('2.0×'), findsOneWidget);
      });
    }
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
        tester.getSize(_card('Adel')).width,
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
            initialRoute: RouteNames.aiSettings,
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

    testWidgets('assistants are radio buttons with a position', (tester) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      final data = tester.getSemantics(find.text('Adel')).getSemanticsData();
      expect(data.flagsCollection.isChecked, ui.CheckedState.isTrue);
      expect(data.flagsCollection.isInMutuallyExclusiveGroup, isTrue);
      expect(data.hint, '1 of 4');
      handle.dispose();
    });

    testWidgets('the headings are headers', (tester) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      for (final title in ['Your assistant', 'Speaking speed', 'Answers']) {
        expect(
          tester.getSemantics(find.text(title)),
          matchesSemantics(isHeader: true, label: title),
        );
      }
      handle.dispose();
    });
  });
}
