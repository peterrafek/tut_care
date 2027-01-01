import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/live_assist/live_assist_feature.dart';
import 'package:tut_care/core/accessibility/app_preferences.dart';
import 'package:tut_care/core/accessibility/app_preferences_cubit.dart';
import 'package:tut_care/core/accessibility/tc_accessibility_scope.dart';
import 'package:tut_care/core/cache/shared_preferences_helper.dart';
import 'package:tut_care/core/constans/app_images.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/theme/theme.dart';
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/home/views/home_view.dart';
import 'package:tut_care/presention/profile/views/profile_view.dart';
import 'package:tut_care/presention/smart_scan/views/smart_scan_view.dart';
import 'package:tut_care/presention/smart_scan/views_model/smart_scan_picker.dart';

import '../../helpers/pump_app.dart';

const _en = [
  'Smart Scan',
  'Drop file : Doc, image, word,\npowerpoint, Excel.',
  'Add photos',
  'Add files',
  'Add Powerpoint',
  'Add Excel',
  'Add Word',
];

const _ar = [
  'مسح ذكي',
  'اسحب وأسقط الملف: صور، مستندات، ملفات\nوورد، بوربوينت، إكسل',
  'إضافة صور',
  'إضافة ملفات',
  'إضافة بوربوينت',
  'إضافة إكسل',
  'إضافة وورد',
];

const _enNav = ['Live', 'Bookings', 'Home', 'Smart Scan', 'Profile'];
const _arNav = ['مباشر', 'الحجوزات', 'الرئيسية', 'المسح الذكي', 'حسابي'];

const _sources = [
  SmartScanSource.photos,
  SmartScanSource.files,
  SmartScanSource.powerpoint,
  SmartScanSource.excel,
  SmartScanSource.word,
];

const _icons = [
  AppImages.scanPhotos,
  AppImages.scanFolder,
  AppImages.scanPowerpoint,
  AppImages.scanExcel,
  AppImages.scanWord,
];

class _FakePicker implements SmartScanPicker {
  final calls = <SmartScanSource>[];

  @override
  Future<bool> pick(SmartScanSource source) async {
    calls.add(source);
    return chosen;
  }

  /// Whether the person chooses something or cancels.
  bool chosen = false;
}

Future<_FakePicker> _open(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  ThemeMode themeMode = ThemeMode.light,
  Size size = const Size(390, 844),
}) async {
  setScreenSize(tester, size);
  final picker = _FakePicker();
  await pumpApp(
    tester,
    locale: locale,
    themeMode: themeMode,
    home: SmartScanView(picker: picker),
  );
  return picker;
}

/// The real app on [route], with the preferences Home's Size Control needs.
Future<void> _openApp(WidgetTester tester, String route) async {
  setScreenSize(tester, const Size(390, 844));
  final prefs = (await tester.runAsync(SharedPreferences.getInstance))!;
  final cubit = AppPreferencesCubit(SharedPreferencesHelper(prefs));
  addTearDown(cubit.close);
  await pumpApp(
    tester,
    initialRoute: route,
    wrap: (child) => BlocProvider<AppPreferencesCubit>.value(
      value: cubit,
      child: BlocBuilder<AppPreferencesCubit, AppPreferences>(
        builder: (context, preferences) =>
            TcAccessibilityScope(preferences: preferences, child: child),
      ),
    ),
  );
}

/// The drop box (rounded 48, outlined).
Finder get _box => find.byWidgetPredicate(
      (w) =>
          w is DecoratedBox &&
          w.decoration is BoxDecoration &&
          (w.decoration as BoxDecoration).border != null &&
          (w.decoration as BoxDecoration).borderRadius ==
              BorderRadius.circular(48),
    );

/// The panel with the five sources (rounded 16).
Finder get _panel => find.byWidgetPredicate(
      (w) =>
          w is Container &&
          w.decoration is BoxDecoration &&
          (w.decoration! as BoxDecoration).borderRadius ==
              BorderRadius.circular(16),
    );

/// The tappable row holding [label].
Finder _row(String label) =>
    find.ancestor(of: find.text(label), matching: find.byType(InkWell)).first;

