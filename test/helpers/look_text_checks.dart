// Checks for the look criteria "A: ganz zeigen" (user, 2026-12-17): a text
// is shown in full (no "..."), and a number with its unit, a letter with its
// number, or a date never splits across two lines. They test the decision,
// not pixels: no dp value, no font size.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// [text] with every no-break space as a plain space, so a test reads the
/// words whether or not the code joins them with no-break spaces.
String plainWords(String text) => text.replaceAll(RegExp('[  ]'), ' ');

/// The paragraphs of [within] (or of the whole screen) whose words, with
/// no-break spaces read as spaces, satisfy [matches].
Finder paragraphWhere(
  bool Function(String words) matches, {
  Finder? within,
  String? description,
}) {
  final inside = find.byWidgetPredicate(
    (widget) =>
        widget is RichText && matches(plainWords(widget.text.toPlainText())),
    description: description ?? 'a paragraph that matches',
  );
  return within == null
      ? inside
      : find.descendant(of: within, matching: inside);
}

/// The paragraph that reads exactly [words] (no-break spaces read as spaces).
Finder paragraphOf(String words, {Finder? within}) => paragraphWhere(
  (text) => text == words,
  within: within,
  description: 'a paragraph "$words"',
);

RenderParagraph _render(WidgetTester tester, Finder finder) {
  expect(finder, findsOneWidget, reason: 'the paragraph is on screen once');
  return tester.renderObject<RenderParagraph>(finder);
}

/// Fails if the paragraph is cut: it must not end in "..." and must show
/// every line it needs.
void expectShownInFull(WidgetTester tester, Finder paragraph) {
  final render = _render(tester, paragraph);
  expect(
    render.didExceedMaxLines,
    isFalse,
    reason:
        'the text is cut by "..." (maxLines): "${render.text.toPlainText()}"',
  );
  expect(
    render.text.toPlainText(),
    isNot(contains('…')),
    reason: 'the text carries an ellipsis character itself',
  );
}

/// Fails if [paragraph] is clipped: a line of it is wider than the paragraph
/// itself, so its end lies outside what the screen shows. The text may wrap,
/// but no line may run out of the box.
///
/// A text with `softWrap: false` never reports `didExceedMaxLines`, so this
/// is the check that catches its clipped end.
void expectNotClipped(WidgetTester tester, Finder paragraph, String why) {
  final render = _render(tester, paragraph);
  final box = render.size.width;
  final text = render.text.toPlainText();
  // A space at the end of a wrapped line hangs out past the box without
  // showing, so only the letters of each line are measured.
  for (var i = 0; i < text.length; i++) {
    if (text[i] == ' ' || text[i] == '\n') continue;
    final boxes = render.getBoxesForSelection(
      TextSelection(baseOffset: i, extentOffset: i + 1),
    );
    for (final textBox in boxes) {
      expect(
        textBox.right,
        lessThanOrEqualTo(box + 0.5),
        reason:
            '$why is clipped: its text reaches ${textBox.right} in a box of '
            '$box ("$text")',
      );
    }
  }
}

/// Fails if one of [parts] stands on two or more lines of [paragraph].
///
/// A part that is wider than the paragraph even on a line of its own cannot
/// stay whole, so it is not asked to. Returns how many parts were checked.
int expectPartsOnOneLine(
  WidgetTester tester,
  Finder paragraph,
  List<String> parts,
) {
  final render = _render(tester, paragraph);
  final words = plainWords(render.text.toPlainText());
  final alone = TextPainter(
    text: render.text,
    textDirection: render.textDirection,
    textScaler: render.textScaler,
    locale: render.locale,
  )..layout();
  addTearDown(alone.dispose);
  final room = render.constraints.maxWidth;
  var checked = 0;
  for (final part in parts) {
    final start = words.indexOf(part);
    expect(start, isNot(-1), reason: '"$part" is in "$words"');
    final selection = TextSelection(
      baseOffset: start,
      extentOffset: start + part.length,
    );
    final unbroken = alone
        .getBoxesForSelection(selection)
        .fold<double>(0, (sum, box) => sum + box.right - box.left);
    if (unbroken > room) continue;
    checked++;
    final lines = render
        .getBoxesForSelection(selection)
        .map((box) => ((box.top + box.bottom) / 2).round())
        .toSet();
    expect(
      lines.length,
      1,
      reason:
          '"$part" is split across ${lines.length} lines in "$words" '
          '(0 lines: the part is cut away)',
    );
  }
  return checked;
}

/// The groups of a macro line: "120 kcal", "E 3", "K 12", "F 4".
List<String> macroGroups(String words) => words.split(RegExp(r' · |\n'));
