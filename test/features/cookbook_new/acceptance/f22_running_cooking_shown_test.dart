// F22 (and F19, F23): while a cooking runs, the recipe page shows the lines,
// steps, and base portions the cooking started with, whatever happens to the
// recipe or its Fassung meanwhile. Through the providers of the page.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_version.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_controller.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';

import 'shown_harness.dart';
import 'shown_page.dart';

void main() {
  final original = originalRecipe();

  Future<ShownRecipe?> shown(ShownApp app) =>
      loaded(app.container, shownRecipeProvider(recipeId));

  CookRun hackRun({int portions = 6}) => runOf(
    hackLines,
    versionId: 'v-hack',
    steps: hackSteps,
    portions: portions,
  );

  test('F22: a cooking of a Fassung shows the lines, steps, and base '
      'portions it started with, and the run', () async {
    final run = hackRun();
    final app = await ShownApp.open(
      versions: [hackVersion(), reisVersion()],
      runs: [run],
    );
    // The page had another Fassung chosen before the cooking began.
    controllerOf(app).showVersion('v-reis');

    final page = (await shown(app))!;
    expect(page.recipe.recipeIngredients, hackLines);
    expect(page.recipe.recipeInstructions, hackSteps);
    expect(page.recipe.totalPortions, 4);
    expect(page.versionId, 'v-hack');
    expect(page.version?.id, 'v-hack');
    expect(page.run, run);
    expect(page.saved, original);
  });

  test('F22: the lines of the cooking are the shown ones in the view, at '
      "the cooking's portions", () async {
    final app = await ShownApp.open(
      versions: [hackVersion()],
      runs: [hackRun()],
    );
    final view = (await loaded(
      app.container,
      recipeViewProvider(recipeId, 'de'),
    ))!;
    expect([for (final line in view.lines) line.ingredient], hackLines);
    expect(view.portions, 6);
    expect(view.basePortions, 4);
    expect(view.saved, original);
  });

  test('F22/F19: the Fassung deleted meanwhile: the cooking goes on with '
      'its lines, and its id stays', () async {
    final app = await ShownApp.open(
      versions: [hackVersion(), reisVersion()],
      runs: [hackRun()],
    );
    expect((await shown(app))!.version?.id, 'v-hack');

    await app.versions.delete(['v-hack']);
    await app.settle();

    final page = (await shown(app))!;
    expect(page.recipe.recipeIngredients, hackLines);
    expect(page.recipe.recipeInstructions, hackSteps);
    expect(page.recipe.totalPortions, 4);
    expect(page.versionId, 'v-hack');
    expect(page.version, isNull);
    expect(page.saved, original);
  });

  test('F22/F19: the Fassung changed meanwhile: the cooking keeps its lines '
      'and base portions', () async {
    final app = await ShownApp.open(
      versions: [hackVersion()],
      runs: [hackRun()],
    );
    await shown(app);

    await app.versions.save(
      fassung(
        'v-hack',
        lines: ['300 g Tofu', ...hackLines.skip(2)],
        portions: 2,
        values: const [300.0, 80.0, 40.0],
      ),
    );
    await app.settle();

    final page = (await shown(app))!;
    expect(page.recipe.recipeIngredients, hackLines);
    expect(page.recipe.totalPortions, 4);
    expect(page.versionId, 'v-hack');
  });

  test(
    'F22: the Original edited meanwhile (by app 3.11.1): the cooking '
    'keeps the lines it started with, saved is the edited Original',
    () async {
      final app = await ShownApp.open(runs: [runOf(originalLines)]);
      final edited = original.copyWith(
        recipeIngredients: ['600 g Rinderhack', ...originalLines.skip(1)],
        totalPortions: 2,
        remainingPortions: 2,
      );
      await app.templates.save(edited);
      await app.settle();

      final page = (await shown(app))!;
      expect(page.recipe.recipeIngredients, originalLines);
      expect(page.recipe.recipeInstructions, originalSteps);
      expect(page.recipe.totalPortions, 4);
      expect(page.versionId, isNull);
      expect(page.version, isNull);
      expect(page.saved, edited);
    },
  );

  test("F22: a cooking without a Fassung is as today: the Original's lines, "
      'also when a Fassung is chosen on the page', () async {
    final app = await ShownApp.open(
      versions: [hackVersion()],
      runs: [runOf(originalLines)],
    );
    controllerOf(app).showVersion('v-hack');

    final page = (await shown(app))!;
    expect(page.recipe.recipeIngredients, originalLines);
    expect(page.versionId, isNull);
    expect(page.version, isNull);
    expect(page.run?.versionId, isNull);
  });

  test('F23: a cooking as app 3.11.1 stored it, without the new fields, is a '
      'cooking of the Original', () async {
    final stored = CookRun.fromJson(runOf(originalLines).toJson());
    expect(stored.versionId, isNull);
    expect(stored.swaps, isEmpty);
    expect(stored.originals, isEmpty);
    final app = await ShownApp.open(versions: [hackVersion()], runs: [stored]);

    final page = (await shown(app))!;
    expect(page.recipe.recipeIngredients, originalLines);
    expect(page.recipe.recipeInstructions, originalSteps);
    expect(page.versionId, isNull);
    expect(page.run, stored);
  });

  test('F22: lines the cooking added stay out of the shown recipe', () async {
    final app = await ShownApp.open(
      runs: [
        runOf(originalLines, extra: [addedLine('line-added-1', '1 Ei')]),
      ],
    );
    final page = (await shown(app))!;
    expect(page.recipe.recipeIngredients, originalLines);
  });

  test('F22: without a cooking there is no run, and the chosen Fassung '
      'shows', () async {
    final app = await ShownApp.open(versions: [hackVersion()]);
    controllerOf(app).showVersion('v-hack');
    final page = (await shown(app))!;
    expect(page.run, isNull);
    expect(page.recipe.recipeIngredients, hackLines);
  });

  test('F22: the page of a recipe that is gone shows nothing', () async {
    final app = await ShownApp.open(recipes: const []);
    expect(await shown(app), isNull);
  });

  test("F22: the Original's stored recipe and the versions are unchanged "
      'after all of it', () async {
    final app = await ShownApp.open(
      versions: [hackVersion()],
      runs: [hackRun()],
    );
    final before = await app.store.raw();
    await shown(app);
    controllerOf(app).showVersion('v-hack');
    await shown(app);
    await app.settle();

    expect(app.templates.templates.single, original);
    expect(app.templates.writeCount, 0);
    expectSameRaw(await app.store.raw(), before);
    expect(app.estimates.calls, 0);
    expect(await app.versions.readAll(), isA<List<RecipeVersion>>());
  });
}
