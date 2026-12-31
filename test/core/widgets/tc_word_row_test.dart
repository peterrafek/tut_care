import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tut_care/core/theme/theme.dart';
import 'package:tut_care/core/widgets/widgets.dart';

const _leading = Key('leading'), _trailing = Key('trailing');
const _text = Key('text');

/// A 40 leading and a 60 trailing part, 16 apart, around text whose longest
/// word is [word] wide.
Future<void> _pump(
  WidgetTester tester, {
  required double width,
  required double word,
  bool leading = true,
  bool below = false,
  double padding = 0,
  double? stackedPadding,
  TextDirection direction = TextDirection.ltr,
  bool intrinsic = false,
}) {
  final row = TcWordRow(
    gap: 16,
    padding: padding,
    stackedPadding: stackedPadding,
    whenStacked: below ? TcWordRowTrailing.belowEnd : TcWordRowTrailing.beside,
    leading:
        leading ? const SizedBox(key: _leading, width: 40, height: 40) : null,
    trailing: const SizedBox(key: _trailing, width: 60, height: 30),
    child: SizedBox(key: _text, width: word, height: 20),
  );
  return tester.pumpWidget(
    Directionality(
      textDirection: direction,
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: width,
          child: intrinsic ? IntrinsicHeight(child: row) : row,
        ),
      ),
    ),
  );
}

void main() {
  Rect rect(WidgetTester tester, Key key) => tester.getRect(find.byKey(key));

  testWidgets('is a plain row while the words fit', (tester) async {
    await _pump(tester, width: 300, word: 100);
    expect(rect(tester, _leading), const Rect.fromLTWH(0, 0, 40, 40));
    expect(rect(tester, _trailing), const Rect.fromLTWH(240, 5, 60, 30));
    // As wide as an Expanded would be.
    expect(rect(tester, _text), const Rect.fromLTWH(56, 10, 168, 20));
  });

  testWidgets('first the space before the trailing part shrinks', (
    tester,
  ) async {
    await _pump(tester, width: 226, word: 100);
    expect(rect(tester, _text).left, 56);
    expect(rect(tester, _trailing).left - rect(tester, _text).right, 10);
  });

  testWidgets('then the text goes under the icon', (tester) async {
    for (final intrinsic in [false, true]) {
      await _pump(tester, width: 200, word: 150, intrinsic: intrinsic);
      expect(rect(tester, _leading).topLeft, Offset.zero);
      expect(rect(tester, _trailing).topRight, const Offset(200, 5));
      expect(rect(tester, _text).topLeft, const Offset(0, 48));
      expect(tester.getSize(find.byType(TcWordRow)), const Size(200, 68));
    }
  });

  testWidgets('and mirrors in Arabic', (tester) async {
    await _pump(
      tester,
      width: 200,
      word: 150,
      direction: TextDirection.rtl,
    );
    expect(rect(tester, _leading).right, 200);
    expect(rect(tester, _trailing).left, 0);
    expect(rect(tester, _text).right, 200);
  });

  testWidgets('a word wider than the whole row is drawn smaller', (
    tester,
  ) async {
    await _pump(
      tester,
      width: 200,
      word: 340,
      padding: 40,
      stackedPadding: 15,
    );
    expect(rect(tester, _text).left, 15);
    expect(rect(tester, _text).right, closeTo(185, .01));
    expect(rect(tester, _text).height, closeTo(10, .01));
  });

  testWidgets('a trailing text goes under the text instead', (tester) async {
    await _pump(tester, width: 200, word: 130, below: true);
    expect(rect(tester, _text).left, 56);
    expect(rect(tester, _trailing).topRight, const Offset(200, 48));
    // Also without an icon.
    await _pump(tester, width: 200, word: 180, leading: false);
    expect(rect(tester, _text).topLeft, Offset.zero);
    expect(rect(tester, _trailing).topRight, const Offset(200, 28));
  });

  testWidgets('taps reach the parts under each other', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(extensions: const [TcColors.light]),
        home: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 120,
            child: TcWordRow(
              gap: 16,
              leading: const SizedBox.square(dimension: 40),
              trailing: GestureDetector(
                key: _trailing,
                behavior: HitTestBehavior.opaque,
                onTap: () => taps++,
                child: const SizedBox.square(dimension: 48),
              ),
              child: const SizedBox(width: 110, height: 20),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(_trailing));
    expect(taps, 1);
  });
}
