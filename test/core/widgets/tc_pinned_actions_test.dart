import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tut_care/core/widgets/widgets.dart';

const _content = Key('content'), _actions = Key('actions');

/// [content] high text above [actions] high buttons, on a screen 300 by 600.
Future<void> _pump(
  WidgetTester tester, {
  required double content,
  required double actions,
  VoidCallback? onTap,
}) =>
    tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 300,
            height: 600,
            child: TcPinnedActions(
              content: SingleChildScrollView(
                key: _content,
                child: SizedBox(height: content),
              ),
              actions: GestureDetector(
                key: _actions,
                onTap: onTap,
                behavior: HitTestBehavior.opaque,
                child: SizedBox(height: actions),
              ),
            ),
          ),
        ),
      ),
    );

void main() {
  Rect rect(WidgetTester tester, Key key) => tester.getRect(find.byKey(key));

  testWidgets('the actions are pinned below the content', (tester) async {
    for (final content in [100.0, 2000.0]) {
      await _pump(tester, content: content, actions: 200);
      expect(rect(tester, _content), const Rect.fromLTWH(0, 0, 300, 400));
      expect(rect(tester, _actions), const Rect.fromLTWH(0, 400, 300, 200));
    }
    // Only the content scrolls.
    await tester.drag(find.byKey(_content), const Offset(0, -300));
    await tester.pump();
    expect(rect(tester, _actions).top, 400);
  });

  testWidgets('actions that leave less than a third scroll with the content', (
    tester,
  ) async {
    await _pump(tester, content: 500, actions: 400);
    expect(rect(tester, _content).height, 200);
    expect(rect(tester, _actions).top, 200);

    var taps = 0;
    await _pump(tester, content: 500, actions: 410, onTap: () => taps++);
    expect(rect(tester, _content), const Rect.fromLTWH(0, 0, 300, 500));
    expect(rect(tester, _actions), const Rect.fromLTWH(0, 500, 300, 410));

    await tester.drag(find.byKey(_content), const Offset(0, -900));
    await tester.pump();
    expect(rect(tester, _actions).bottom, 600);
    await tester.tap(find.byKey(_actions));
    expect(taps, 1);
  });

  testWidgets('short content still leaves the actions at the bottom', (
    tester,
  ) async {
    await _pump(tester, content: 50, actions: 450);
    expect(rect(tester, _actions).bottom, 600);
  });
}
