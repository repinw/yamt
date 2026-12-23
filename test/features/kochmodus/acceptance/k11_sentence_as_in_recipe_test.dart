// K11 of the kochmodus criteria (user decision 2026-12-22): the sentence of a
// step reads exactly as the step's text in the recipe, at any portions and
// with any line said, weighed or left out, and no part of it is marked.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_weigh_sheet.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import 'recipe_step_acceptance_harness.dart';
import 'step_text_harness.dart';

/// A row of the table of K11: a step with its lines, of which the AI assigned
/// `uses` to the step.
typedef _Row = ({String step, List<String> lines, StepLines uses});

const _Row _spices = (
  step: '2 TL Paprikapulver und 1 TL Kümmel einrühren.',
  lines: ['2 TL Paprikapulver', '1 TL Kümmel'],
  uses: [(0, 'Paprikapulver'), (1, 'Kümmel')],
);
const _Row _rice = (
  step: 'Reis aufsetzen (240 g Reis mit 480 ml Wasser).',
  lines: ['240 g Reis', '480 ml Wasser'],
  uses: [(0, 'Reis'), (1, 'Wasser')],
);
const _Row _onionMayo = (
  step: 'Zwiebel würfeln und mit Mayonnaise verrühren.',
  lines: ['1 Zwiebel', '2 EL Mayonnaise'],
  uses: [(0, 'Zwiebel'), (1, 'Mayonnaise')],
);
const _Row _onions = (
  step: '2 große Zwiebeln (200 g) hacken.',
  lines: ['2 Zwiebeln'],
  uses: [(0, 'Zwiebeln')],
);
const _Row _oil = (
  step: 'Auf Stufe 3 das Öl (2 EL) erhitzen.',
  lines: ['2 EL Öl'],
  uses: [(0, 'Öl')],
);
const _Row _mix = (
  step: mixStep,
  lines: noodleLines,
  uses: [(1, 'Zwiebel'), (2, 'Thunfisch'), (3, 'Mais'), (4, 'Mayonnaise')],
);
const _Row _all = (
  step: 'Alles verrühren.',
  lines: ['1 Dose Thunfisch', '1 Dose Mais', '2 EL Mayonnaise'],
  uses: [(0, ''), (1, ''), (2, '')],
);

/// Whether no character of the sentence [rich] has a background color.
bool _nothingMarked(RichText rich) =>
    [for (final (_, style) in styledChars(rich.text)) style?.backgroundColor]
        .every((color) => color == null);

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  Future<void> open(
    WidgetTester tester,
    _Row row, {
    int portions = ownPortions,
    Set<int> ignored = const {},
  }) => openTextStep(
    tester,
    harness,
    lines: row.lines,
    steps: [row.step],
    stepLines: [row.uses],
    portions: portions,
    ignored: ignored,
  );

  void expectAsInRecipe(WidgetTester tester, String step) {
    expect(sentence(step), findsOneWidget, reason: shownSentence(tester, step));
    expect(_nothingMarked(tester.widget<RichText>(sentence(step))), isTrue);
  }

  for (final (row, cooking, portions) in [
    (_spices, "the recipe's own portions", ownPortions),
    (_spices, "twice the recipe's own portions", 2 * ownPortions),
    (_rice, "the recipe's own portions", ownPortions),
    (_rice, "twice the recipe's own portions", 2 * ownPortions),
    (_onionMayo, "the recipe's own portions", ownPortions),
    (_onionMayo, "twice the recipe's own portions", 2 * ownPortions),
    (_onions, "the recipe's own portions", ownPortions),
    (_onions, "twice the recipe's own portions", 2 * ownPortions),
    (_oil, "the recipe's own portions", ownPortions),
    (_oil, "twice the recipe's own portions", 2 * ownPortions),
    (_mix, "the recipe's own portions", ownPortions),
    (_all, "twice the recipe's own portions", 2 * ownPortions),
  ]) {
    testWidgets('K11: "${row.step}" reads as in the recipe for $cooking', (
      tester,
    ) async {
      await open(tester, row, portions: portions);

      expectAsInRecipe(tester, row.step);
      await closePage(tester);
    });
  }

  testWidgets('K11: "3 TL Paprika" said leaves the sentence as in the '
      'recipe', (tester) async {
    await open(tester, _spices);

    await sayAmount(tester, harness, '3 TL Paprika');

    expectAsInRecipe(tester, _spices.step);
    await closePage(tester);
  });

  testWidgets('K11: "1 TL Kümmel" left out leaves the sentence as in the '
      'recipe', (tester) async {
    await open(tester, _spices, ignored: const {1});

    expectAsInRecipe(tester, _spices.step);
    await closePage(tester);
  });

  testWidgets('K11: a line changed in "Wiegen" leaves the sentence as in the '
      'recipe', (tester) async {
    await open(tester, _spices);
    await tester.tap(find.byKey(tileKey('line-0')));
    await harness.idle(tester);

    for (final digit in [9, 0]) {
      await tester.tap(find.byKey(KochmodusWeighSheet.digitKey(digit)));
      await tester.pump();
    }
    await tester.tap(find.byKey(KochmodusWeighSheet.confirmKey));
    await harness.idle(tester);

    expect(
      joined(tester, find.byKey(tileKey('line-0'))),
      matches(RegExp(r'90\s*g\b')),
      reason: 'the tile shows the weighed amount',
    );
    expectAsInRecipe(tester, _spices.step);
    await closePage(tester);
  });
}