Rect _nav(WidgetTester tester) => tester.getRect(
      find
          .descendant(
            of: find.byType(TcBottomNav),
            matching: find.byType(Container),
          )
          .first,
    );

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
      final nav = arabic ? _arNav : _enNav;
      final variant = '${arabic ? 'AR' : 'EN'} ${dark ? 'dark' : 'light'}';

      group(variant, () {
        testWidgets('shows only the design copy', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          for (final t in {...copy, ...nav}) {
            // In English the title and the tab share "Smart Scan".
            final count = t == 'Smart Scan' ? 2 : 1;
            expect(find.text(t), findsNWidgets(count), reason: t);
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
          final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
          expect(scaffold.backgroundColor, ctx.tcColors.bgCanvas);
        });

        testWidgets('the back button sits at the start', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          final back = tester.getCenter(find.byType(IconButton).first);
          expect(back.dx, arabic ? closeTo(358, 1) : closeTo(32, 1));
        });

        testWidgets('drop box is 284 × 220, centred, outlined', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          final r = tester.getRect(_box);
          expect(r.width, 284);
          expect(r.height, 220);
          expect(r.center.dx, 195);
          final d =
              tester.widget<DecoratedBox>(_box).decoration as BoxDecoration;
          final side = (d.border! as Border).top;
          expect(side.width, dark ? 2 : 1);
          expect(side.color, dark ? Colors.white : Colors.black);
          expect(d.boxShadow, isNotEmpty);
        });

        testWidgets('panel and row colours', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          final ctx = tester.element(_panel);
          final panel =
              tester.widget<Container>(_panel).decoration! as BoxDecoration;
          expect(
            panel.color,
            dark ? ctx.tcColors.bgSurfaceRaised : const Color(0xFFDDDDDD),
          );
          for (final t in copy.skip(2)) {
            expect(
              tester.widget<Text>(find.text(t)).style!.color,
              dark ? Colors.white : Colors.black,
            );
          }
          expect(
            tester.widget<Text>(find.text(copy[1])).style!.color,
            dark ? Colors.white : const Color(0xFF777373),
          );
        });

        testWidgets('icons sit at the start of each row', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          for (var i = 0; i < 5; i++) {
            final icon = tester.getRect(
              find.byWidgetPredicate(
                (w) =>
                    w is Image &&
                    w.image is AssetImage &&
                    (w.image as AssetImage).assetName == _icons[i],
              ),
            );
            final text = tester.getRect(find.text(copy[i + 2]));
            if (arabic) {
              expect(icon.left, greaterThan(text.right), reason: copy[i + 2]);
            } else {
              expect(icon.right, lessThan(text.left), reason: copy[i + 2]);
            }
          }
        });

        testWidgets('the bottom bar has Smart Scan selected', (tester) async {
          final handle = tester.ensureSemantics();
          await _open(tester, locale: locale, themeMode: mode);
          final scan =
              tester.getSemantics(find.text(nav[3]).last).getSemanticsData();
          expect(scan.flagsCollection.isSelected, ui.Tristate.isTrue);
          final home =
              tester.getSemantics(find.text(nav[2])).getSemanticsData();
          expect(home.flagsCollection.isSelected, ui.Tristate.isFalse);
          handle.dispose();
        });
      });
    }
  }

  group('Geometry (English, 390 × 844)', () {
    testWidgets('box 25 under the app bar, panel 92 under the box', (
      tester,
    ) async {
      await _open(tester);
      final bar = tester.getRect(find.byType(TcAppBar));
      final box = tester.getRect(_box);
      final panel = tester.getRect(_panel);
      expect(bar.top, 3);
      expect(box.top - bar.bottom, 25);
      expect(panel.top - box.bottom, 92);
      expect(panel.left, 33);
      expect(panel.width, 324);
    });

    testWidgets('rows are 61 high, icon 16 in, label 32 after it', (
      tester,
    ) async {
      await _open(tester);
      final panel = tester.getRect(_panel);
      for (var i = 0; i < 5; i++) {
        final row = tester.getRect(_row(_en[i + 2]));
        expect(row.height, 61, reason: _en[i + 2]);
        expect(row.top, panel.top + 61 * i);
      }
      final photo = tester.getRect(
        find.image(const AssetImage(AppImages.scanPhotos)),
      );
      expect(photo.size, const Size(30, 30));
      expect(photo.left - panel.left, 16);
      final word = tester.getRect(
        find.image(const AssetImage(AppImages.scanWord)),
      );
      expect(word.size, const Size(24, 24));
      expect(tester.getRect(find.text(_en[6])).left - word.right, 32);
    });

    testWidgets('the panel runs on under the bottom bar', (tester) async {
      await _open(tester);
      final panel = tester.getRect(_panel);
      final nav = _nav(tester);
      final lastRow = tester.getRect(_row(_en[6]));
      expect(lastRow.bottom, lessThanOrEqualTo(nav.top));
      expect(panel.bottom, greaterThan(nav.top));
      expect(nav.bottom, 844);
    });

    testWidgets('text sizes follow the frame', (tester) async {
      await _open(tester);
      expect(tester.widget<Text>(find.text(_en[2])).style!.fontSize, 24);
      expect(tester.widget<Text>(find.text(_en[1])).style!.fontSize, 14);
    });
  });

  group('Behaviour', () {
    testWidgets('the drop box opens the picker for any file', (tester) async {
      final picker = await _open(tester);
      await tester.tap(_box);
      await tester.pump();
      expect(picker.calls, [SmartScanSource.any]);
    });

    testWidgets('a chosen file gets an answer, cancelling does not', (
      tester,
    ) async {
      final picker = await _open(tester);
      await tester.tap(_box);
      await settle(tester);
      expect(find.byType(SnackBar), findsNothing);
      picker.chosen = true;
      await tester.tap(_box);
      await settle(tester);
      expect(find.text('Not available in this app yet'), findsOneWidget);
    });

    for (final locale in const [Locale('en'), Locale('ar')]) {
      testWidgets('each row opens its picker (${locale.languageCode})', (
        tester,
      ) async {
        final picker = await _open(tester, locale: locale);
        final copy = locale.languageCode == 'ar' ? _ar : _en;
        for (var i = 0; i < 5; i++) {
          await tester.tap(find.text(copy[i + 2]));
          await tester.pump();
        }
        expect(picker.calls, _sources);
      });
    }

    testWidgets('Live does nothing while it is switched off', (tester) async {
      LiveAssistFeature.simulateRelease = true;
      addTearDown(() => LiveAssistFeature.simulateRelease = false);
      await _open(tester);
      await tester.tap(find.text('Live'));
      await tester.tap(find.text('Smart Scan').last);
      await settle(tester);
      expect(find.byType(SmartScanView), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Home tab opens Smart Scan; Back returns', (tester) async {
      await _openApp(tester, RouteNames.home);
      await tester.tap(find.text('Smart Scan'));
      await settle(tester);
      expect(find.byType(SmartScanView), findsOneWidget);
      await tester.tap(find.byType(IconButton).first);
      await settle(tester);
      expect(find.byType(SmartScanView), findsNothing);
      expect(find.byType(HomeView), findsOneWidget);
    });

    testWidgets('Smart Scan → Profile → Home', (tester) async {
      await _openApp(tester, RouteNames.home);
      await tester.tap(find.text('Smart Scan'));
      await settle(tester);
      await tester.tap(find.text('Profile'));
      await settle(tester);
      expect(find.byType(ProfileView), findsOneWidget);
      expect(find.byType(SmartScanView), findsNothing);
      await tester.tap(find.text('Home'));
      await settle(tester);
      expect(find.byType(HomeView), findsOneWidget);
      expect(find.byType(ProfileView), findsNothing);
    });

    testWidgets('Home works when Smart Scan was opened directly', (
      tester,
    ) async {
      await _openApp(tester, RouteNames.smartScan);
      await tester.tap(find.text('Home'));
      await settle(tester);
      expect(find.byType(HomeView), findsOneWidget);
      expect(find.byType(SmartScanView), findsNothing);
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

    testWidgets('small phone (320 × 568) scrolls to the last row', (
      tester,
    ) async {
      await _open(tester, size: const Size(320, 568));
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.text(_en[6]));
      await tester.pump();
      expect(
        tester.getRect(_row(_en[6])).bottom,
        lessThanOrEqualTo(_nav(tester).top + 0.5),
      );
    });

    testWidgets('does not stretch on a tablet', (tester) async {
      await _open(tester, size: const Size(834, 1194));
      expect(
        tester.getRect(_panel).width,
        lessThanOrEqualTo(TcSizes.contentMaxWidth),
      );
      expect(tester.getRect(_box).width, 284);
    });

    for (final scale in [1.5, 2.0]) {
      testWidgets('text at $scale× fits and scrolls', (tester) async {
        setScreenSize(tester, const Size(390, 844));
        final picker = _FakePicker();
        for (final locale in const [Locale('en'), Locale('ar')]) {
          await pumpApp(
            tester,
            locale: locale,
            home: SmartScanView(picker: picker),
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
          final last = locale.languageCode == 'ar' ? _ar[6] : _en[6];
          await tester.ensureVisible(find.text(last));
          await tester.pump();
          await tester.tap(find.text(last));
          expect(picker.calls.last, SmartScanSource.word);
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

    testWidgets('the title is a header and the box reads its text', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      expect(
        tester.getSemantics(find.text('Smart Scan').first),
        matchesSemantics(isHeader: true, label: 'Smart Scan'),
      );
      expect(
        find.bySemanticsLabel(
          'Drop file : Doc, image, word, powerpoint, Excel.',
        ),
        findsOneWidget,
      );
      for (final t in _en.skip(2)) {
        expect(find.bySemanticsLabel(t), findsOneWidget, reason: t);
      }
      handle.dispose();
    });

    testWidgets('Arabic labels are Arabic', (tester) async {
      final handle = tester.ensureSemantics();
      await _open(tester, locale: const Locale('ar'));
      for (final t in _ar.skip(2)) {
        expect(find.bySemanticsLabel(t), findsOneWidget, reason: t);
      }
      handle.dispose();
    });
  });
}
