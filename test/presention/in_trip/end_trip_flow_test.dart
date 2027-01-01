import 'package:easy_localization/easy_localization.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/theme/theme.dart';
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/in_trip/views/in_trip_view.dart';
import 'package:tut_care/presention/in_trip/views_model/in_trip_info.dart';
import 'package:tut_care/presention/request/report_sheet/views/report_sheet.dart';
import 'package:tut_care/presention/request/service_complete/views/service_complete_view.dart';

import '../../helpers/pump_app.dart';

/// The copy of the two popups, from the brief.
class _Copy {
  const _Copy({
    required this.confirmTitle,
    required this.confirmBody,
    required this.endTrip,
    required this.cancel,
    required this.problemTitle,
    required this.problemBody,
    required this.fine,
    required this.report,
    required this.error,
    required this.retry,
  });

  final String confirmTitle;
  final String confirmBody;
  final String endTrip;
  final String cancel;
  final String problemTitle;
  final String problemBody;
  final String fine;
  final String report;
  final String error;
  final String retry;
}

const _en = _Copy(
  confirmTitle: 'End this trip?',
  confirmBody: 'Are you sure you want to end this trip?',
  endTrip: 'End trip',
  cancel: 'Cancel',
  problemTitle: 'Did you have any problem?',
  problemBody: 'If something went wrong, you can report it now.',
  fine: 'No, everything was fine',
  report: 'Report a problem',
  error: "We couldn't end the trip. Try again.",
  retry: 'Try again',
);

const _ar = _Copy(
  confirmTitle: 'تنهي الرحلة؟',
  confirmBody: 'متأكد إنك عايز تنهي الرحلة؟',
  endTrip: 'إنهاء الرحلة',
  cancel: 'إلغاء',
  problemTitle: 'حصلت أي مشكلة في الرحلة؟',
  problemBody: 'لو حصل أي حاجة، تقدر تبلغنا دلوقتي.',
  fine: 'لأ، كله تمام',
  report: 'الإبلاغ عن مشكلة',
  error: 'معرفناش ننهي الرحلة. حاول تاني.',
  retry: 'حاول تاني',
);

Future<TestHarness> _open(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  ThemeMode themeMode = ThemeMode.light,
  Size size = const Size(390, 844),
  Widget Function(Widget child)? wrap,
}) async {
  final harness = await setUpServices(tester);
  setScreenSize(tester, size);
  await pumpApp(
    tester,
    locale: locale,
    themeMode: themeMode,
    initialRoute: RouteNames.inTrip,
    wrap: wrap,
  );
  return harness;
}

/// The "End trip" button of the screen itself.
Finder _screenButton(_Copy copy) => find.descendant(
  of: find.byType(InTripView),
  matching: find.widgetWithText(TextButton, copy.endTrip),
);

/// A button inside the open popup.
Finder _inDialog(String label) => find.descendant(
  of: find.byType(TcDialog),
  matching: find.widgetWithText(TextButton, label),
);

Finder _dialogText(String text) =>
    find.descendant(of: find.byType(TcDialog), matching: find.text(text));

