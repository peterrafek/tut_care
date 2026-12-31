import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// Every text on screen that is broken inside a word, or cut off.
///
/// A paragraph narrower than its longest word can only break that word.
List<String> brokenTexts(WidgetTester tester) {
  final broken = <String>[];
  void visit(RenderObject object) {
    final (text, cut, maxWidth) = switch (object) {
      RenderParagraph() => (
          object.text.toPlainText(),
          object.didExceedMaxLines,
          object.constraints.maxWidth,
        ),
      // One line scrolls sideways; only longer texts wrap.
      RenderEditable(maxLines: != 1) => (
          object.text?.toPlainText() ?? '',
          false,
          object.constraints.maxWidth,
        ),
      _ => ('', false, double.infinity),
    };
    if (cut ||
        (object is RenderBox &&
            maxWidth.isFinite &&
            object.getMinIntrinsicWidth(double.infinity) > maxWidth + .5)) {
      broken.add(text);
    }
    object.visitChildren(visit);
  }

  visit(tester.binding.rootElement!.renderObject!);
  return broken;
}
