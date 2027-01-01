import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/constans/app_icons.dart';
import 'package:tut_care/core/l10n/app_language.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/theme/theme.dart';
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/auth/services_card/views/services_card_view.dart';
import 'package:tut_care/presention/auth/services_card/views_model/services_card_cubit.dart';

import '../../helpers/pump_app.dart';

/// The design's copy: title, upload, scan, Continue.
const _copy = {
  'en': [
    'Upload your Services Card',
    'Services Card',
    'Or scan services Card',
    'Continue',
  ],
  'ar': [
    'تحميل بطاقة الخدمات الخاصة',
    'بطاقة الخدمات',
    'أو امسح بطاقة الخدمات',
    'استمرار',
  ],
};

Future<TestHarness> _open(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  ThemeMode themeMode = ThemeMode.light,
  Size size = const Size(390, 844),
}) async {
  final services = await setUpServices(tester);
  setScreenSize(tester, size);
  await pumpApp(
    tester,
    locale: locale,
    themeMode: themeMode,
    initialRoute: RouteNames.servicesCard,
  );
  return services;
}

/// The tappable box (the Material) around [label].
Finder _box(String label) =>
    find.ancestor(of: find.text(label), matching: find.byType(Material)).first;

Finder _icon(String asset) =>
    find.byWidgetPredicate((w) => w is TcIcon && w.asset == asset);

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
          expect(tester.takeException(), isNull);
        });

        testWidgets('colours', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          final colors = tester.element(find.byType(ServicesCardView)).tcColors;
          expect(
            tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
            colors.bgCanvas,
          );
          // The card: brand fill, canvas-coloured label and plus.
          expect(tester.widget<Material>(_box(copy[1])).color, colors.bgBrand);
          expect(
            tester.widget<Text>(find.text(copy[1])).style!.color,
            colors.bgCanvas,
          );
          expect(tester.widget<TcIcon>(_icon(AppIcons.plus)).color,
              colors.bgCanvas);
          // Or scan: a 1px brand outline, brand label and camera.
          final shape = tester.widget<Material>(_box(copy[2])).shape!
              as RoundedRectangleBorder;
          expect(shape.side.color, colors.bgBrand);
          expect(shape.side.width, 1);
          expect(
            tester.widget<Text>(find.text(copy[2])).style!.color,
            colors.bgBrand,
          );
          expect(tester.widget<TcIcon>(_icon(AppIcons.camera)).color,
              colors.bgBrand);
        });

        testWidgets('mirrors in Arabic', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          expect(
            Directionality.of(tester.element(find.byType(TcAppBar))),
            arabic ? ui.TextDirection.rtl : ui.TextDirection.ltr,
          );
          final plus = tester.getRect(_icon(AppIcons.plus));
          final label = tester.getRect(find.text(copy[1]));
          expect(arabic ? plus.left > label.right : plus.right < label.left,
              isTrue);
          final scan = tester.getRect(_box(copy[2]));
          final camera = tester.getRect(_icon(AppIcons.camera));
          // 48 from the start edge.
          expect(
            arabic ? scan.right - camera.right : camera.left - scan.left,
            closeTo(48, 1),
          );
        });
      });
    }
  }

  group('Geometry (English, 390 × 844)', () {
    testWidgets('card, Or scan and Continue where the design puts them', (
      tester,
    ) async {
      await _open(tester);
      final bar = tester.getRect(find.byType(TcAppBar));
      expect(bar.top, 3);
      final card = tester.getRect(_box('Services Card'));
      expect(card, Rect.fromLTWH(24, bar.bottom + 16, 342, 150));
      final scan = tester.getRect(_box('Or scan services Card'));
      expect(scan.top - card.bottom, 40);
      expect(scan.left, 24);
      expect(scan.width, 342);
      expect(scan.height, 64);
      final camera = tester.getRect(_icon(AppIcons.camera));
      final text = tester.getRect(find.text('Or scan services Card'));
      expect(text.left - camera.right, 24);
      final radius = ((tester
              .widget<Material>(_box('Services Card'))
              .borderRadius!) as BorderRadius)
          .topLeft
          .x;
      expect(radius, TcRadius.lg);
      final continueButton = tester.getRect(
        find.ancestor(
            of: find.text('Continue'), matching: find.byType(TcButton)),
      );
      expect(continueButton.height, 56);
      expect(continueButton.bottom, 844 - 20);
    });
  });

  group('Behaviour', () {
    testWidgets('+ Services Card opens the gallery', (tester) async {
      final services = await _open(tester);
      services.servicesCards.uploadResult = Uint8List.fromList([1, 2, 3]);
      await tester.tap(find.text('Services Card'));
      await settle(tester);
      expect(services.servicesCards.uploadCalls, 1);
      expect(services.servicesCards.scanCalls, 0);
      final cubit = BlocProviderReader.read(tester);
      expect(cubit.state.card, [1, 2, 3]);
    });

    testWidgets('Or scan opens the camera', (tester) async {
      final services = await _open(tester);
      services.servicesCards.scanResult = Uint8List.fromList([9]);
      await tester.tap(find.text('Or scan services Card'));
      await settle(tester);
      expect(services.servicesCards.scanCalls, 1);
      expect(services.servicesCards.uploadCalls, 0);
      expect(BlocProviderReader.read(tester).state.card, [9]);
    });

    for (final (locale, scan, message, settings) in [
      (
        const Locale('en'),
        'Or scan services Card',
        'Camera access is off. Turn it on in Settings.',
        'Settings',
      ),
      (
        const Locale('ar'),
        'أو امسح بطاقة الخدمات',
        'إذن الكاميرا مقفول. شغّله من الإعدادات.',
        'الإعدادات',
      ),
    ]) {
      testWidgets('refusing the camera says so, with Settings ($locale)', (
        tester,
      ) async {
        final services = await _open(tester, locale: locale);
        services.servicesCards.cameraDenied = true;
        await tester.tap(find.text(scan));
        await settle(tester);
        expect(find.text(message), findsOneWidget);
        await tester.tap(find.text(settings));
        await settle(tester);
        expect(services.permissions.openSettingsCalls, 1);
        // The screen still works.
        services.servicesCards
          ..cameraDenied = false
          ..scanResult = Uint8List.fromList([4]);
        await tester.tap(find.text(scan));
        await settle(tester);
        expect(BlocProviderReader.read(tester).state.card, [4]);
      });
    }

    testWidgets('a picker already open blocks a second one', (tester) async {
      final services = await _open(tester);
      final hold = services.servicesCards.hold = Completer<void>();
      await tester.tap(find.text('Services Card'));
      await tester.pump();
      await tester.tap(find.text('Or scan services Card'));
      await tester.pump();
      expect(services.servicesCards.uploadCalls, 1);
      expect(services.servicesCards.scanCalls, 0);
      hold.complete();
      await settle(tester);
      await tester.tap(find.text('Or scan services Card'));
      await settle(tester);
      expect(services.servicesCards.scanCalls, 1);
    });

    testWidgets('Continue is on and says the next step is not available', (
      tester,
    ) async {
      await _open(tester);
      final button = tester.widget<TcButton>(
        find.ancestor(
            of: find.text('Continue'), matching: find.byType(TcButton)),
      );
      expect(button.onPressed, isNotNull);
      await tester.tap(find.text('Continue'));
      await settle(tester);
      expect(find.byType(ServicesCardView), findsOneWidget);
      expect(find.text('Not available in this app yet'), findsOneWidget);
    });

    testWidgets('Back closes the screen', (tester) async {
      await setUpServices(tester);
      setScreenSize(tester, const Size(390, 844));
      await pumpApp(tester, initialRoute: RouteNames.yourName);
      Navigator.of(tester.element(find.byType(Scaffold).first))
          .pushNamed(RouteNames.servicesCard);
      await settle(tester);
      expect(find.byType(ServicesCardView), findsOneWidget);
      await tester.tap(
        find.descendant(
          of: find.byType(TcAppBar),
          matching: find.byType(IconButton),
        ),
      );
      await settle(tester);
      expect(find.byType(ServicesCardView), findsNothing);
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
        tester.getSize(_box('Services Card')).width,
        lessThanOrEqualTo(TcSizes.contentMaxWidth),
      );
    });

    for (final scale in [1.5, 2.0]) {
      testWidgets('text at $scale× fits', (tester) async {
        await setUpServices(tester);
        setScreenSize(tester, const Size(320, 568));
        for (final language in AppLanguage.values) {
          await pumpApp(
            tester,
            locale: language.locale,
            initialRoute: RouteNames.servicesCard,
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
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('text contrast meets the guideline ($mode)', (tester) async {
        final handle = tester.ensureSemantics();
        await _open(tester, themeMode: mode);
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        handle.dispose();
      });
    }

    testWidgets('the card and Or scan are labelled buttons', (tester) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      for (final label in ['Services Card', 'Or scan services Card']) {
        final node = find.bySemanticsLabel(label);
        expect(node, findsOneWidget, reason: label);
        final data = tester.getSemantics(node).getSemanticsData();
        expect(data.flagsCollection.isButton, isTrue, reason: label);
        expect(data.hasAction(ui.SemanticsAction.tap), isTrue, reason: label);
      }
      handle.dispose();
    });

    testWidgets('the title is a header', (tester) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      expect(
        tester.getSemantics(find.text('Upload your Services Card')),
        matchesSemantics(isHeader: true, label: 'Upload your Services Card'),
      );
      handle.dispose();
    });
  });
}

/// Reads the screen's cubit.
abstract final class BlocProviderReader {
  static ServicesCardCubit read(WidgetTester tester) =>
      tester.element(find.byType(Scaffold)).read<ServicesCardCubit>();
}
