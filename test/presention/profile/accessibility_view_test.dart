import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/accessibility/app_preferences.dart';
import 'package:tut_care/core/accessibility/app_preferences_cubit.dart';
import 'package:tut_care/core/accessibility/tc_accessibility_scope.dart';
import 'package:tut_care/core/cache/shared_preferences_helper.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/theme/theme.dart';
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/profile/accessibility/views/accessibility_view.dart';
import 'package:tut_care/presention/profile/views/profile_view.dart';

import '../../helpers/pump_app.dart';

const _en = [
  'Accessibility',
  'Text size',
  'Peter accepted your price: 80 EGP',
  'Use phone’s text size',
  'Follows system setting',
  'High contrast',
  'Stronger colours and borders',
  'Bold text',
  'Reduce motion',
  'No animations',
  'Feedback',
  'Read screens aloud',
  'Voice guidance',
  'Processing sound',
  'Plays while AI is working',
  'Vibration feedback',
];

const _ar = [
  'إمكانية الوصول',
  'حجم النص',
  'قبل بيتر سعرك: ٨٠ ج.م',
  'استخدم حجم نص الهاتف',
  'يتبع إعدادات النظام',
  'تباين عالٍ',
  'ألوان وحدود أوضح',
  'نص عريض',
  'تقليل الحركة',
  'بدون رسوم متحركة',
  'التنبيهات',
  'قراءة الشاشات بصوت عالٍ',
  'إرشاد صوتي',
  'صوت المعالجة',
  'يعمل أثناء عمل الذكاء الاصطناعي',
  'الاهتزاز',
];

/// The row titles with a switch, top to bottom.
const _switchTitles = [3, 5, 7, 8, 11, 13, 15];

class _App {
  _App(this.cubit, this.prefs);
  final AppPreferencesCubit cubit;
  final SharedPreferences prefs;
}

Future<_App> _open(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  ThemeMode themeMode = ThemeMode.light,
  Size size = const Size(390, 844),
  Map<String, Object> stored = const {},
  String route = RouteNames.accessibility,
}) async {
  setScreenSize(tester, size);
  SharedPreferences.setMockInitialValues(stored);
  addTearDown(() => SharedPreferences.setMockInitialValues({}));
  final prefs = (await tester.runAsync(SharedPreferences.getInstance))!;
  final cubit = AppPreferencesCubit(SharedPreferencesHelper(prefs));
  addTearDown(cubit.close);
  await pumpApp(
    tester,
    locale: locale,
    themeMode: themeMode,
    initialRoute: route,
    wrap: (child) => BlocProvider<AppPreferencesCubit>.value(
      value: cubit,
      child: BlocBuilder<AppPreferencesCubit, AppPreferences>(
        builder: (context, preferences) =>
            TcAccessibilityScope(preferences: preferences, child: child),
      ),
    ),
  );
  return _App(cubit, prefs);
}

/// The switch in the row titled [title].
Finder _switch(String title) => find.descendant(
      of: find.ancestor(of: find.text(title), matching: find.byType(TcListRow)),
      matching: find.byType(TcSwitch),
    );

bool _on(WidgetTester tester, String title) =>
    tester.widget<TcSwitch>(_switch(title)).value;

Future<void> _tapSwitch(WidgetTester tester, String title) async {
  await tester.ensureVisible(_switch(title));
  await tester.pump();
  await tester.tap(_switch(title));
  await settle(tester);
}

