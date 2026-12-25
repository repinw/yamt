// K76 (Look): on "Fertig gekocht" a line whose amount is only suggested says
// "≈" before it.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_portion_line.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';

import '../kochmodus_fixtures.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_lines_harness.dart';

const _rough = CookRoughWeight(amount: 3, unit: TemplateIngredientUnit.gram);

void main() {
  // An ignored "Salz" reads as "nicht gewogen" (P43), so the left-out line
  // is another one.
  for (final (food, notWeighed, says) in [
    ('Salz', true, 'nicht gewogen'),
    ('Petersilie', false, 'weggelassen'),
  ]) {
    testWidgets('K76: $food, "$says": "≈ 3 g $food" on "Fertig gekocht"', (
      tester,
    ) async {
      final harness = await KochmodusCookingHarness.open();
      harness.utensils.utensils = [];
      await openLines(
        tester,
        harness,
        lines: [food],
        foods: [food],
        settlements: const [LineIgnored()],
        stock: const [],
        edits: {
          0: (_) => textLine(
            'line-0',
            food,
            settlement: const LineIgnored(),
            roughWeight: _rough,
          ),
        },
        notWeighed: {if (notWeighed) 'line-0'},
        at: CookRunStep.portion,
        meals: const [
          CookMealDraft(
            potId: 'pan',
            name: 'Eintopf',
            count: 2,
            inPieces: false,
            grossWeight: 1500,
          ),
        ],
      );

      final row = find.byType(KochmodusPortionLine);
      final texts = [
        for (final rich in tester.widgetList<RichText>(
          find.descendant(of: row, matching: find.byType(RichText)),
        ))
          rich.text.toPlainText().replaceAll(RegExp(r'\s+'), ' '),
      ];
      expect(texts, contains('≈ 3 g $food'));
      expect(texts, contains(says));
    });
  }
}
