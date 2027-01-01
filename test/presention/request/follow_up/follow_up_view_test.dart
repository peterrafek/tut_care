import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/theme/theme.dart';
import 'package:tut_care/presention/request/booking_status/views/booking_status_view.dart';
import 'package:tut_care/presention/request/follow_up/views/follow_up_view.dart';

import '../../../helpers/pump_app.dart';

const Size _phone = Size(390, 844);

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

Future<void> _open(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  ThemeMode themeMode = ThemeMode.light,
  Size size = _phone,
  String route = RouteNames.followUp,
}) async {
  setScreenSize(tester, size);
  await pumpApp(
    tester,
    locale: locale,
    themeMode: themeMode,
    initialRoute: route,
  );
}

const _en = [
  'Message',
  '0:12',
  '10:25 · “Is it expired?”',
  'No — the label says it expires in May 2027, if I read it correctly.',
  'AI · 10:25',
  'How many tablets a day?',
  '10:26',
  'The label says one tablet daily with food. Check with a pharmacist if you’re unsure.',
  'AI · 10:26',
];

const _ar = [
  'رسائل',
  '0:12',
  '١٠:٢٥ · «هل انتهت صلاحيته؟»',
  'لا — العلبة تقول إنه ينتهي في مايو ٢٠٢٧، إن كنت قرأتها صحيحًا.',
  'الذكاء الاصطناعي · ١٠:٢٥',
  'كم قرصًا في اليوم؟',
  '١٠:٢٦',
  'العلبة تقول قرص واحد يوميًا مع الطعام. اسأل الصيدلي إن لم تكن متأكدًا.',
  'الذكاء الاصطناعي · ١٠:٢٦',
];

/// The coloured box of the bubble that holds [text].
Finder _bubble(String text) => find
    .ancestor(of: find.text(text), matching: find.byType(DecoratedBox))
    .first;

Color _fill(WidgetTester tester, String text) =>
    (tester.widget<DecoratedBox>(_bubble(text)).decoration as BoxDecoration)
        .color!;

