import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/theme/theme.dart';
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/request/no_one_available/views/no_one_available_view.dart';
import 'package:tut_care/presention/request/assistant_profile/views/assistant_profile_view.dart';
import 'package:tut_care/presention/request/booking_status/views/booking_status_view.dart';
import 'package:tut_care/presention/request/counteroffer/views/counteroffer_sheet.dart';
import 'package:tut_care/presention/request/request_person/views/request_person_view.dart';
import 'package:tut_care/presention/request/your_request/views/offer_card.dart';
import 'package:tut_care/presention/request/your_request/views/request_summary_card.dart';
import 'package:tut_care/presention/request/your_request/views/your_request_view.dart';

import '../../../helpers/pump_app.dart';

/// Texts that appear once.
const _en = [
  'Your request',
  '2 offers so far',
  'More may arrive · your offer 80 EGP',
  'Peter Sherif',
  '4.8 · 126 reviews · 2 km',
  'Accepts your price',
  '80 EGP',
  'Kareem Mohamed',
  '4.6 · 58 reviews · 3 km',
  'Counteroffer · not agreed yet',
  '100 EGP (you offered 80)',
  'Counter',
  'Cancel request',
];

const _ar = [
  'طلبك',
  'عرضان حتى الآن',
  'قد تصل عروض أخرى · عرضك ٨٠ ج.م',
  'بيتر شريف',
  '٤٫٨ · ١٢٦ تقييمًا · ٢ كم',
  'يقبل سعرك',
  '٨٠ ج.م',
  'كريم محمد',
  '٤٫٦ · ٥٨ تقييمًا · ٣ كم',
  'عرض مضاد · لم يتم الاتفاق بعد',
  '١٠٠ ج.م (عرضك ٨٠)',
  'عرض مضاد',
  'إلغاء الطلب',
];

Future<void> _open(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  ThemeMode themeMode = ThemeMode.light,
  Size size = const Size(390, 844),
}) async {
  setScreenSize(tester, size);
  await pumpApp(
    tester,
    locale: locale,
    themeMode: themeMode,
    initialRoute: RouteNames.yourRequest,
  );
}

Rect _button(WidgetTester tester, String label, {int index = 0}) =>
    tester.getRect(
      find
          .ancestor(of: find.text(label), matching: find.byType(TcButton))
          .at(index),
    );

Rect _offer(WidgetTester tester, int i) =>
    tester.getRect(find.byType(OfferCard).at(i));

