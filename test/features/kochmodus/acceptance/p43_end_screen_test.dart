import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import '../kochmodus_fixtures.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_harness.dart';
import 'kochen_lines_harness.dart';
import 'recipe_step_acceptance_harness.dart';

// P43 (decided 2026-12-25): a "nicht gewogen" line whose value is unknown (its
// estimate is on its way, failed, or the phone is offline: stored left out and
// in the list of not weighed lines) makes the end screen show "≈" and the note
// of F17; the stored meal gets the known lines' values only, no new field.

const _note = 'Wir konnten die Nährwerte noch nicht schätzen.';

// Changed 2026-12-25 (phone test): Mehl has values, so F17's note gives way to
// one line "<line>: Nährwerte fehlen" for the unknown line.
const _missing = 'Paprikapulver: Nährwerte fehlen';

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
    harness.utensils.utensils = [];
  });

  Future<void> openPortions(WidgetTester tester) async {
    await openLines(
      tester,
      harness,
      lines: const ['2 TL Paprikapulver', '100 g Mehl'],
      foods: const ['Paprikapulver', 'Mehl'],
      settlements: [
        const LineIgnored(),
        assigned({'flour': 100}),
      ],
      stock: [
        stockItem('paprika', 100).copyWith(name: 'Paprikapulver'),
        stockItem(
          'flour',
          1000,
          nutrition: const GlobalFoodNutrition(
            qualityStatus: GlobalFoodNutritionQualityStatus.verified,
            per100Kcal: 300,
            per100Protein: 1,
            per100Carbs: 1,
            per100Fat: 1,
          ),
        ).copyWith(name: 'Mehl'),
      ],
      notWeighed: {'line-0'},
      at: CookRunStep.portion,
      meals: const [
        CookMealDraft(
          potId: 'pan',
          name: 'Eintopf',
          count: 2,
          inPieces: false,
          grossWeight: 1077 + 400,
        ),
      ],
    );
  }

  Future<String> finish(WidgetTester tester) async {
    await openPortions(tester);
    final cookId = (await stored(tester, harness)).cookingId;
    await tester.ensureVisible(find.text('In den Vorrat legen'));
    await harness.idle(tester);
    await tester.tap(find.text('In den Vorrat legen'));
    await harness.idle(tester);
    return cookId;
  }

  testWidgets('P43: the end screen shows "≈" before the values and '
      '"Paprikapulver: Nährwerte fehlen" in place of the note of F17 when a '
      '"nicht gewogen" line has no estimate and another line has values', (
    tester,
  ) async {
    await finish(tester);

    final text = joined(tester, find.byType(Scaffold));
    expect(text, contains(_missing));
    expect(text, isNot(contains(_note)));
    expect(text, matches(RegExp(r'≈ \d+')));
  });

  testWidgets('P43: "Fertig gekocht" names the unknown line the same way, not '
      'with the note of F17', (tester) async {
    await openPortions(tester);

    final text = joined(tester, find.byType(Scaffold));
    expect(text, contains('Fertig gekocht'));
    expect(text, contains(_missing));
    expect(text, isNot(contains(_note)));
  });

  testWidgets('P43: the stored meal gets the known lines only: 100 g Mehl, '
      'nothing for the unknown line, never a 0 that replaces it', (
    tester,
  ) async {
    final cookId = await finish(tester);

    final meal = (await tester.runAsync(
      () => harness.cook.storedMeal('$cookId-pan'),
    ))!;
    expect(meal.totalKcal, closeTo(300, 1));
  });
}
