import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/theme/theme.dart';
import 'package:tut_care/core/widgets/widgets.dart';
import 'package:tut_care/presention/payment/remove_card/views/remove_card_sheet.dart';

import '../../../helpers/pump_app.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await loadAppFonts();
  });

  Future<void> open(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    ThemeMode themeMode = ThemeMode.light,
    Size size = const Size(390, 844),
  }) async {
    await setUpServices(tester);
    setScreenSize(tester, size);
    await pumpApp(
      tester,
      locale: locale,
      themeMode: themeMode,
      initialRoute: RouteNames.payment,
    );
    await tester.tap(find.bySemanticsLabel(RegExp('^(Delete|حذف) ')).first);
    await tester.pumpAndSettle();
  }

  group('RemoveCardSheet', () {
    testWidgets('opens from the delete button with the English copy',
        (tester) async {
      await open(tester);
      expect(find.byType(RemoveCardSheet), findsOneWidget);
      expect(find.text('Remove Visa •••• 4421?'), findsOneWidget);
      expect(find.text('You can add it again any time.'), findsOneWidget);
      expect(find.text('Remove card'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
    });

    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('Arabic $mode', (tester) async {
        await open(tester, locale: const Locale('ar'), themeMode: mode);
        expect(find.text('حذف فيزا •••• ٤٤٢١؟'), findsOneWidget);
        expect(find.text('تقدر تضيفها تاني في أي وقت.'), findsOneWidget);
        expect(find.text('حذف الكارت'), findsOneWidget);
        expect(find.text('إلغاء'), findsOneWidget);
        // Text starts at the right edge.
        expect(
          tester.getTopRight(find.text('حذف فيزا •••• ٤٤٢١؟')).dx,
          greaterThan(300),
        );
      });
    }

    testWidgets('Cancel closes and keeps the card', (tester) async {
      await open(tester);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.byType(RemoveCardSheet), findsNothing);
      expect(find.text('Visa •••• 4421'), findsOneWidget);
    });

    testWidgets('Remove card closes and removes the row', (tester) async {
      await open(tester);
      await tester.tap(find.text('Remove card'));
      await tester.pumpAndSettle();
      expect(find.byType(RemoveCardSheet), findsNothing);
      expect(find.text('Visa •••• 4421'), findsNothing);
    });

    testWidgets('title is a header and buttons are 48+ high', (tester) async {
      await open(tester);
      final data = tester
          .getSemantics(find.text('Remove Visa •••• 4421?'))
          .getSemanticsData();
      expect(data.flagsCollection.isHeader, isTrue);
      for (final l in ['Remove card', 'Cancel']) {
        final r = tester.getRect(find.ancestor(
          of: find.text(l),
          matching: find.byType(TcButton),
        ));
        expect(r.height, greaterThanOrEqualTo(TcSizes.touchMin));
      }
    });

    testWidgets('does not overflow at 200% text', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await open(tester);
      expect(tester.takeException(), isNull);
    });

    testWidgets('not wider than the content width on a tablet', (tester) async {
      await open(tester, size: const Size(1024, 1366));
      expect(
        tester.getSize(find.byType(RemoveCardSheet)).width,
        lessThanOrEqualTo(TcSizes.contentMaxWidth),
      );
    });
  });
}
