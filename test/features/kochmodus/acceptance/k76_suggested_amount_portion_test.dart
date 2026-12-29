// K76 (Look): on "Fertig gekocht" a line whose amount is only suggested says
// "≈" before it.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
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
  for (final (food, notWeighed) in [('Salz', true), ('Petersilie', false)]) {
    testWidgets(
      'K76: $food, not weighed $notWeighed: "≈ 3 g $food" on "Fertig gekocht"',
      (tester) async {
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

        String? text(String part) => tester
            .widget<Text>(find.byKey(Key('ingredient_${part}_portion-line-0')))
            .data
            ?.replaceAll(RegExp(r'\s+'), ' ');
        expect(text('amount'), '≈ 3 g');
        expect(text('name'), food);
      },
    );
  }
}
