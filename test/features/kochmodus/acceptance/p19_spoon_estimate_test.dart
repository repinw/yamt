import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_take_sheet.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';

import '../kochmodus_fixtures.dart';
import 'p13_pick_harness.dart';

// P19 (changed 2026-12-25, phone test): on a line in spoons or pieces, one-tap
// "Mit KI schätzen" takes the whole estimated food at once; "Wie viel nimmst
// du?" (K18) never opens.

const _spoon = CookLineConversion(
  amountPerPiece: 15,
  unit: TemplateIngredientUnit.gram,
);
const _clove = CookLineConversion(
  amountPerPiece: 5,
  unit: TemplateIngredientUnit.gram,
);

Finder _ai(PickWindow w) =>
    find.descendant(of: w.sheet, matching: find.text('Mit KI schätzen'));

void main() {
  for (final (text, conversion, answer, typed, reads, instead, grams) in [
    (
      '2 EL Butter',
      _spoon,
      'Austauschen',
      'Margarine',
      '2 EL Margarine',
      'statt Butter',
      30,
    ),
    ('2 EL Butter', _spoon, 'Hab ich', null, '2 EL Butter', null, 30),
    (
      '3 Zehen Knoblauch',
      _clove,
      'Austauschen',
      'Schalotte',
      '3 Zehen Schalotte',
      'statt Knoblauch',
      null,
    ),
    (
      '3 Zehen Knoblauch',
      _clove,
      'Hab ich',
      null,
      '3 Zehen Knoblauch',
      null,
      null,
    ),
  ]) {
    testWidgets('P19: "$text", "$answer"${typed == null ? '' : ' "$typed"'}, '
        '"Mit KI schätzen": the whole estimated food at once, no "Wie viel '
        'nimmst du?"', (tester) async {
      final w = await PickWindow.open(
        tester,
        run: runOf([textLine('l', text, conversion: conversion)]),
      );
      await w.tapCard(answer);
      if (typed != null) await w.type(typed);

      await w.tap(_ai(w));

      expect(find.byType(KochmodusTakeSheet), findsNothing);
      expect(w.sheet, findsNothing);
      final food = w.harness.cook.inventory.items.single;
      final line = await w.line('l');
      expect(line.settlement, isA<LineAssigned>());
      final taken = (line.settlement as LineAssigned).takes.single.amount;
      expect(taken, food.currentAmount, reason: 'the whole estimated food');
      if (grams != null) expect(taken, grams);
      expect(w.flat(w.row('l')), contains(reads));
      if (instead != null) expect(w.textsOf(w.row('l')), contains(instead));
    });
  }
}
