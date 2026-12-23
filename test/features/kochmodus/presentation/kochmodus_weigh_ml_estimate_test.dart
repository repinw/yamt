import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/recipe_estimate.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_weigh_sheet.dart';

import '../acceptance/recipe_step_acceptance_harness.dart';
import 'kochmodus_cooking_harness.dart';
import 'kochmodus_page_harness.dart';

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  Future<String> weighLine2(
    WidgetTester tester,
    RecipeLineWeightUnit unit,
    int amount,
  ) async {
    final recipe = assignedRecipe(lineWeights: const {}).copyWith(
      recipeLineWeights: {
        '1 Dose Thunfisch': RecipeLineWeight(
          amount: amount,
          unit: unit,
          source: RecipeLineWeightSource.ai,
        ),
      },
    );
    addRecipe(harness, recipe);
    await harness.stock(tester, noodleStock());
    final run = guideRun(recipe, 1);
    await harness.store(tester, run);
    await harness.pumpRun(tester, run.id, locale: const Locale('de'));

    await tester.tap(find.byKey(tileKey('line-2')));
    await harness.idle(tester);

    final text = plain(joined(tester, find.byType(KochmodusWeighSheet)))
        .replaceAll(RegExp(r'\s+'), ' ');
    await tester.pumpWidget(const SizedBox.shrink());
    return text;
  }

  testWidgets('"Wiegen" of a line with a recipe estimate in ml reads '
      '"≈ 400 ml", not grams', (tester) async {
    final text = await weighLine2(tester, RecipeLineWeightUnit.milliliter, 400);

    // K41: the second line says the estimate in the tile's unit.
    expect(
      text,
      contains('Wiegen ist freiwillig. Sonst rechnen wir mit ≈ 400 ml.'),
    );
    expect(text, isNot(contains('Etwa 400 g')));
  });

  testWidgets('"Wiegen" of a line with a recipe estimate in grams reads '
      '"≈ 150 g" (K41)', (tester) async {
    final text = await weighLine2(tester, RecipeLineWeightUnit.gram, 150);

    expect(
      text,
      contains('Wiegen ist freiwillig. Sonst rechnen wir mit ≈ 150 g.'),
    );
    expect(text, isNot(contains('Etwa')));
  });
}
