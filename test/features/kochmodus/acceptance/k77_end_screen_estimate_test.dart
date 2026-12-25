// K77 (Look): the end screen says "≈" before the kcal of a portion while the
// values are estimated, as "Fertig gekocht" does.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import '../kochmodus_fixtures.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_lines_harness.dart';
import 'recipe_step_acceptance_harness.dart';

const _nutrition = GlobalFoodNutrition(
  qualityStatus: GlobalFoodNutritionQualityStatus.verified,
  per100Kcal: 800,
  per100Protein: 1,
  per100Carbs: 1,
  per100Fat: 80,
);

void main() {
  // "2 EL Öl" from a bottle kept in grams is only guessed, "200 g Öl" is
  // exact. With 40 g in the Vorrat the cooking uses the bottle up.
  for (final (text, inStock, estimated) in [
    ('2 EL Öl', 500, true),
    ('2 EL Öl', 40, true),
    ('200 g Öl', 500, false),
  ]) {
    testWidgets('K77: "$text" of $inStock g: the end screen says '
        '${estimated ? '"je ≈ … kcal"' : '"je … kcal" without "≈"'}', (
      tester,
    ) async {
      final harness = await KochmodusCookingHarness.open();
      harness.utensils.utensils = [];
      await openLines(
        tester,
        harness,
        lines: [text],
        foods: const ['Öl'],
        settlements: [
          assigned({'oil': 40}),
        ],
        stock: [
          stockItem('oil', inStock, nutrition: _nutrition).copyWith(name: 'Öl'),
        ],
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
      await tester.ensureVisible(find.text('In den Vorrat legen'));
      await harness.idle(tester);
      await tester.tap(find.text('In den Vorrat legen'));
      await harness.idle(tester);

      final screen = joined(tester, find.byType(Scaffold));
      expect(screen, contains('2 Portionen'));
      expect(
        screen,
        matches(RegExp(estimated ? r'je ≈\s[\d.]+' : r'je\s[\d.]+')),
      );
    });
  }
}
