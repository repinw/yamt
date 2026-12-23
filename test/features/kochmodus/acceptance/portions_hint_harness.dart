// What the tests of K29 (the hint above the sentence of a step when other
// portions are cooked) read from the page. The hint is found by
// `KochmodusGuideStep.portionsHintKey`, whatever widgets it is made of.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_guide_step.dart';

import 'recipe_step_acceptance_harness.dart';

/// The hint of the page.
Finder get portionsHint => find.byKey(KochmodusGuideStep.portionsHintKey);

/// The first sentence of the hint when the recipe is for [portions] (German).
String hintFirst(int portions) =>
    'Mengen im Text gelten für '
    '${portions == 1 ? '1 Portion' : '$portions Portionen'}.';

/// The second sentence of the hint (German).
const String hintSecond = 'Deine Mengen stehen auf den Kacheln.';

/// The paragraphs of the hint; the glyph of an icon is no paragraph.
Finder get hintParagraphs => find.descendant(
  of: portionsHint,
  matching: find.byElementPredicate(
    (element) =>
        element.widget is RichText &&
        element.findAncestorWidgetOfExactType<Icon>() == null,
  ),
  matchRoot: true,
);

/// The text of the hint as the person reads it: its paragraphs joined by a
/// space, spaces collapsed.
String hintText(WidgetTester tester) => [
  for (final rich in tester.widgetList<RichText>(hintParagraphs))
    plain(rich.text.toPlainText()),
].join(' ').replaceAll(RegExp(r'\s+'), ' ').trim();

/// The style of every character of the hint, with its character, in reading
/// order (the paragraphs one after the other, a space between).
List<(String, TextStyle?)> hintChars(WidgetTester tester) {
  final chars = <(String, TextStyle?)>[];
  for (final rich in tester.widgetList<RichText>(hintParagraphs)) {
    if (chars.isNotEmpty) chars.add((' ', null));
    chars.addAll(styledChars(rich.text));
  }
  return chars;
}

/// The one style shared by the characters of [sentence] in the hint, or null
/// when they differ or the sentence is not in the hint.
TextStyle? hintStyleOf(WidgetTester tester, String sentence) {
  final chars = hintChars(tester);
  final text = plain(chars.map((c) => c.$1).join());
  final at = text.indexOf(sentence);
  if (at < 0) return null;
  final styles = {
    for (var i = at; i < at + sentence.length; i++)
      if (chars[i].$1 != ' ') chars[i].$2,
  };
  return styles.length == 1 ? styles.single : null;
}