Future<void> _setScale(WidgetTester tester, double value) async {
  tester.widget<Slider>(find.byType(Slider)).onChanged!(value);
  await settle(tester);
}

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
            await tester.ensureVisible(find.text(t));
            expect(find.text(t), findsOneWidget, reason: t);
          }
          expect(find.text(arabic ? 'أ' : 'A'), findsNWidgets(2));
          expect(find.text('100%'), findsOneWidget);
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

        testWidgets('the slider fills from the start side', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          final slider = tester.getRect(find.byType(Slider));
          expect(slider.left, 24);
          expect(slider.right, 366);
          expect(slider.height, 48);
          final theme = SliderTheme.of(tester.element(find.byType(Slider)));
          final ctx = tester.element(find.byType(Slider));
          expect(theme.activeTrackColor, ctx.tcColors.bgBrand);
          expect(theme.inactiveTrackColor, ctx.tcColors.bgSurfaceSunken);
          expect(theme.trackHeight, 6);
        });

        testWidgets('the % sits next to the end A, in brand colour', (
          tester,
        ) async {
          await _open(tester, locale: locale, themeMode: mode);
          final pct = tester.getRect(find.text('100%'));
          final letters = find.text(arabic ? 'أ' : 'A');
          // The second "A" is the large one, at the end side.
          final end = tester.getRect(letters.last);
          if (arabic) {
            expect(pct.left, greaterThan(end.right));
            expect(end.left, closeTo(24, 2));
          } else {
            expect(pct.right, lessThan(end.left));
            expect(end.right, closeTo(366, 2));
          }
          final ctx = tester.element(find.text('100%'));
          expect(
            tester.widget<Text>(find.text('100%')).style!.color,
            ctx.tcColors.textBrand,
          );
        });

        testWidgets('preview card: surface, subtle border, lg radius', (
          tester,
        ) async {
          await _open(tester, locale: locale, themeMode: mode);
          final box = tester.widget<Container>(
            find
                .ancestor(
                  of: find.text(copy[2]),
                  matching: find.byType(Container),
                )
                .first,
          );
          final d = box.decoration! as BoxDecoration;
          final ctx = tester.element(find.text(copy[2]));
          expect(d.color, ctx.tcColors.bgSurface);
          expect(d.borderRadius, TcRadius.lgAll);
          expect((d.border! as Border).top.color, ctx.tcColors.borderSubtle);
          expect(d.boxShadow, isNotEmpty);
        });

        testWidgets('switches start with the saved settings', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          final expected = [true, false, false, false, true, true, true];
          for (var i = 0; i < _switchTitles.length; i++) {
            final title = copy[_switchTitles[i]];
            expect(_on(tester, title), expected[i], reason: title);
          }
        });
      });
    }
  }

  group('Geometry (English, 390 × 844, 100%)', () {
    testWidgets('heading, labels, slider and preview follow the frame', (
      tester,
    ) async {
      await _open(tester);
      final bar = tester.getRect(find.byType(TcAppBar));
      expect(bar.top, 3);
      final heading = tester.getRect(find.text(_en[1]));
      expect(heading.top - bar.bottom, 16);
      final a = tester.getRect(find.text('A').first);
      expect(a.top - heading.bottom, 16);
      final slider = tester.getRect(find.byType(Slider));
      expect(slider.top - a.bottom, 10);
      final preview = tester.getRect(
        find
            .ancestor(of: find.text(_en[2]), matching: find.byType(Container))
            .first,
      );
      expect(preview.top - slider.bottom, 14);
      expect(preview.left, 24);
      expect(preview.width, 342);
    });

    testWidgets('rows are the Profile rows (64 / 74 / 98)', (tester) async {
      await _open(tester);
      Rect row(String t) => tester.getRect(
            find.ancestor(of: find.text(t), matching: find.byType(TcListRow)),
          );
      expect(row(_en[3]).height, 98);
      expect(row(_en[7]).height, 64);
      expect(row(_en[8]).height, 74);
      expect(tester.getSize(_switch(_en[3])), const Size(56, 32));
    });
  });

  group('Behaviour', () {
    testWidgets('the slider sets the app-wide size and saves it', (
      tester,
    ) async {
      final app = await _open(tester);
      await _setScale(tester, 1.3);
      expect(app.cubit.state.uiScale, 1.3);
      expect(app.cubit.state.uiScalePercent, 130);
      expect(find.text('130%'), findsOneWidget);
      expect(app.prefs.getDouble('uiScale'), 1.3);
      // The whole screen follows, as every other screen does.
      final scope = tester.element(find.text(_en[1]));
      expect(MediaQuery.textScalerOf(scope).scale(10), closeTo(13, 0.01));
    });

    testWidgets('the slider moves in 10% steps between 80% and 200%', (
      tester,
    ) async {
      await _open(tester);
      final slider = tester.widget<Slider>(find.byType(Slider));
      expect(slider.min, 0.8);
      expect(slider.max, 2.0);
      expect(slider.divisions, 12);
    });

    testWidgets('a saved size and switches are shown', (tester) async {
      await _open(
        tester,
        stored: {
          'uiScale': 1.5,
          'highContrast': true,
          'vibrationFeedbackOff': true,
        },
      );
      expect(find.text('150%'), findsOneWidget);
      expect(_on(tester, _en[5]), isTrue);
      await tester.ensureVisible(_switch(_en[15]));
      expect(_on(tester, _en[15]), isFalse);
    });

    final settings = <(int, bool Function(AppPreferences), String, bool)>[
      (3, (p) => p.followSystemTextSize, 'ignoreSystemTextSize', true),
      (5, (p) => p.highContrast, 'highContrast', true),
      (7, (p) => p.boldText, 'boldText', true),
      (8, (p) => p.reduceMotion, 'reduceMotion', true),
      (11, (p) => p.readScreensAloud, 'readScreensAloudOff', true),
      (13, (p) => p.processingSound, 'processingSoundOff', true),
      (15, (p) => p.vibrationFeedback, 'vibrationFeedbackOff', true),
    ];
    for (final (index, read, key, storedAfterToggle) in settings) {
      testWidgets('"${_en[index]}" switches and is saved', (tester) async {
        final app = await _open(tester);
        final before = read(app.cubit.state);
        await _tapSwitch(tester, _en[index]);
        expect(read(app.cubit.state), !before);
        expect(_on(tester, _en[index]), !before);
        expect(app.prefs.getBool(key), storedAfterToggle);
      });
    }

    testWidgets('High contrast, Bold text and Reduce motion apply app-wide', (
      tester,
    ) async {
      await _open(tester);
      await _tapSwitch(tester, _en[5]);
      await _tapSwitch(tester, _en[7]);
      await _tapSwitch(tester, _en[8]);
      final mq = MediaQuery.of(tester.element(find.text(_en[1])));
      expect(mq.highContrast, isTrue);
      expect(mq.boldText, isTrue);
      expect(mq.disableAnimations, isTrue);
    });

    testWidgets('switching Vibration feedback on gives a buzz', (tester) async {
      final calls = <MethodCall>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          calls.add(call);
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await _open(tester, stored: {'vibrationFeedbackOff': true});
      await _tapSwitch(tester, _en[15]);
      expect(
        calls.where((c) => c.method == 'HapticFeedback.vibrate'),
        isNotEmpty,
      );
    });

    testWidgets('Profile → Accessibility → Back', (tester) async {
      await _open(tester, route: RouteNames.profile);
      await tester.tap(find.text('Accessibility'));
      await settle(tester);
      expect(find.byType(AccessibilityView), findsOneWidget);
      await tester.tap(find.byType(IconButton).first);
      await settle(tester);
      expect(find.byType(AccessibilityView), findsNothing);
      expect(find.byType(ProfileView), findsOneWidget);
    });
  });

  group('Layout', () {
    for (final w in [320.0, 390.0, 834.0]) {
      testWidgets('no overflow at $w wide', (tester) async {
        await _open(tester, size: Size(w, 844));
        expect(tester.takeException(), isNull);
        await _open(tester, locale: const Locale('ar'), size: Size(w, 844));
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('does not stretch on a tablet', (tester) async {
      await _open(tester, size: const Size(834, 1194));
      expect(
        tester.getSize(find.byType(Slider)).width,
        lessThanOrEqualTo(TcSizes.contentMaxWidth),
      );
    });

    for (final scale in [1.5, 2.0]) {
      testWidgets('at $scale× the page fits and scrolls to the end', (
        tester,
      ) async {
        for (final locale in const [Locale('en'), Locale('ar')]) {
          await _open(tester, locale: locale, stored: {'uiScale': scale});
          expect(tester.takeException(), isNull);
          final last = locale.languageCode == 'ar' ? _ar[15] : _en[15];
          await tester.ensureVisible(_switch(last));
          await tester.pump();
          expect(tester.takeException(), isNull);
          expect(tester.getRect(_switch(last)).bottom, lessThanOrEqualTo(844));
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

    testWidgets('the slider is named and reads its value', (tester) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      final data = tester
          .getSemantics(
            find.descendant(
              of: find.byType(Slider),
              matching: find.byWidgetPredicate(
                (w) => w.runtimeType.toString() == '_SliderRenderObjectWidget',
              ),
            ),
          )
          .getSemanticsData();
      expect(data.label, contains('Text size'));
      expect(data.value, '100%');
      expect(data.increasedValue, '110%');
      expect(data.decreasedValue, '90%');
      handle.dispose();
    });

    testWidgets('title and section names are headers', (tester) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      for (final t in [_en[0], _en[1], _en[10]]) {
        await tester.ensureVisible(find.text(t));
        expect(
          tester.getSemantics(find.text(t)),
          matchesSemantics(isHeader: true, label: t),
          reason: t,
        );
      }
      handle.dispose();
    });

    testWidgets('Arabic switch labels are Arabic', (tester) async {
      final handle = tester.ensureSemantics();
      await _open(tester, locale: const Locale('ar'));
      for (final i in _switchTitles) {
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