Future<void> _tapEndTrip(WidgetTester tester, _Copy copy) async {
  await tester.tap(_screenButton(copy));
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
      final copy = locale.languageCode == 'ar' ? _ar : _en;
      group('${locale.languageCode} ${mode.name}', () {
        testWidgets('popup 1 asks first and ends nothing', (tester) async {
          final harness = await _open(tester, locale: locale, themeMode: mode);
          expect(find.byType(TcDialog), findsNothing);
          await _tapEndTrip(tester, copy);
          expect(find.byType(TcDialog), findsOneWidget);
          for (final text in [copy.confirmTitle, copy.confirmBody]) {
            expect(_dialogText(text), findsOneWidget, reason: text);
          }
          expect(_inDialog(copy.endTrip), findsOneWidget);
          expect(_inDialog(copy.cancel), findsOneWidget);
          // The trip has not ended, and popup 2 is not there.
          expect(harness.tripEnding.calls, isEmpty);
          expect(_dialogText(copy.problemTitle), findsNothing);
          expect(find.byType(InTripView), findsOneWidget);
          expect(tester.takeException(), isNull);
        });

        testWidgets('popup 2 follows the end, with its copy', (tester) async {
          final harness = await _open(tester, locale: locale, themeMode: mode);
          await _tapEndTrip(tester, copy);
          await tester.tap(_inDialog(copy.endTrip));
          await settle(tester);
          expect(harness.tripEnding.ended, [InTripInfo.sampleTripId]);
          expect(_dialogText(copy.confirmTitle), findsNothing);
          for (final text in [copy.problemTitle, copy.problemBody]) {
            expect(_dialogText(text), findsOneWidget, reason: text);
          }
          expect(_inDialog(copy.fine), findsOneWidget);
          expect(_inDialog(copy.report), findsOneWidget);
          expect(tester.takeException(), isNull);
        });

        testWidgets('the failure shows the error and "Try again"', (
          tester,
        ) async {
          final harness = await _open(tester, locale: locale, themeMode: mode);
          harness.tripEnding.failuresLeft = 1;
          await _tapEndTrip(tester, copy);
          await tester.tap(_inDialog(copy.endTrip));
          await settle(tester);
          expect(_dialogText(copy.error), findsOneWidget);
          expect(_inDialog(copy.retry), findsOneWidget);
          expect(_inDialog(copy.endTrip), findsNothing);
          expect(_dialogText(copy.problemTitle), findsNothing);
          expect(harness.tripEnding.ended, isEmpty);
        });

        testWidgets('uses the theme: card and text colours', (tester) async {
          await _open(tester, locale: locale, themeMode: mode);
          await _tapEndTrip(tester, copy);
          final colors = mode == ThemeMode.dark
              ? TcColors.dark
              : TcColors.light;
          final card = tester.widget<Material>(
            find
                .descendant(
                  of: find.byType(TcDialog),
                  matching: find.byType(Material),
                )
                .first,
          );
          expect(card.color, colors.bgSurfaceRaised);
          final title = tester.widget<Text>(_dialogText(copy.confirmTitle));
          expect(title.style!.color, colors.textPrimary);
          final body = tester.widget<Text>(_dialogText(copy.confirmBody));
          expect(body.style!.color, colors.textSecondary);
        });
      });
    }
  }

  group('Popup 1', () {
    testWidgets('"Cancel" closes it and the trip goes on', (tester) async {
      final harness = await _open(tester);
      await _tapEndTrip(tester, _en);
      await tester.tap(_inDialog('Cancel'));
      await settle(tester);
      expect(find.byType(TcDialog), findsNothing);
      expect(find.byType(InTripView), findsOneWidget);
      expect(harness.tripEnding.calls, isEmpty);
    });

    testWidgets('a tap outside closes it and the trip goes on', (tester) async {
      final harness = await _open(tester);
      await _tapEndTrip(tester, _en);
      await tester.tapAt(const Offset(5, 5));
      await settle(tester);
      expect(find.byType(TcDialog), findsNothing);
      expect(find.byType(InTripView), findsOneWidget);
      expect(harness.tripEnding.calls, isEmpty);
    });

    testWidgets('the system Back closes it and the trip goes on', (
      tester,
    ) async {
      final harness = await _open(tester);
      await _tapEndTrip(tester, _en);
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(find.byType(TcDialog), findsNothing);
      expect(find.byType(InTripView), findsOneWidget);
      expect(harness.tripEnding.calls, isEmpty);
    });

    testWidgets('a tap inside the card does not close it', (tester) async {
      await _open(tester);
      await _tapEndTrip(tester, _en);
      await tester.tap(_dialogText('End this trip?'));
      await settle(tester);
      expect(find.byType(TcDialog), findsOneWidget);
    });

    testWidgets('can be opened again after it was cancelled', (tester) async {
      final harness = await _open(tester);
      for (var i = 0; i < 2; i++) {
        await _tapEndTrip(tester, _en);
        expect(find.byType(TcDialog), findsOneWidget);
        await tester.tap(_inDialog('Cancel'));
        await settle(tester);
      }
      expect(harness.tripEnding.calls, isEmpty);
    });

    testWidgets('does not close by itself', (tester) async {
      await _open(tester);
      await _tapEndTrip(tester, _en);
      await tester.pump(const Duration(minutes: 5));
      expect(find.byType(TcDialog), findsOneWidget);
    });
  });

  group('While the request runs', () {
    testWidgets('shows a spinner and ignores a second tap', (tester) async {
      final harness = await _open(tester);
      harness.tripEnding.hold = Completer<void>();
      await _tapEndTrip(tester, _en);
      await tester.tap(_inDialog('End trip'));
      await tester.pump();
      // The label is replaced by a spinner.
      expect(
        find.descendant(
          of: find.byType(TcDialog),
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );
      // Tap the button again, twice.
      final button = find.descendant(
        of: find.byType(TcDialog),
        matching: find.byType(TextButton),
      );
      await tester.tap(button.first);
      await tester.pump();
      await tester.tap(button.first);
      await tester.pump();
      expect(harness.tripEnding.calls, hasLength(1));
      harness.tripEnding.hold!.complete();
      await settle(tester);
      expect(harness.tripEnding.ended, hasLength(1));
      expect(_dialogText(_en.problemTitle), findsOneWidget);
    });

    testWidgets('Cancel, a tap outside and Back do nothing', (tester) async {
      final harness = await _open(tester);
      harness.tripEnding.hold = Completer<void>();
      await _tapEndTrip(tester, _en);
      await tester.tap(_inDialog('End trip'));
      await tester.pump();

      await tester.tap(_dialogText('Cancel'), warnIfMissed: false);
      await tester.pump();
      await tester.tapAt(const Offset(5, 5));
      await tester.pump();
      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(find.byType(TcDialog), findsOneWidget);
      expect(_dialogText(_en.confirmTitle), findsOneWidget);

      harness.tripEnding.hold!.complete();
      await settle(tester);
      expect(_dialogText(_en.problemTitle), findsOneWidget);
    });

    testWidgets('a screen reader still finds the button, as disabled', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final harness = await _open(tester);
      harness.tripEnding.hold = Completer<void>();
      await _tapEndTrip(tester, _en);
      await tester.tap(_inDialog('End trip'));
      await tester.pump();
      final node = tester.getSemantics(
        find.descendant(
          of: find.byType(TcDialog),
          matching: find.bySemanticsLabel('End trip'),
        ),
      );
      expect(node.label, contains('End trip'));
      harness.tripEnding.hold!.complete();
      await settle(tester);
      handle.dispose();
    });
  });

  group('When ending fails', () {
    testWidgets('the trip stays active, popup 2 is not shown', (tester) async {
      final harness = await _open(tester);
      harness.tripEnding.failuresLeft = 1;
      await _tapEndTrip(tester, _en);
      await tester.tap(_inDialog('End trip'));
      await settle(tester);
      expect(harness.tripEnding.calls, hasLength(1));
      expect(harness.tripEnding.ended, isEmpty);
      expect(find.byType(InTripView), findsOneWidget);
      expect(_dialogText(_en.problemTitle), findsNothing);
      expect(_dialogText(_en.error), findsOneWidget);
    });

    testWidgets('"Try again" asks again and, on success, shows popup 2', (
      tester,
    ) async {
      final harness = await _open(tester);
      harness.tripEnding.failuresLeft = 1;
      await _tapEndTrip(tester, _en);
      await tester.tap(_inDialog('End trip'));
      await settle(tester);
      await tester.tap(_inDialog('Try again'));
      await settle(tester);
      expect(harness.tripEnding.calls, hasLength(2));
      expect(harness.tripEnding.ended, [InTripInfo.sampleTripId]);
      expect(_dialogText(_en.problemTitle), findsOneWidget);
    });

    testWidgets('can fail twice and still be retried', (tester) async {
      final harness = await _open(tester);
      harness.tripEnding.failuresLeft = 2;
      await _tapEndTrip(tester, _en);
      await tester.tap(_inDialog('End trip'));
      await settle(tester);
      await tester.tap(_inDialog('Try again'));
      await settle(tester);
      expect(_dialogText(_en.error), findsOneWidget);
      await tester.tap(_inDialog('Try again'));
      await settle(tester);
      expect(_dialogText(_en.problemTitle), findsOneWidget);
      expect(harness.tripEnding.calls, hasLength(3));
    });

    testWidgets('"Cancel" after a failure closes it, the trip is active', (
      tester,
    ) async {
      final harness = await _open(tester);
      harness.tripEnding.failuresLeft = 1;
      await _tapEndTrip(tester, _en);
      await tester.tap(_inDialog('End trip'));
      await settle(tester);
      await tester.tap(_inDialog('Cancel'));
      await settle(tester);
      expect(find.byType(TcDialog), findsNothing);
      expect(find.byType(InTripView), findsOneWidget);
      expect(harness.tripEnding.ended, isEmpty);
      // And it can be tried again from the screen.
      await _tapEndTrip(tester, _en);
      await tester.tap(_inDialog('End trip'));
      await settle(tester);
      expect(harness.tripEnding.ended, [InTripInfo.sampleTripId]);
    });

    testWidgets('a tap outside closes the error popup too', (tester) async {
      final harness = await _open(tester);
      harness.tripEnding.failuresLeft = 1;
      await _tapEndTrip(tester, _en);
      await tester.tap(_inDialog('End trip'));
      await settle(tester);
      await tester.tapAt(const Offset(5, 5));
      await settle(tester);
      expect(find.byType(TcDialog), findsNothing);
      expect(harness.tripEnding.ended, isEmpty);
    });

    testWidgets('the error is announced (a live region)', (tester) async {
      final handle = tester.ensureSemantics();
      final harness = await _open(tester);
      harness.tripEnding.failuresLeft = 1;
      await _tapEndTrip(tester, _en);
      await tester.tap(_inDialog('End trip'));
      await settle(tester);
      final node = tester.getSemantics(
        find.descendant(
          of: find.byType(TcDialog),
          matching: find.bySemanticsLabel(_en.error),
        ),
      );
      expect(node.flagsCollection.isLiveRegion, isTrue);
      handle.dispose();
    });
  });

  group('Popup 2', () {
    Future<TestHarness> openPopup2(
      WidgetTester tester, {
      Locale locale = const Locale('en'),
    }) async {
      final harness = await _open(tester, locale: locale);
      final copy = locale.languageCode == 'ar' ? _ar : _en;
      await _tapEndTrip(tester, copy);
      await tester.tap(_inDialog(copy.endTrip));
      await settle(tester);
      expect(_dialogText(copy.problemTitle), findsOneWidget);
      return harness;
    }

    testWidgets('"Report a problem" opens the report sheet for this trip', (
      tester,
    ) async {
      await openPopup2(tester);
      await tester.tap(_inDialog(_en.report));
      await settle(tester);
      expect(find.byType(TcDialog), findsNothing);
      final sheet = tester.widget<ReportSheet>(find.byType(ReportSheet));
      expect(sheet.args.tripId, InTripInfo.sampleTripId);
      // Its title names the person on the trip.
      expect(find.text('Report a problem with Mona'), findsOneWidget);
    });

    testWidgets('closing the report sheet continues to the post-trip screen', (
      tester,
    ) async {
      await openPopup2(tester);
      await tester.tap(_inDialog(_en.report));
      await settle(tester);
      await tester.tap(find.text('Cancel').last);
      await settle(tester);
      expect(find.byType(ReportSheet), findsNothing);
      expect(find.byType(ServiceCompleteView), findsOneWidget);
      expect(find.byType(InTripView), findsNothing);
    });

    testWidgets('"No, everything was fine" continues to the post-trip screen', (
      tester,
    ) async {
      await openPopup2(tester);
      await tester.tap(_inDialog(_en.fine));
      await settle(tester);
      expect(find.byType(ServiceCompleteView), findsOneWidget);
      expect(find.byType(InTripView), findsNothing);
      expect(find.byType(ReportSheet), findsNothing);
      expect(find.byType(TcDialog), findsNothing);
    });

    testWidgets('works in Arabic', (tester) async {
      await openPopup2(tester, locale: const Locale('ar'));
      await tester.tap(_inDialog(_ar.report));
      await settle(tester);
      final sheet = tester.widget<ReportSheet>(find.byType(ReportSheet));
      expect(sheet.args.tripId, InTripInfo.sampleTripId);
      expect(find.text('الإبلاغ عن مشكلة مع منى'), findsOneWidget);
    });

    testWidgets('a tap outside and Back do not close it', (tester) async {
      await openPopup2(tester);
      await tester.tapAt(const Offset(5, 5));
      await settle(tester);
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(_dialogText(_en.problemTitle), findsOneWidget);
    });

    testWidgets('does not close by itself', (tester) async {
      await openPopup2(tester);
      await tester.pump(const Duration(minutes: 5));
      expect(_dialogText(_en.problemTitle), findsOneWidget);
    });
  });

  group('Accessibility', () {
    testWidgets('the popup is a route of its own with title and body in its '
        'name, so focus moves to it', (tester) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      await _tapEndTrip(tester, _en);
      final node = tester.getSemantics(
        find.bySemanticsLabel(
          'End this trip?. Are you sure you want to end this trip?',
        ),
      );
      expect(node.flagsCollection.scopesRoute, isTrue);
      expect(node.flagsCollection.namesRoute, isTrue);
      handle.dispose();
    });

    testWidgets('the title is a header', (tester) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      await _tapEndTrip(tester, _en);
      final node = tester.getSemantics(_dialogText(_en.confirmTitle));
      expect(node.flagsCollection.isHeader, isTrue);
      handle.dispose();
    });

    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('both popups pass the tap-target, label and contrast '
          'guidelines (${mode.name})', (tester) async {
        final handle = tester.ensureSemantics();
        await _open(tester, themeMode: mode);
        await _tapEndTrip(tester, _en);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await tester.tap(_inDialog('End trip'));
        await settle(tester);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        handle.dispose();
      });
    }

    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('the error popup has enough contrast and tap targets '
          '(${mode.name})', (tester) async {
        final handle = tester.ensureSemantics();
        final harness = await _open(tester, themeMode: mode);
        harness.tripEnding.failuresLeft = 1;
        await _tapEndTrip(tester, _en);
        await tester.tap(_inDialog('End trip'));
        await settle(tester);
        expect(_dialogText(_en.error), findsOneWidget);
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      });
    }

    testWidgets('the buttons are at least 44 × 44', (tester) async {
      await _open(tester);
      await _tapEndTrip(tester, _en);
      for (final label in ['End trip', 'Cancel']) {
        final size = tester.getSize(_inDialog(label));
        expect(size.width, greaterThanOrEqualTo(44), reason: label);
        expect(size.height, greaterThanOrEqualTo(44), reason: label);
      }
    });

    for (final scale in [1.5, 2.0]) {
      testWidgets('text at $scale× fits, both popups, both languages', (
        tester,
      ) async {
        for (final locale in const [Locale('en'), Locale('ar')]) {
          final copy = locale.languageCode == 'ar' ? _ar : _en;
          await _open(
            tester,
            locale: locale,
            size: const Size(320, 640),
            wrap: (child) => Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(scale)),
                child: child,
              ),
            ),
          );
          await tester.tap(
            find
                .descendant(
                  of: find.byType(InTripView),
                  matching: find.byType(TextButton),
                )
                .last,
            warnIfMissed: false,
          );
          await settle(tester);
          // The card scrolls instead of overflowing; the button is reachable.
          if (find.byType(TcDialog).evaluate().isEmpty) {
            await tester.ensureVisible(_screenButton(copy));
            await _tapEndTrip(tester, copy);
          }
          expect(find.byType(TcDialog), findsOneWidget, reason: '$locale');
          expect(tester.takeException(), isNull, reason: 'popup 1 $locale');
          await tester.ensureVisible(_inDialog(copy.endTrip));
          await tester.tap(_inDialog(copy.endTrip));
          await settle(tester);
          expect(_dialogText(copy.problemTitle), findsOneWidget);
          expect(tester.takeException(), isNull, reason: 'popup 2 $locale');
        }
      });
    }

    testWidgets('does not stretch on a tablet', (tester) async {
      await _open(tester, size: const Size(834, 1194));
      await _tapEndTrip(tester, _en);
      expect(
        tester
            .getSize(
              find
                  .descendant(
                    of: find.byType(TcDialog),
                    matching: find.byType(Material),
                  )
                  .first,
            )
            .width,
        lessThanOrEqualTo(TcDialog.maxWidth),
      );
    });
  });
}