BoxDecoration _decoration(WidgetTester tester, Finder card) => tester
    .widget<Container>(
      find.descendant(of: card, matching: find.byType(Container)).first,
    )
    .decoration! as BoxDecoration;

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
      final copy = arabic ? _ar : _en;
      final colors = mode == ThemeMode.light ? TcColors.light : TcColors.dark;
      final accept1 = arabic ? 'قبول ٨٠ ج.م' : 'Accept';
      final accept2 = arabic ? 'قبول ١٠٠ ج.م' : 'Accept';
      final decline = arabic ? 'رفض' : 'Decline';
      final profile =
          arabic ? 'عرض الملف والتقييمات' : 'View profile & reviews';

      group('Your request (${locale.languageCode} ${mode.name})', () {
        testWidgets('shows the copy and nothing else', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          for (final t in copy) {
            expect(find.text(t), findsOneWidget, reason: t);
          }
          expect(
            find.text(accept1),
            arabic ? findsOneWidget : findsNWidgets(2),
          );
          if (arabic) expect(find.text(accept2), findsOneWidget);
          expect(find.text(decline), findsNWidgets(2));
          expect(find.text(profile), findsNWidgets(2));
          expect(find.text(arabic ? 'ب ش' : 'PS'), findsNWidgets(2));
        });

        testWidgets('has the right direction and canvas colour', (
          tester,
        ) async {
          await _open(tester, locale: locale, themeMode: mode);
          expect(
            Directionality.of(tester.element(find.byType(YourRequestView))),
            arabic ? ui.TextDirection.rtl : ui.TextDirection.ltr,
          );
          expect(
            tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
            colors.bgCanvas,
          );
        });

        testWidgets('summary and offers are edge to edge and 16 apart', (
          tester,
        ) async {
          await _open(tester, locale: locale, themeMode: mode);
          final summary = tester.getRect(find.byType(RequestSummaryCard));
          final a = _offer(tester, 0);
          final b = _offer(tester, 1);
          for (final r in [summary, a, b]) {
            expect(r.left, 24);
            expect(r.right, 366);
          }
          expect(a.top - summary.bottom, 16);
          expect(b.top - a.bottom, 16);
        });

        testWidgets('summary card is brand-subtle with a brand 48 badge', (
          tester,
        ) async {
          await _open(tester, locale: locale, themeMode: mode);
          expect(
            _decoration(tester, find.byType(RequestSummaryCard)).color,
            colors.bgBrandSubtle,
          );
          final badge = tester
              .widgetList<Container>(
                find.descendant(
                  of: find.byType(RequestSummaryCard),
                  matching: find.byType(Container),
                ),
              )
              .firstWhere(
                (c) =>
                    c.decoration is BoxDecoration &&
                    (c.decoration! as BoxDecoration).shape == BoxShape.circle,
              );
          expect((badge.decoration! as BoxDecoration).color, colors.bgBrand);
        });

        testWidgets('the counteroffer has a 2px warning border', (
          tester,
        ) async {
          await _open(tester, locale: locale, themeMode: mode);
          final first = _decoration(tester, find.byType(OfferCard).at(0));
          final second = _decoration(tester, find.byType(OfferCard).at(1));
          expect(first.color, colors.bgSurfaceRaised);
          expect((first.border! as Border).top.width, 1);
          expect((first.border! as Border).top.color, colors.borderSubtle);
          expect((second.border! as Border).top.width, 2);
          expect((second.border! as Border).top.color, colors.textWarning);
        });

        testWidgets(
          'status boxes: success for the price, warning for the counter',
          (tester) async {
            await _open(tester, locale: locale, themeMode: mode);
            Color? boxColor(String label) => (tester
                    .widget<Container>(
                      find
                          .ancestor(
                            of: find.text(label),
                            matching: find.byType(Container),
                          )
                          .first,
                    )
                    .decoration! as BoxDecoration)
                .color;
            expect(boxColor(copy[5]), colors.bgSuccessSubtle);
            expect(boxColor(copy[9]), colors.bgWarningSubtle);
            expect(
              tester.widget<Text>(find.text(copy[5])).style!.color,
              colors.textSuccess,
            );
            expect(
              tester.widget<Text>(find.text(copy[9])).style!.color,
              colors.textWarning,
            );
          },
        );

        testWidgets('names and details use the theme colours', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          expect(
            tester.widget<Text>(find.text(copy[3])).style!.color,
            colors.textPrimary,
          );
          expect(
            tester.widget<Text>(find.text(copy[4])).style!.color,
            colors.textSecondary,
          );
        });

        testWidgets('first offer has Accept and Decline; second has three', (
          tester,
        ) async {
          await _open(tester, locale: locale, themeMode: mode);
          int buttons(int i) => find
              .descendant(
                of: find.byType(OfferCard).at(i),
                matching: find.byType(TcButton),
              )
              .evaluate()
              .length;
          // Actions plus the "View profile" link.
          expect(buttons(0), 3);
          expect(buttons(1), 4);
          TcButtonVariant variant(String l, int i) => tester
              .widget<TcButton>(
                find
                    .ancestor(of: find.text(l), matching: find.byType(TcButton))
                    .at(i),
              )
              .variant;
          expect(variant(accept1, 0), TcButtonVariant.primary);
          expect(variant(decline, 0), TcButtonVariant.secondary);
          expect(variant(profile, 0), TcButtonVariant.tertiary);
        });

        testWidgets('Cancel request is a pinned text button', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          final r = _button(tester, copy[12]);
          expect(r.height, 56);
          expect(r.left, 24);
          expect(r.right, 366);
          expect(r.bottom, 824);
          expect(
            tester
                .widget<TcButton>(
                  find.ancestor(
                    of: find.text(copy[12]),
                    matching: find.byType(TcButton),
                  ),
                )
                .variant,
            TcButtonVariant.tertiary,
          );
        });
      });
    }
  }

  group('Navigation and behaviour', () {
    testWidgets('Accept on the first offer opens the booking status', (
      tester,
    ) async {
      await _open(tester);
      await tester.tap(
        find.ancestor(
          of: find.text('Accept').first,
          matching: find.byType(TcButton),
        ),
      );
      await settle(tester);
      expect(find.byType(BookingStatusView), findsOneWidget);
    });

    testWidgets('"View profile" on the first offer opens the profile', (
      tester,
    ) async {
      await _open(tester);
      await tester.tap(find.text('View profile & reviews').first);
      await settle(tester);
      expect(find.byType(AssistantProfileView), findsOneWidget);
    });

    testWidgets('Counter opens the counteroffer sheet', (tester) async {
      await _open(tester);
      await tester.ensureVisible(find.text(_en[11]));
      await tester.tap(find.text(_en[11]));
      await settle(tester);
      expect(find.byType(CounterofferSheet), findsOneWidget);
    });

    testWidgets('Decline removes the offer; after the last, no one is there', (
      tester,
    ) async {
      await _open(tester);
      await tester.tap(find.text('Decline').first);
      await settle(tester);
      expect(find.byType(OfferCard), findsOneWidget);
      expect(find.text('Peter Sherif'), findsNothing);
      expect(find.text('Kareem Mohamed'), findsOneWidget);
      await tester.ensureVisible(find.text('Decline'));
      await tester.tap(find.text('Decline'));
      await settle(tester);
      expect(find.byType(NoOneAvailableView), findsOneWidget);
      expect(find.byType(YourRequestView), findsNothing);
    });

    testWidgets("Kareem's booking and profile are not available yet", (
      tester,
    ) async {
      await _open(tester);
      for (final label in ['Accept', 'View profile & reviews']) {
        await tester.ensureVisible(find.text(label).last);
        await tester.tap(find.text(label).last);
        await settle(tester);
        expect(find.text('Not available in this app yet'), findsOneWidget);
        expect(find.byType(YourRequestView), findsOneWidget);
        await tester.pump(const Duration(seconds: 5));
        await settle(tester);
      }
    });

    for (final (locale, before, after, send) in [
      (
        const Locale('en'),
        '100 EGP (you offered 80)',
        '100 EGP (you offered 90)',
        'Send 90 EGP counteroffer',
      ),
      (
        const Locale('ar'),
        '١٠٠ ج.م (عرضك ٨٠)',
        '١٠٠ ج.م (عرضك ٩٠)',
        '٩٠',
      ),
    ]) {
      testWidgets('a counteroffer shows the new price ($locale)', (
        tester,
      ) async {
        await _open(tester, locale: locale);
        final copy = locale.languageCode == 'ar' ? _ar : _en;
        expect(find.text(before), findsOneWidget);
        await tester.ensureVisible(find.text(copy[11]));
        await tester.tap(find.text(copy[11]));
        await settle(tester);
        await tester.tap(
          find.descendant(
            of: find.byType(TcButton),
            matching: find.textContaining(send),
          ),
        );
        await settle(tester);
        expect(find.byType(CounterofferSheet), findsNothing);
        expect(find.text(after), findsOneWidget);
      });
    }

    for (final (locale, cancel) in [
      (const Locale('en'), _en[12]),
      (const Locale('ar'), _ar[12]),
    ]) {
      testWidgets('$cancel opens C20 when opened on its own', (tester) async {
        // C20 reads its services from get_it.
        await setUpServices(tester);
        await _open(tester, locale: locale);
        await tester.tap(find.text(cancel));
        await settle(tester);
        expect(find.byType(RequestPersonView), findsOneWidget);
        expect(find.byType(YourRequestView), findsNothing);
      });
    }

    testWidgets('Cancel request returns to the same C20, which sends again', (
      tester,
    ) async {
      // Not the first request, so Send goes straight to C23.
      final harness = await setUpServices(tester);
      await harness.store.markRequestSent();
      setScreenSize(tester, const Size(390, 844));
      await pumpApp(tester, initialRoute: RouteNames.requestPerson);
      await tester.enterText(find.byType(TextField).first, 'Read my mail');
      await tester.pump();
      for (var i = 0; i < 2; i++) {
        await tester.tap(find.textContaining('Send request'));
        await settle(tester);
        expect(find.byType(YourRequestView), findsOneWidget);
        await tester.tap(find.text(_en[12]));
        await settle(tester);
        expect(find.byType(YourRequestView), findsNothing);
        expect(find.byType(RequestPersonView), findsOneWidget);
        expect(find.text('Read my mail'), findsOneWidget);
      }
    });

    testWidgets('Back leaves the screen', (tester) async {
      setScreenSize(tester, const Size(390, 844));
      await pumpApp(tester, initialRoute: RouteNames.notifications);
      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .pushNamed(RouteNames.yourRequest);
      await settle(tester);
      await tester.tap(find.bySemanticsLabel('Back').hitTestable().first);
      await settle(tester);
      expect(find.byType(YourRequestView), findsNothing);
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
      await _open(tester, size: const Size(834, 1112));
      expect(
        _offer(tester, 0).width,
        lessThanOrEqualTo(TcSizes.contentMaxWidth),
      );
      expect(
        _button(tester, _en[12]).width,
        lessThanOrEqualTo(TcSizes.contentMaxWidth),
      );
    });

    testWidgets('the offers scroll while Cancel request stays pinned', (
      tester,
    ) async {
      await _open(tester);
      final before = _button(tester, _en[12]);
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -300),
      );
      await tester.pump();
      expect(_button(tester, _en[12]), before);
      expect(tester.takeException(), isNull);
    });

    testWidgets('large text stacks the actions without overflow', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _open(tester);
      expect(tester.takeException(), isNull);
      await _open(tester, locale: const Locale('ar'));
      expect(tester.takeException(), isNull);
    });
  });

  group('Accessibility', () {
    testWidgets('the app bar title is a header', (tester) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      expect(
        tester.getSemantics(find.text(_en[0])),
        matchesSemantics(
          label: _en[0],
          isHeader: true,
          textDirection: ui.TextDirection.ltr,
        ),
      );
      handle.dispose();
    });

    testWidgets('each offer is read as one description', (tester) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      final first = tester.getSemantics(find.byType(OfferCard).at(0));
      expect(first.label, contains(_en[3]));
      expect(first.label, contains(_en[4]));
      expect(first.label, contains(_en[5]));
      expect(first.label, contains(_en[6]));
      handle.dispose();
    });

    testWidgets('the summary is read as one message', (tester) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      final node = tester.getSemantics(find.text(_en[1]));
      expect(node.label, contains(_en[1]));
      expect(node.label, contains(_en[2]));
      handle.dispose();
    });

    testWidgets('tap targets are 48 or more', (tester) async {
      await _open(tester);
      for (final b in tester.widgetList<TcButton>(find.byType(TcButton))) {
        final r = tester.getRect(find.byWidget(b));
        expect(r.height, greaterThanOrEqualTo(48));
      }
    });
  });
}
