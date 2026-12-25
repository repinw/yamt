// F16, R1: while a cooking runs, a line the recipe ignores ("Kümmel") that
// the cook has taken shows its state like any taken line; one that is still
// left out stays muted as before.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'recipe_page_harness.dart';

/// The color of the text that reads [text] in [row].
Color? _colorOf(Finder row, String text) {
  Color? found;
  void visit(InlineSpan span, Color? inherited) {
    final color = span.style?.color ?? inherited;
    if (span is TextSpan) {
      if ((span.text ?? '').contains(text)) found ??= color;
      for (final child in span.children ?? const <InlineSpan>[]) {
        visit(child, color);
      }
    }
  }

  for (final element
      in find.descendant(of: row, matching: find.byType(RichText)).evaluate()) {
    visit((element.widget as RichText).text, null);
  }
  return found;
}

void main() {
  Finder row(int index) => find.byKey(key('recipe-ingredient-$index'));

  testWidgets('R1: Kümmel still left out in the cooking: "weggelassen" and '
      'muted', (tester) async {
    await openRecipePage(
      tester,
      runs: [
        runOf(originalLines, ignored: const [lineKuemmel]),
      ],
    );

    expect(textOf(row(4)), contains('weggelassen'));
    expect(_colorOf(row(4), 'Kümmel'), isNot(_colorOf(row(0), 'Rinderhack')));
  });

  testWidgets('R1: Kümmel taken in the cooking: not muted and shows its '
      'state like any taken line', (tester) async {
    await openRecipePage(
      tester,
      runs: [
        runOf(originalLines, settle: {4: takes('i-1', 3)}),
      ],
      items: [vorratItem('i-1', kcal: 160, protein: 16, carbs: 8, fat: 4)],
    );

    expect(textOf(row(4)), contains('bereit'));
    expect(textOf(row(4)), isNot(contains('weggelassen')));
    expect(_colorOf(row(4), 'Kümmel'), _colorOf(row(0), 'Rinderhack'));
  });
}
