import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/theme/theme.dart';
import 'package:tut_care/presention/request/booking_status/views/booking_status_view.dart';
import 'package:tut_care/presention/request/assistant_profile/views/assistant_profile_view.dart';
import 'package:tut_care/presention/request/counteroffer/views/counteroffer_sheet.dart';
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

/// Opens C25 on its own route.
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
    initialRoute: RouteNames.assistantProfile,
  );
}

/// Opens C23, as the app does before C25.
Future<void> _openRequest(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  Size size = _phone,
}) async {
  setScreenSize(tester, size);
  await pumpApp(tester, locale: locale, initialRoute: RouteNames.yourRequest);
}

/// Scrolls the profile so [finder] is on screen.
Future<void> _reveal(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await settle(tester);
}

/// The rectangle of the text [finder] finds.
Rect _rect(WidgetTester tester, Finder finder) => tester.getRect(finder);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await loadAppFonts();
  });

  group('UI', () {
    testWidgets('shows the profile in English', (tester) async {
      await _open(tester);

      for (final copy in const [
        'Assistant profile',
        'PS',
        'Peter Sherif',
        '4.8 · 126 reviews',
        'ID & documents reviewed by Tut Care',
        'General area',
        'Dokki · about 2 km',
        'Experience',
        '3 years',
        'Languages',
        'Arabic, English',
        'Car',
        'No',
        'Skills (in Peter’s words)',
        'Reading documents aloud',
        'Guiding with a white cane',
        'Shopping assistance',
        'Egyptian Sign Language',
        'About',
        'Recent reviews',
        'Mona A.',
        'Read every label for me and waited patiently.',
        'Youssef K.',
        'On time and very respectful.',
        'Offer',
        '80 EGP · accepts your price',
        'Accept Peter · 80 EGP',
      ]) {
        await _reveal(tester, find.text(copy));
        expect(find.text(copy), findsOneWidget, reason: copy);
      }
      expect(
        find.text(
          'I support blind and low-vision people with shopping, paperwork '
          'and getting around Giza. Patient, clear and on time.',
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('shows the profile in Arabic', (tester) async {
      await _open(tester, locale: const Locale('ar'));

      for (final copy in const [
        'ملف المساعد',
        'ب ش',
        'بيتر شريف',
        '٤٫٨ · ١٢٦ تقييمًا',
        'تمت مراجعة الهوية والمستندات من توت كير',
        'المنطقة',
        'الدقي · حوالي ٢ كم',
        'الخبرة',
        '٣ سنوات',
        'اللغات',
        'العربية، الإنجليزية',
        'سيارة',
        'لا',
        'المهارات (بكلمات بيتر)',
        'لغة الإشارة المصرية',
        'المساعدة في التسوق',
        'الإرشاد مع العصا البيضاء',
        'قراءة المستندات بصوت عال',
        'نبذة',
        'أحدث التقييمات',
        'منى أ.',
        'قرأ لي كل العلب وانتظر بصبر.',
        'يوسف ك.',
        'في الموعد ومحترم جدًا.',
        'العرض',
        '٨٠ ج.م · يقبل سعرك',
        'قبول بيتر ٨٠ ج.م',
      ]) {
        await _reveal(tester, find.text(copy));
        expect(find.text(copy), findsOneWidget, reason: copy);
      }
      expect(tester.takeException(), isNull);
    });

    final skillOrders = {
      const Locale('en'): const [
        'Reading documents aloud',
        'Guiding with a white cane',
        'Shopping assistance',
        'Egyptian Sign Language',
      ],
      const Locale('ar'): const [
        'لغة الإشارة المصرية',
        'المساعدة في التسوق',
        'الإرشاد مع العصا البيضاء',
        'قراءة المستندات بصوت عال',
      ],
    };
    for (final entry in skillOrders.entries) {
      testWidgets(
        'puts the skills in the order of the design (${entry.key.languageCode})',
        (tester) async {
          await _open(tester, locale: entry.key);
          final tops = [
            for (final skill in entry.value)
              tester.getTopLeft(find.text(skill)).dy,
          ];
          expect(tops, orderedEquals([...tops]..sort()));
          expect(tops.toSet(), hasLength(4));
        },
      );
    }

    testWidgets('lays the sections out as in Figma (English, 390 wide)', (
      tester,
    ) async {
      await _open(tester);

      // The sections are 24 from each side and 16 apart.
      final avatar = _rect(tester, find.text('PS'));
      expect(avatar.center.dx, closeTo(195, 1));

      final details = tester.getRect(
        find
            .ancestor(
              of: find.text('General area'),
              matching: find.byType(Container),
            )
            .last,
      );
      expect(details.left, closeTo(24, 0.5));
      expect(details.right, closeTo(366, 0.5));
      expect(details.height, closeTo(197, 1));

      // Each skill is a 44-tall pill, 8 apart.
      Rect pill(String skill) => tester.getRect(
            find
                .ancestor(
                    of: find.text(skill), matching: find.byType(Container))
                .first,
          );
      final first = pill('Reading documents aloud');
      final second = pill('Guiding with a white cane');
      expect(first.height, closeTo(44, 0.5));
      expect(first.left, closeTo(24, 0.5));
      expect(second.top - first.bottom, closeTo(8, 0.5));

      // The offer and the Accept button are pinned below the profile.
      final button = _rect(tester, find.text('Accept Peter · 80 EGP'));
      expect(button.bottom, lessThan(844));
      expect(tester.takeException(), isNull);
    });

    for (final theme in const [ThemeMode.light, ThemeMode.dark]) {
      for (final locale in const [Locale('en'), Locale('ar')]) {
        testWidgets('${locale.languageCode} / ${theme.name} uses its colours', (
          tester,
        ) async {
          await _open(tester, locale: locale, themeMode: theme);

          final colors =
              theme == ThemeMode.dark ? TcColors.dark : TcColors.light;
          final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
          expect(scaffold.backgroundColor, colors.bgCanvas);

          // The name is `text/primary`, the rating line `text/secondary`.
          final name =
              locale.languageCode == 'ar' ? 'بيتر شريف' : 'Peter Sherif';
          expect(
            tester.widget<Text>(find.text(name)).style!.color,
            colors.textPrimary,
          );
          final rating = locale.languageCode == 'ar'
              ? '٤٫٨ · ١٢٦ تقييمًا'
              : '4.8 · 126 reviews';
          expect(
            tester.widget<Text>(find.text(rating)).style!.color,
            colors.textSecondary,
          );

          // The details are a raised card with a subtle outline.
          final card = tester.widget<Container>(
            find
                .ancestor(
                  of: find.text(
                    locale.languageCode == 'ar' ? 'المنطقة' : 'General area',
                  ),
                  matching: find.byType(Container),
                )
                .last,
          );
          final decoration = card.decoration! as BoxDecoration;
          expect(decoration.color, colors.bgSurfaceRaised);
          expect((decoration.border! as Border).top.color, colors.borderSubtle);
          expect(decoration.boxShadow, isNotEmpty);

          // The offer is green, the Accept button the brand colour.
          final offer = locale.languageCode == 'ar'
              ? '٨٠ ج.م · يقبل سعرك'
              : '80 EGP · accepts your price';
          expect(
            tester.widget<Text>(find.text(offer)).style!.color,
            colors.textSuccess,
          );
          final accept = tester.widget<TextButton>(
            find.ancestor(
              of: find.text(
                locale.languageCode == 'ar'
                    ? 'قبول بيتر ٨٠ ج.م'
                    : 'Accept Peter · 80 EGP',
              ),
              matching: find.byType(TextButton),
            ),
          );
          expect(accept.style!.backgroundColor!.resolve({}), colors.bgBrand);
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
      expect(tester.takeException(), isNull);
    });
  });

  group('Arabic is right to left', () {
    testWidgets(
      'the text runs right to left and the back button is at the end',
      (tester) async {
        await _open(tester, locale: const Locale('ar'));

        expect(
          Directionality.of(tester.element(find.byType(AssistantProfileView))),
          ui.TextDirection.rtl,
        );
        // Back is on the right, the way the design shows it.
        final back = tester.getCenter(find.bySemanticsLabel('رجوع'));
        expect(back.dx, greaterThan(300));
      },
    );

    testWidgets('puts the label before the value in English', (tester) async {
      await _open(tester);
      final label = tester.getCenter(find.text('Experience')).dx;
      final value = tester.getCenter(find.text('3 years')).dx;
      expect(label, lessThan(value));
    });

    testWidgets('puts the label on the right in Arabic', (tester) async {
      await _open(tester, locale: const Locale('ar'));
      final label = tester.getCenter(find.text('الخبرة')).dx;
      final value = tester.getCenter(find.text('٣ سنوات')).dx;
      expect(label, greaterThan(value));
    });

    testWidgets('the offer and its price swap sides', (tester) async {
      await _open(tester, locale: const Locale('ar'));
      final label = tester.getCenter(find.text('العرض')).dx;
      final price = tester.getCenter(find.text('٨٠ ج.م · يقبل سعرك')).dx;
      expect(label, greaterThan(price));
    });

    testWidgets('the skill pills start at the right edge', (tester) async {
      await _open(tester, locale: const Locale('ar'));
      final right = tester
          .getRect(
            find
                .ancestor(
                  of: find.text('لغة الإشارة المصرية'),
                  matching: find.byType(Container),
                )
                .first,
          )
          .right;
      expect(right, closeTo(366, 0.5));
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

      final card = tester.getRect(
        find
            .ancestor(
              of: find.text('General area'),
              matching: find.byType(Container),
            )
            .last,
      );
      expect(card.width, lessThanOrEqualTo(TcSizes.contentMaxWidth));
      expect(card.center.dx, closeTo(417, 1));

      final button = tester.getSize(find.byType(TextButton));
      expect(button.width, lessThanOrEqualTo(TcSizes.contentMaxWidth));
    });

    testWidgets('scrolls to the reviews while the offer stays pinned', (
      tester,
    ) async {
      await _open(tester, size: const Size(390, 640));

      final reviewsBefore = tester.getTopLeft(find.text('Recent reviews')).dy;
      expect(reviewsBefore, greaterThan(640));

      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -2000),
      );
      await settle(tester);

      final reviewsAfter = tester.getTopLeft(find.text('Recent reviews')).dy;
      expect(reviewsAfter, lessThan(640));
      expect(
        tester.getBottomLeft(find.text('On time and very respectful.')).dy,
        lessThan(tester.getTopLeft(find.text('Offer')).dy),
      );
      // The offer and the button did not move.
      expect(find.text('Accept Peter · 80 EGP'), findsOneWidget);
      expect(
        tester.getBottomLeft(find.text('Accept Peter · 80 EGP')).dy,
        lessThanOrEqualTo(640),
      );
      expect(tester.takeException(), isNull);
    });

    for (final locale in const [Locale('en'), Locale('ar')]) {
      testWidgets(
        'large text scrolls instead of overflowing (${locale.languageCode})',
        (tester) async {
          tester.platformDispatcher.textScaleFactorTestValue = 2.0;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          await _open(tester, locale: locale, size: const Size(390, 844));

          expect(tester.takeException(), isNull);
          expect(find.byType(SingleChildScrollView), findsWidgets);
        },
      );
    }
  });

  group('Opening and closing', () {
    testWidgets('View profile & reviews on the first offer opens C25', (
      tester,
    ) async {
      await _openRequest(tester);
      expect(find.byType(YourRequestView), findsOneWidget);
      expect(find.byType(AssistantProfileView), findsNothing);

      await tester.tap(find.text('View profile & reviews').first);
      await settle(tester);

      expect(find.byType(AssistantProfileView), findsOneWidget);
      expect(find.text('Assistant profile'), findsOneWidget);
      expect(find.text('Peter Sherif'), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the Arabic link opens the Arabic profile', (tester) async {
      await _openRequest(tester, locale: const Locale('ar'));

      await tester.tap(find.text('عرض الملف والتقييمات').first);
      await settle(tester);

      expect(find.byType(AssistantProfileView), findsOneWidget);
      expect(find.text('ملف المساعد'), findsOneWidget);
    });

    testWidgets('Back returns to C23 · Your request & offers', (tester) async {
      await _openRequest(tester);
      await tester.tap(find.text('View profile & reviews').first);
      await settle(tester);
      expect(find.byType(AssistantProfileView), findsOneWidget);

      await tester.tap(
        find.bySemanticsLabel('Back').hitTestable().first,
        warnIfMissed: false,
      );
      await settle(tester);

      expect(find.byType(AssistantProfileView), findsNothing);
      expect(find.byType(YourRequestView), findsOneWidget);
      expect(find.text('Your request'), findsOneWidget);
      expect(find.text('2 offers so far'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Back in Arabic also returns to C23', (tester) async {
      await _openRequest(tester, locale: const Locale('ar'));
      await tester.tap(find.text('عرض الملف والتقييمات').first);
      await settle(tester);

      await tester.tap(
        find.bySemanticsLabel('رجوع').hitTestable().first,
        warnIfMissed: false,
      );
      await settle(tester);

      expect(find.byType(AssistantProfileView), findsNothing);
      expect(find.byType(YourRequestView), findsOneWidget);
    });

    testWidgets('the C23 scroll position is kept after coming back', (
      tester,
    ) async {
      await _openRequest(tester, size: const Size(390, 640));
      final scroll = find.byType(SingleChildScrollView).first;
      await tester.drag(scroll, const Offset(0, -300));
      await settle(tester);
      final before = tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position
          .pixels;
      expect(before, greaterThan(0));

      await tester.tap(find.text('View profile & reviews').first);
      await settle(tester);
      await tester.tap(
        find.bySemanticsLabel('Back').hitTestable().first,
        warnIfMissed: false,
      );
      await settle(tester);

      final after = tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position
          .pixels;
      expect(after, before);
    });

    testWidgets('C25 can be opened and closed again', (tester) async {
      await _openRequest(tester);
      for (var i = 0; i < 2; i++) {
        await tester.tap(find.text('View profile & reviews').first);
        await settle(tester);
        expect(find.byType(AssistantProfileView), findsOneWidget);
        await tester.tap(
          find.bySemanticsLabel('Back').hitTestable().first,
          warnIfMissed: false,
        );
        await settle(tester);
        expect(find.byType(AssistantProfileView), findsNothing);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('Accept Peter · 80 EGP opens the booking', (
      tester,
    ) async {
      await _open(tester);
      await tester.tap(find.text('Accept Peter · 80 EGP'));
      await settle(tester);

      expect(find.byType(BookingStatusView), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Accept calls onAccept when one is given', (tester) async {
      await _openRequest(tester);
      var accepted = 0;
      tester.state<NavigatorState>(find.byType(Navigator).first).push(
            MaterialPageRoute<void>(
              builder: (_) => AssistantProfileView(onAccept: () => accepted++),
            ),
          );
      await settle(tester);

      await tester.tap(find.text('Accept Peter · 80 EGP'));
      await settle(tester);

      expect(accepted, 1);
    });

    testWidgets('the second offer\'s link is not wired to a profile', (
      tester,
    ) async {
      await _openRequest(tester);
      final links = find.text('View profile & reviews');
      expect(links, findsNWidgets(2));

      await tester.ensureVisible(links.last);
      await settle(tester);
      await tester.tap(links.last);
      await settle(tester);

      // There is no design for Kareem's profile, so nothing opens.
      expect(find.byType(AssistantProfileView), findsNothing);
      expect(find.byType(YourRequestView), findsOneWidget);
    });

    testWidgets('Counter on C23 still opens the C26 sheet', (tester) async {
      await _openRequest(tester);
      await tester.ensureVisible(find.text('Counter'));
      await settle(tester);
      await tester.tap(find.text('Counter'));
      await settle(tester);
      expect(find.byType(CounterofferSheet), findsOneWidget);
    });
  });

  group('Accessibility', () {
    semanticsWidgets('the title and the section titles are headers', (
      tester,
    ) async {
      await _open(tester);

      for (final title in const [
        'Assistant profile',
        'Peter Sherif',
        'Skills (in Peter’s words)',
        'About',
        'Recent reviews',
      ]) {
        await _reveal(tester, find.text(title));
        expect(
          tester.getSemantics(find.bySemanticsLabel(title)),
          isSemantics(label: title, isHeader: true),
          reason: title,
        );
      }
    });

    semanticsWidgets('Back and Accept are buttons with labels', (tester) async {
      await _open(tester);

      for (final label in const ['Back', 'Accept Peter · 80 EGP']) {
        expect(
          tester.getSemantics(find.bySemanticsLabel(label)),
          isSemantics(label: label, isButton: true, hasTapAction: true),
          reason: label,
        );
      }
    });

    semanticsWidgets('Arabic labels are Arabic', (tester) async {
      await _open(tester, locale: const Locale('ar'));

      for (final label in const ['رجوع', 'قبول بيتر ٨٠ ج.م']) {
        expect(
          tester.getSemantics(find.bySemanticsLabel(label)),
          isSemantics(label: label, isButton: true, hasTapAction: true),
          reason: label,
        );
      }
    });

    semanticsWidgets('a detail row is read as its label and its value', (
      tester,
    ) async {
      await _open(tester);
      final row = tester.getSemantics(
        find.bySemanticsLabel(RegExp('General area')),
      );
      expect(row.label, contains('General area'));
      expect(row.label, contains('Dokki · about 2 km'));
    });

    semanticsWidgets('each review is one item with its stars read aloud', (
      tester,
    ) async {
      await _open(tester);
      await _reveal(tester, find.text('Mona A.'));

      final review = tester.getSemantics(
        find.bySemanticsLabel(RegExp('Mona A.')),
      );
      expect(review.label, contains('Mona A.'));
      expect(review.label, contains('5 out of 5 stars'));
      expect(review.label, contains('Read every label for me'));
    });

    semanticsWidgets('Arabic stars are read in Arabic digits', (tester) async {
      await _open(tester, locale: const Locale('ar'));
      await _reveal(tester, find.text('منى أ.'));

      final review = tester.getSemantics(find.bySemanticsLabel(RegExp('منى')));
      expect(review.label, contains('٥ من ٥ نجوم'));
    });

    semanticsWidgets('the offer line is read as one item', (tester) async {
      await _open(tester);
      final offer = tester.getSemantics(
        find.bySemanticsLabel(RegExp('^Offer')),
      );
      expect(offer.label, contains('80 EGP · accepts your price'));
    });

    semanticsWidgets('the decorative avatar and stars add no extra labels', (
      tester,
    ) async {
      await _open(tester);
      // The initials repeat the name, so they are not read separately.
      expect(find.bySemanticsLabel('PS'), findsNothing);
    });

    semanticsWidgets('tap targets are at least 48 × 48', (tester) async {
      await _open(tester);

      for (final label in const ['Back', 'Accept Peter · 80 EGP']) {
        final size = tester.getSize(find.bySemanticsLabel(label));
        expect(size.width, greaterThanOrEqualTo(48), reason: label);
        expect(size.height, greaterThanOrEqualTo(48), reason: label);
      }
    });

    testWidgets('text grows with the text size setting', (tester) async {
      await _open(tester);
      final normal = tester.getSize(find.text('Peter Sherif')).height;

      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _open(tester);
      final large = tester.getSize(find.text('Peter Sherif')).height;

      expect(large, greaterThan(normal * 1.3));
    });
  });
}
