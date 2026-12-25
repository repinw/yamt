import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/kochmodus/domain/cooking_changes.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import '../../recipes/cook_run_fixtures.dart';
import '../kochmodus_fixtures.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_harness.dart';
import 'kochen_lines_harness.dart';
import 'recipe_step_acceptance_harness.dart';

// P43: a cooking that app 3.11.1 started and that is still running when the
// new app opens it: "Salz" is stored ignored and in `not_weighed` (the old
// "zählt nicht mit"). Opening, the steps, "Alles bereit", finishing and the
// recipe page's list of changes all work, and Salz is not listed as "+Salz".

const _salz = 'Salz';
const _mehl = '100 g Mehl';

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
    harness.utensils.utensils = [];
  });

  Future<void> open(
    WidgetTester tester, {
    CookRunStep? at,
    bool withGuide = true,
    List<CookMealDraft> meals = const [],
  }) => openLines(
    tester,
    harness,
    lines: const [_salz, _mehl],
    foods: const ['Salz', 'Mehl'],
    settlements: [
      const LineIgnored(),
      assigned({'flour': 100}),
    ],
    stock: [
      stockItem('salt', 500).copyWith(name: 'Salz'),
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
    notWeighed: const {'line-0'},
    at: at,
    withGuide: withGuide,
    meals: meals,
  );

  testWidgets('P43: the old cooking opens at its step: Salz says "nicht '
      'gewogen", is no line to weigh, Mehl is as before', (tester) async {
    await open(tester);

    final salt = joined(tester, find.byKey(tileKey('line-0')));
    expect(salt, contains('nicht gewogen'));
    expect(salt, isNot(contains('+')));
    expect(joined(tester, find.byKey(tileKey('line-1'))), contains('Mehl'));
  });

  testWidgets('P43: the old cooking can be finished: the pot goes into the '
      'Vorrat, Salz counts nothing, Mehl counts 300 kcal', (tester) async {
    await open(
      tester,
      withGuide: false,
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
    final cookId = (await stored(tester, harness)).cookingId;

    await tester.ensureVisible(find.text('In den Vorrat legen'));
    await harness.idle(tester);
    await tester.tap(find.text('In den Vorrat legen'));
    await harness.idle(tester);

    final meal = (await tester.runAsync(
      () => harness.cook.storedMeal('$cookId-pan'),
    ))!;
    expect(meal.totalKcal, closeTo(300, 1));
  });

  test('P43: the list of changes of the recipe page does not list Salz as '
      '"+ Salz"', () {
    final run = buildCookRun(
      step: CookRunStep.portion,
      lines: [
        textLine('line-0', _salz, settlement: const LineIgnored()),
        textLine('line-1', _mehl, settlement: assigned({'flour': 100})),
      ],
    ).withNotWeighed('line-0');

    // 3.11.1 started Salz left out by its own rule, not by a mark of the
    // recipe, so the cooking started with it.
    final parts = cookingParts(cookingLines(run));

    expect(parts, isEmpty);
  });
}
