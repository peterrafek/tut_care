import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tut_care/core/widgets/tc_whole_words.dart';

// The test font draws every letter as a square, 10 wide here.
const _style = TextStyle(fontSize: 10, height: 1);

Future<void> _pump(
  WidgetTester tester,
  double width, {
  double side = 0,
  double? minSide,
  bool oneLine = false,
  VoidCallback? onTap,
}) =>
    tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: width,
            child: IntrinsicHeight(
              child: TcWholeWords(
                sidePadding: side,
                minSidePadding: minSide,
                oneLine: oneLine,
                child: GestureDetector(
                  onTap: onTap,
                  child: const Text('short longest', style: _style),
                ),
              ),
            ),
          ),
        ),
      ),
    );

Rect _text(WidgetTester tester) => tester.getRect(find.text('short longest'));

void main() {
  testWidgets('changes nothing while the words fit', (tester) async {
    await _pump(tester, 90, side: 10);
    expect(_text(tester), const Rect.fromLTWH(10, 0, 70, 20));
  });

  testWidgets('gives up side padding first', (tester) async {
    await _pump(tester, 80, side: 10, minSide: 2);
    expect(_text(tester), const Rect.fromLTWH(5, 0, 70, 20));
  });

  testWidgets('then draws the text smaller, in one piece', (tester) async {
    var taps = 0;
    await _pump(tester, 39, side: 10, minSide: 2, onTap: () => taps++);
    expect(_text(tester), const Rect.fromLTWH(2, 0, 35, 10));
    await tester.tapAt(const Offset(30, 8));
    expect(taps, 1);
    await tester.tapAt(const Offset(38.5, 8));
    expect(taps, 1);
  });

  testWidgets('can keep the whole text on one line', (tester) async {
    await _pump(tester, 65, oneLine: true);
    expect(_text(tester), const Rect.fromLTWH(0, 0, 65, 5));
  });
}
