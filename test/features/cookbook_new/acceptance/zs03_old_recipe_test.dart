// ZS3: an old recipe, estimated without values per line, is estimated once
// more when its page opens, and keeps its old number until then.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_estimates_controller.dart';
import 'package:yamt/features/recipes/application/recipe_last_cook_providers.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

import 'shown_harness.dart';
import 'shown_page.dart';
import 'zs_fixtures.dart';

void main() {
  final old = panRecipe(hasLines: false);

  test('ZS3: the start of the app asks for no old recipe', () async {
    final app = await ShownApp.open(recipes: [old], keepDraft: false);
    app.container.listen(recipeEstimatesControllerProvider, (_, _) {});
    await app.settle();
    expect(app.estimates.calls, 0);
  });

  test('ZS3: opening the page shows the old number at once, asks once, and '
      'then shows the new one', () async {
    final app = await ShownApp.open(recipes: [old], keepDraft: false);
    app.estimates.hold();
    final page = await openPage(app);

    expect(page.waits, isFalse, reason: 'no "Nährwerte werden geschätzt …"');
    expect((await shownPortion(app))!.facts.kcal, 675);
    await app.settle();
    expect(app.estimates.calls, 1);
    expect(app.estimates.asked.single.lines, panLines);

    app.estimates.release();
    await app.settle();
    expect(app.templates.templates.single.recipeEstimate!.lines, isNotNull);
    expect((await shownPortion(app))!.facts.kcal, isNot(675));
    await page.close();
    await openPage(app);
    await app.settle();
    expect(app.estimates.calls, 1);
  });

  for (final (name, failure) in [
    ('no connection', Exception('offline')),
    ('an answer that is not used', const FormatException('cut')),
  ]) {
    test('ZS3: $name keeps the old number and is not asked again before the '
        'next start', () async {
      final app = await ShownApp.open(recipes: [old], keepDraft: false);
      app.estimates.failure = failure;
      final page = await openPage(app);
      await app.settle();
      expect(app.estimates.calls, 1);
      expect((await shownPortion(app))!.facts.kcal, 675);
      await page.close();

      app.estimates.failure = null;
      final again = await openPage(app);
      await app.settle();
      expect(app.estimates.calls, 1);
      expect(again.waits, isFalse);
      expect((await shownPortion(app))!.facts.kcal, 675);
    });
  }

  test('ZS3: another Fassung without line values is asked for once', () async {
    final app = await ShownApp.open(
      versions: [fassung('v-hand', lines: hackLines, kcalPerPortion: 300)],
      keepDraft: false,
    );
    final page = await openPage(app, versionId: 'v-hand');
    expect(page.waits, isFalse);
    await app.settle();
    expect(app.estimates.asked.single.lines, hackLines);
    final kept = (await app.versions.watchAll().first).single;
    expect(
      kept.applyTo(app.templates.templates.single).recipeEstimate!.lines,
      isNotNull,
    );
  });

  test(
    'ZS3: a cooked Fassung keeps its values and is asked for once',
    () async {
      final cook = RecipeLastCook(
        recipeId: recipeId,
        versionId: 'v-hand',
        cookedAt: DateTime.utc(2026, 12, 22),
        cookingId: 'c1',
        runPortions: 4,
        meals: [RecipeLastCookMeal(mealId: 'm1', portions: 4, inPieces: false)],
        total: const NutritionFacts(
          kcal: 1404,
          fat: 88,
          carbs: 68,
          protein: 88,
        ),
        lines: const [],
      );
      final app = await ShownApp.open(
        versions: [fassung('v-hand', lines: hackLines, kcalPerPortion: 300)],
        keepDraft: false,
        extraOverrides: [
          recipeLastCooksProvider.overrideWith((ref) => Stream.value([cook])),
        ],
      );
      final page = await openPage(app, versionId: 'v-hand');
      expect(page.waits, isFalse);
      await app.settle();
      expect(app.estimates.calls, 1);
      expect((await shownPortion(app))!.facts.kcal, 351);
    },
  );

  test('ZS3: an estimate with line values is not asked for', () async {
    final app = await ShownApp.open(recipes: [panRecipe()], keepDraft: false);
    await openPage(app);
    await app.settle();
    expect(app.estimates.calls, 0);
  });
}
