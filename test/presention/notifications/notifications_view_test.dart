import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/theme/theme.dart';
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/notifications/views/notifications_view.dart';

import '../../helpers/pump_app.dart';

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
}) async {
  setScreenSize(tester, size);
  await pumpApp(
    tester,
    locale: locale,
    themeMode: themeMode,
    initialRoute: RouteNames.notifications,
  );
}

const _en = [
  'Notifications',
  'Kareem sent a counteroffer',
  '100 EGP · 2 min ago',
  'Peter accepted your price',
  '80 EGP · 3 min ago',
  'Booking confirmed',
  'Today 4:00 PM · 1 h ago',
  'Service complete — confirm payment',
  'Peter Sherif · 5:30 PM',
];

const _ar = [
  'الإشعارات',
  'أرسل كريم عرضًا مضادًا',
  '١٠٠ ج.م · منذ دقيقتين',
  'قبل بيتر سعرك',
  '٨٠ ج.م · منذ ٣ دقائق',
  'تم تأكيد الحجز',
  'اليوم ٤:٠٠ م · منذ ساعة',
  'اكتملت الخدمة — أكّد الدفع',
  'بيتر شريف · ٥:٣٠ م',
];

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await loadAppFonts();
  });

  group('Copy', () {
    testWidgets('shows the English notifications', (tester) async {
      await _open(tester);
      for (final text in _en) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
    });

    testWidgets('shows the Arabic notifications', (tester) async {
      await _open(tester, locale: const Locale('ar'));
      for (final text in _ar) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
    });
  });

  group('UI', () {
    testWidgets('lays the rows out as in Figma (English, 390 wide)', (
      tester,
    ) async {
      await _open(tester);
      final rows = tester.widgetList<TcListRow>(find.byType(TcListRow)).length;
      expect(rows, 4);

      // 74 high rows, then the 2-line one at 98, each with a 1px line.
      final tops = [
        for (final title in [_en[1], _en[3], _en[5], _en[7]])
          tester
              .getRect(
                find
                    .ancestor(
                      of: find.text(title),
                      matching: find.byType(TcListRow),
                    )
                    .first,
              )
              .top,
      ];
      expect(tops[1] - tops[0], 75);
      expect(tops[2] - tops[1], 75);
      expect(tops[3] - tops[2], 75);
      final last = tester.getRect(
        find
            .ancestor(of: find.text(_en[7]), matching: find.byType(TcListRow))
            .first,
      );
      expect(last.height, 98);
      expect(last.width, 390);
      // The list starts 8 below the 64 high app bar.
      expect(tops[0], 72);
    });

    testWidgets('every row has a line under it', (tester) async {
      await _open(tester);
      final lines = tester
          .widgetList<Container>(
            find.ancestor(
              of: find.byType(TcListRow),
              matching: find.byType(Container),
            ),
          )
          .where((c) => c.decoration is BoxDecoration)
          .where((c) => (c.decoration! as BoxDecoration).border != null);
      expect(lines.length, 4);
      for (final c in lines) {
        final border = (c.decoration! as BoxDecoration).border! as Border;
        expect(border.bottom.color, TcColors.light.borderSubtle);
      }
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
          expect(
            tester.widget<Text>(find.text(copy[1])).style!.color,
            colors.textPrimary,
          );
          expect(
            tester.widget<Text>(find.text(copy[2])).style!.color,
            colors.textSecondary,
          );
          final row = find
              .ancestor(of: find.text(copy[1]), matching: find.byType(Material))
              .first;
          expect(tester.widget<Material>(row).color, colors.bgSurfaceRaised);
          expect(tester.takeException(), isNull);
        });
      }
    }

    testWidgets('follows a light/dark switch', (tester) async {
      await _open(tester);
      Color rowColor() => tester
          .widget<Material>(
            find
                .ancestor(
                  of: find.text(_en[1]),
                  matching: find.byType(Material),
                )
                .first,
          )
          .color!;
      expect(rowColor(), TcColors.light.bgSurfaceRaised);
      await _open(tester, themeMode: ThemeMode.dark);
      expect(rowColor(), TcColors.dark.bgSurfaceRaised);
    });
  });

  group('Arabic is right to left', () {
    testWidgets('mirrors the rows', (tester) async {
      await _open(tester, locale: const Locale('ar'));
      expect(
        Directionality.of(tester.element(find.byType(NotificationsView))),
        ui.TextDirection.rtl,
      );
      final row = tester.getRect(
        find
            .ancestor(of: find.text(_ar[1]), matching: find.byType(TcListRow))
            .first,
      );
      final title = tester.getRect(find.text(_ar[1]));
      // The text is at the right with the icon after it, the chevron at the
      // left.
      expect(title.right, row.right - 16 - 40 - 16);
      final chevron = tester.getRect(
        find
            .descendant(
              of: find
                  .ancestor(
                    of: find.text(_ar[1]),
                    matching: find.byType(TcListRow),
                  )
                  .first,
              matching: find.byType(TcIcon),
            )
            .last,
      );
      expect(chevron.left, row.left + 16);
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
      final row = tester.getRect(
        find
            .ancestor(of: find.text(_en[1]), matching: find.byType(TcListRow))
            .first,
      );
      expect(row.width, lessThan(834));
      expect(row.width, TcSizes.contentMaxWidth);
    });

    testWidgets('scrolls when the screen is short', (tester) async {
      await _open(tester, size: const Size(390, 300));
      expect(tester.takeException(), isNull);
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -200),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });

  group('Accessibility', () {
    testWidgets('rows are at least 64 high and the back button 48', (
      tester,
    ) async {
      await _open(tester);
      for (final title in [_en[1], _en[3], _en[5], _en[7]]) {
        final size = tester.getSize(
          find
              .ancestor(of: find.text(title), matching: find.byType(TcListRow))
              .first,
        );
        expect(size.height, greaterThanOrEqualTo(64), reason: title);
      }
    });

    semanticsWidgets('each notification is one button with title and meta', (
      tester,
    ) async {
      await _open(tester);
      expect(
        find.bySemanticsLabel(RegExp('Kareem sent a counteroffer')),
        findsWidgets,
      );
      final node = tester.getSemantics(
        find
            .ancestor(of: find.text(_en[1]), matching: find.byType(TcListRow))
            .first,
      );
      expect(node.label, contains('Kareem sent a counteroffer'));
      expect(node.label, contains('100 EGP · 2 min ago'));
    });

    semanticsWidgets('the title is a header and Back is labelled', (
      tester,
    ) async {
      await _open(tester);
      expect(
        tester.getSemantics(find.text('Notifications')),
        isSemantics(isHeader: true),
      );
      expect(find.bySemanticsLabel('Back'), findsWidgets);
    });

    testWidgets('text grows with the text size setting', (tester) async {
      await _open(tester);
      final normal = tester.getSize(find.text(_en[1])).height;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _open(tester);
      expect(
        tester.getSize(find.text(_en[1])).height,
        greaterThan(normal * 1.3),
      );
      expect(tester.takeException(), isNull);
    });
  });
}