Finder _inkOf(String semanticsLabel) => find.descendant(
      of: find.bySemanticsLabel(semanticsLabel).first,
      matching: find.byType(InkWell),
    );

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await loadAppFonts();
  });

  group('Copy', () {
    testWidgets('shows the English conversation', (tester) async {
      await _open(tester);
      for (final text in _en) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
      expect(find.text('Type a question'), findsOneWidget);
    });

    testWidgets('shows the Arabic conversation', (tester) async {
      await _open(tester, locale: const Locale('ar'));
      for (final text in _ar) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
      expect(find.text('اكتب سؤالًا'), findsOneWidget);
    });
  });

  group('UI', () {
    testWidgets('lays the bubbles out as in Figma (English, 390 wide)', (
      tester,
    ) async {
      await _open(tester);
      final voice = tester.getRect(_bubble('0:12'));
      final answer1 = tester.getRect(_bubble(_en[3]));
      final question = tester.getRect(_bubble(_en[5]));
      final answer2 = tester.getRect(_bubble(_en[7]));

      for (final r in [voice, question]) {
        expect(r.right, 366);
        expect(r.left, 86);
      }
      for (final r in [answer1, answer2]) {
        expect(r.left, 24);
        expect(r.width, lessThanOrEqualTo(280));
      }
      expect(answer1.top - voice.bottom, 12);
      expect(question.top - answer1.bottom, 12);
      expect(answer2.top - question.bottom, 12);
      expect(voice.height, closeTo(92, 2));
      expect(question.height, 76);
    });

    testWidgets('the mic is a 56 circle after a 56 high field', (tester) async {
      await _open(tester);
      final mic = tester.getRect(_inkOf('Start voice input'));
      final field = tester.getRect(find.byType(TextField));
      expect(mic.size, const Size.square(56));
      expect(field.height, 56);
      expect(mic.left - field.right, 8);
      expect(mic.right, 366);
      expect(field.left, 24);
    });

    for (final theme in const [ThemeMode.light, ThemeMode.dark]) {
      for (final locale in const [Locale('en'), Locale('ar')]) {
        testWidgets('${locale.languageCode} / ${theme.name} uses its colours', (
          tester,
        ) async {
          await _open(tester, locale: locale, themeMode: theme);
          final colors =
              theme == ThemeMode.dark ? TcColors.dark : TcColors.light;
          final copy = locale.languageCode == 'ar' ? _ar : _en;

          expect(
            tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
            colors.bgCanvas,
          );
          expect(_fill(tester, copy[5]), colors.bgBrand);
          expect(_fill(tester, copy[3]), colors.bgSurfaceSunken);
          expect(
            tester.widget<Text>(find.text(copy[5])).style!.color,
            colors.textOnBrand,
          );
          expect(
            tester.widget<Text>(find.text(copy[3])).style!.color,
            colors.textPrimary,
          );
          expect(tester.takeException(), isNull);
        });
      }
    }

    testWidgets('follows a light/dark switch', (tester) async {
      await _open(tester);
      expect(_fill(tester, _en[5]), TcColors.light.bgBrand);
      await _open(tester, themeMode: ThemeMode.dark);
      expect(_fill(tester, _en[5]), TcColors.dark.bgBrand);
    });

    testWidgets('the question field takes typing', (tester) async {
      await _open(tester);
      await tester.enterText(find.byType(TextField), 'Is it safe?');
      expect(find.text('Is it safe?'), findsOneWidget);
    });
  });

  group('Arabic is right to left', () {
    testWidgets('mirrors the bubbles, play button and mic', (tester) async {
      await _open(tester, locale: const Locale('ar'));
      expect(
        Directionality.of(tester.element(find.byType(FollowUpView))),
        ui.TextDirection.rtl,
      );
      final voice = tester.getRect(_bubble('0:12'));
      final answer1 = tester.getRect(_bubble(_ar[3]));
      expect(voice.left, 24);
      expect(answer1.right, 366);

      final mic = tester.getRect(_inkOf('ابدأ الإدخال الصوتي'));
      expect(mic.left, 24);
      expect(tester.getRect(find.byType(TextField)).right, 366);

      final play = tester.getRect(_inkOf('تشغيل الرسالة الصوتية'));
      expect(play.center.dx, greaterThan(voice.center.dx));
    });

    testWidgets('the answer label starts at the start side', (tester) async {
      await _open(tester, locale: const Locale('ar'));
      final answer = tester.getRect(_bubble(_ar[3]));
      final meta = tester.getRect(find.text(_ar[4]));
      expect(meta.right, answer.right - 16);
    });
  });

  group('Layout', () {
    for (final width in const [320.0, 390.0, 834.0]) {
      for (final locale in const [Locale('en'), Locale('ar')]) {
        testWidgets('does not overflow at $width (${locale.languageCode})', (
          tester,
        ) async {
          await _open(tester, locale: locale, size: Size(width, 844));
          expect(tester.takeException(), isNull);
        });
      }
    }

    testWidgets('does not stretch across a tablet', (tester) async {
      await _open(tester, size: const Size(834, 1112));
      expect(tester.getRect(find.byType(TextField)).width, lessThan(600));
      expect(tester.getRect(_bubble(_en[3])).width, lessThanOrEqualTo(280));
    });

    testWidgets('keeps the field pinned while the conversation scrolls', (
      tester,
    ) async {
      await _open(tester, size: const Size(390, 400));
      final before = tester.getRect(find.byType(TextField));
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -300),
      );
      await tester.pump();
      expect(tester.getRect(find.byType(TextField)), before);
      expect(tester.takeException(), isNull);
    });
  });

  group('Opening and closing', () {
    testWidgets('the chat button of C28 opens I08', (tester) async {
      await _open(tester, route: RouteNames.bookingStatus);
      expect(find.byType(FollowUpView), findsNothing);

      await tester.tap(find.bySemanticsLabel('Message Peter'));
      await settle(tester);

      expect(find.byType(FollowUpView), findsOneWidget);
      expect(find.text('Message'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the Arabic chat button opens the Arabic conversation', (
      tester,
    ) async {
      await _open(
        tester,
        locale: const Locale('ar'),
        route: RouteNames.bookingStatus,
      );
      await tester.tap(find.bySemanticsLabel('راسل بيتر'));
      await settle(tester);

      expect(find.byType(FollowUpView), findsOneWidget);
      expect(find.text('رسائل'), findsOneWidget);
    });

    testWidgets('Back returns to C28', (tester) async {
      await _open(tester, route: RouteNames.bookingStatus);
      await tester.tap(find.bySemanticsLabel('Message Peter'));
      await settle(tester);

      await tester.tap(
        find.bySemanticsLabel('Back').hitTestable().first,
        warnIfMissed: false,
      );
      await settle(tester);

      expect(find.byType(FollowUpView), findsNothing);
      expect(find.byType(BookingStatusView), findsOneWidget);
      expect(find.text('Peter is on the way'), findsOneWidget);
    });

    testWidgets('Back in Arabic returns to C28', (tester) async {
      await _open(
        tester,
        locale: const Locale('ar'),
        route: RouteNames.bookingStatus,
      );
      await tester.tap(find.bySemanticsLabel('راسل بيتر'));
      await settle(tester);

      await tester.tap(
        find.bySemanticsLabel('رجوع').hitTestable().first,
        warnIfMissed: false,
      );
      await settle(tester);

      expect(find.byType(FollowUpView), findsNothing);
      expect(find.byType(BookingStatusView), findsOneWidget);
    });

    testWidgets('can be opened and closed repeatedly', (tester) async {
      await _open(tester, route: RouteNames.bookingStatus);
      for (var i = 0; i < 2; i++) {
        await tester.tap(find.bySemanticsLabel('Message Peter'));
        await settle(tester);
        expect(find.byType(FollowUpView), findsOneWidget);
        await tester.tap(
          find.bySemanticsLabel('Back').hitTestable().first,
          warnIfMissed: false,
        );
        await settle(tester);
        expect(find.byType(BookingStatusView), findsOneWidget);
      }
    });
  });

  group('Accessibility', () {
    semanticsWidgets('has labelled controls with big enough targets', (
      tester,
    ) async {
      await _open(tester);
      for (final label in const ['Play voice message', 'Start voice input']) {
        expect(find.bySemanticsLabel(label), findsWidgets, reason: label);
        final size = tester.getSize(_inkOf(label));
        expect(size.width, greaterThanOrEqualTo(48), reason: label);
        expect(size.height, greaterThanOrEqualTo(48), reason: label);
      }
      expect(find.bySemanticsLabel('Back'), findsWidgets);
    });

    semanticsWidgets('the field is announced with its hint', (tester) async {
      await _open(tester);
      expect(find.bySemanticsLabel('Type a question'), findsWidgets);
    });

    semanticsWidgets('the title is a header', (tester) async {
      await _open(tester);
      expect(
        tester.getSemantics(find.text('Message')),
        isSemantics(isHeader: true),
      );
    });

    testWidgets('text grows with the text size setting', (tester) async {
      await _open(tester);
      final normal = tester.getSize(find.text(_en[5])).height;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _open(tester);
      expect(
        tester.getSize(find.text(_en[5])).height,
        greaterThan(normal * 1.3),
      );
      expect(tester.takeException(), isNull);
    });
  });
}
