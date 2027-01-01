import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tut_care/core/accessibility/app_preferences.dart';
import 'package:tut_care/core/accessibility/tc_accessibility_scope.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/core/widgets/widgets.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/whole_words.dart';

const _labels = {
  'en': ['Live', 'Bookings', 'Home', 'Smart Scan', 'Profile'],
  'ar': ['مباشر', 'الحجوزات', 'الرئيسية', 'المسح الذكي', 'حسابي'],
};

const _routes = [
  RouteNames.home,
  RouteNames.bookings,
  RouteNames.smartScan,
  RouteNames.profile,
];

Finder _inBar(Finder finder) =>
    find.descendant(of: find.byType(TcBottomNav), matching: finder);

RenderParagraph _paragraph(WidgetTester tester, String label) =>
    tester.renderObject<RenderParagraph>(
      find.descendant(
        of: _inBar(find.text(label)),
        matching: find.byType(RichText),
      ),
    );

void main() {
  setUpAll(loadAppFonts);

  /// Opens [route] at the text and button [scale], or with only the phone's
  /// own text size when [system] is set.
  Future<void> open(
    WidgetTester tester,
    String route, {
    required String code,
    required double width,
    required double scale,
    bool system = false,
  }) async {
    await setUpServices(tester);
    if (system) {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    }
    setScreenSize(tester, Size(width, 844));
    await pumpApp(
      tester,
      initialRoute: route,
      locale: Locale(code),
      wrap: (child) => TcAccessibilityScope(
        preferences: AppPreferences(uiScale: system ? 1 : scale),
        child: child,
      ),
    );
  }

  for (final MapEntry(key: code, value: labels) in _labels.entries) {
    for (final width in [320.0, 390.0]) {
      for (final scale in [1.1, 1.3, 1.6, 2.0]) {
        for (final system in [false, true]) {
          testWidgets(
              '$code ${width.toInt()} ${(scale * 100).round()}%'
              '${system ? ' phone text size' : ''}: whole labels, at most two '
              'lines, never small', (tester) async {
            for (final route in _routes) {
              await open(
                tester,
                route,
                code: code,
                width: width,
                scale: scale,
                system: system,
              );
              expect(tester.takeException(), isNull);
              expect(brokenTexts(tester), isEmpty);

              final sizes = <double>{};
              Rect? before;
              for (final label in labels) {
                final text = _paragraph(tester, label);
                sizes.add(text.textScaler.scale(1));
                expect(
                  find.ancestor(
                    of: _inBar(find.text(label)),
                    matching: find.byType(FittedBox),
                  ),
                  findsNothing,
                  reason: 'not shrunk',
                );
                final lines = text
                    .getBoxesForSelection(
                      TextSelection(
                        baseOffset: 0,
                        extentOffset: label.length,
                      ),
                    )
                    .map((b) => b.top.round())
                    .toSet();
                expect(lines.length, lessThanOrEqualTo(2), reason: label);
                if (!label.contains(' ')) expect(lines.length, 1);

                final button = tester.getRect(
                  find
                      .ancestor(
                        of: _inBar(find.text(label)),
                        matching: find.byType(InkWell),
                      )
                      .first,
                );
                expect(button.width, greaterThanOrEqualTo(48));
                expect(button.height, greaterThanOrEqualTo(48));
                expect(button.left, greaterThanOrEqualTo(0));
                expect(button.right, lessThanOrEqualTo(width));
                if (before != null) {
                  expect(button.overlaps(before.deflate(.01)), isFalse);
                }
                before = button;
              }
              expect(sizes, hasLength(1), reason: 'all labels alike');
              expect(sizes.single, greaterThan(1), reason: 'never below 100%');
              expect(sizes.single, lessThanOrEqualTo(scale + .001));

              final icons = {
                for (final icon in _inBar(find.byType(TcIcon)).evaluate())
                  tester
                      .getCenter(find.byWidget(icon.widget))
                      .dy
                      .toStringAsFixed(1),
              };
              expect(icons, hasLength(1), reason: 'icons on one line');
              if (const bool.fromEnvironment('SHOW')) {
                debugPrint(
                  'SIZE $code ${width.toInt()} $scale ${system ? 'phone' : 'app'} '
                  '$route ${sizes.single.toStringAsFixed(2)} bar '
                  '${tester.getSize(find.byType(TcBottomNav)).height.round()}',
                );
              }
            }
          });
        }
      }
    }

    testWidgets('$code: a label of two words takes two lines', (tester) async {
      await open(tester, RouteNames.home, code: code, width: 390, scale: 2);
      final two = _paragraph(tester, labels[3]).size.height;
      final one = _paragraph(tester, labels[1]).size.height;
      expect(two, closeTo(one * 2, 1));
    });

    testWidgets('$code: at 100% one line, as designed', (tester) async {
      await open(tester, RouteNames.home, code: code, width: 390, scale: 1);
      expect(tester.getSize(find.byType(TcBottomNav)), const Size(390, 88));
      for (final label in labels) {
        final text = tester.widget<Text>(_inBar(find.text(label)));
        expect(text.maxLines, 1);
        expect(text.textScaler, isNull);
      }
    });
  }
}
