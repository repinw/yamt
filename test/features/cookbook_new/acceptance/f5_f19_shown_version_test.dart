// F5 and F19: choosing a Fassung shows it and changes nothing, and a Fassung
// that someone else deletes or changes shows as it is now. Through the
// provider of the shown recipe and the controller, no widgets.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_version.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_controller.dart';

import 'shown_harness.dart';
import 'shown_page.dart';

void main() {
  final original = originalRecipe();

  Future<ShownApp> open({
    bool both = true,
    List<RecipeVersion> more = const [],
  }) => ShownApp.open(
    versions: [hackVersion(), if (both) reisVersion(), ...more],
  );

  Future<ShownRecipe?> shown(ShownApp app) =>
      loaded(app.container, shownRecipeProvider(recipeId));

  List<String> idsOf(AsyncValue<List<RecipeVersion>> versions) => [
    for (final version in versions.value!) version.id,
  ];

  test('F5: with nothing chosen the page shows the Original', () async {
    final app = await open();
    final page = (await shown(app))!;
    expect(page.recipe.recipeIngredients, originalLines);
    expect(page.recipe.totalPortions, 4);
    expect(page.version, isNull);
    expect(page.versionId, isNull);
    expect(page.saved.recipeIngredients, originalLines);
  });

  test('F5: a Fassung with fewer lines shows its lines, steps, portions '
      'and name', () async {
    final app = await open();
    controllerOf(app).showVersion('v-hack');
    final page = (await shown(app))!;
    expect(page.recipe.recipeIngredients, hackLines);
    expect(page.recipe.recipeInstructions, hackSteps);
    expect(page.recipe.totalPortions, 4);
    expect(page.version?.id, 'v-hack');
    expect(page.versionId, 'v-hack');
    expect(page.saved.recipeIngredients, originalLines);
    expect(page.recipe.name, original.name);
  });

  test('F5: a Fassung with more lines takes its portions, and the view '
      'shows them', () async {
    final app = await open();
    controllerOf(app).showVersion('v-reis');
    final view = (await loaded(
      app.container,
      recipeViewProvider(recipeId, 'de'),
    ))!;
    expect([for (final line in view.lines) line.ingredient], reisLines);
    expect(view.portions, 6);
    expect(view.basePortions, 6);
    expect(view.saved.recipeIngredients, originalLines);
    expect(view.saved.totalPortions, 4);
  });

  test('F5: "Original" again after a Fassung', () async {
    final app = await open();
    controllerOf(app)
      ..showVersion('v-hack')
      ..showVersion(null);
    final page = (await shown(app))!;
    expect(page.recipe.recipeIngredients, originalLines);
    expect(page.version, isNull);
    expect(draftOf(app).versionId, isNull);
  });

  test('F5: choosing sets the Fassung of the draft and drops the chosen '
      'portions', () async {
    final app = await open();
    controllerOf(app).setPortions(8);
    expect(draftOf(app).portions, 8);
    controllerOf(app).showVersion('v-reis');
    expect(draftOf(app).versionId, 'v-reis');
    expect(draftOf(app).portions, isNull);
    final view = (await loaded(
      app.container,
      recipeViewProvider(recipeId, 'de'),
    ))!;
    expect(view.portions, 6);

    controllerOf(app).setPortions(3);
    controllerOf(app).showVersion(null);
    expect(draftOf(app).portions, isNull);
    final again = (await loaded(
      app.container,
      recipeViewProvider(recipeId, 'de'),
    ))!;
    expect(again.portions, 4);
  });

  test('F5: choosing changes nothing, writes nothing, and asks the AI for '
      'nothing', () async {
    final app = await open();
    final rawBefore = await app.store.raw();
    final recipesBefore = app.templates.templates;
    for (final id in ['v-hack', 'v-reis', null, 'v-hack']) {
      controllerOf(app).showVersion(id);
      await shown(app);
    }
    await app.settle();

    expect(app.templates.templates, recipesBefore);
    expect(app.templates.templates.single, original);
    expect(app.templates.writeCount, 0);
    expectSameRaw(await app.store.raw(), rawBefore);
    expect((await app.store.raw()).keys, rawBefore.keys);
    expect(app.estimates.calls, 0);
    expect(app.assignments.calls, 0);
  });

  test('F19: the shown Fassung is loading, not the Original, until its '
      'versions are loaded', () async {
    final app = await open();
    controllerOf(app).showVersion('v-hack');
    final states = collect(app.container, shownRecipeProvider(recipeId));
    await app.settle();
    states.close();

    expect(states.data, isNotEmpty);
    for (final page in states.data) {
      expect(page?.recipe.recipeIngredients, hackLines);
    }
  });

  test('F19: another member deletes the shown Fassung: the page shows the '
      'Original', () async {
    final app = await open();
    controllerOf(app).showVersion('v-hack');
    expect((await shown(app))!.version?.id, 'v-hack');

    await app.versions.delete(['v-hack']);
    await app.settle();

    final page = (await shown(app))!;
    expect(page.recipe.recipeIngredients, originalLines);
    expect(page.recipe.totalPortions, 4);
    expect(page.version, isNull);
    expect(page.versionId, isNull);
    expect(page.saved, original);
  });

  test('F19: the versions are live: a deleted one leaves, a saved one comes, '
      'oldest first', () async {
    final app = await open(
      both: false,
      more: [
        fassung(
          'v-alt',
          lines: hackLines,
          values: hackValues,
          createdAt: versionNow.subtract(const Duration(days: 3)),
        ),
        // Another recipe's Fassung is not in the list.
        fassung('v-other', lines: hackLines, values: hackValues, of: 'other'),
      ],
    );
    final versions = collect(app.container, recipeVersionsProvider(recipeId));
    await app.settle();
    expect(idsOf(versions.states.last), ['v-alt', 'v-hack']);

    await app.versions.save(
      reisVersion(
        id: 'v-neu',
        createdAt: versionNow.add(const Duration(days: 1)),
      ),
    );
    await app.settle();
    expect(idsOf(versions.states.last), ['v-alt', 'v-hack', 'v-neu']);

    await app.versions.delete(['v-hack']);
    await app.settle();
    expect(idsOf(versions.states.last), ['v-alt', 'v-neu']);
  });

  test('F19: another member saves a Fassung: the shown one stays', () async {
    final app = await open(both: false);
    controllerOf(app).showVersion('v-hack');
    expect((await shown(app))!.versionId, 'v-hack');

    await app.versions.save(reisVersion());
    await app.settle();

    final page = (await shown(app))!;
    expect(page.versionId, 'v-hack');
    expect(page.recipe.recipeIngredients, hackLines);
  });

  test('F19: another member changes the shown Fassung: the page shows its '
      'new lines and portions', () async {
    final app = await open(both: false);
    controllerOf(app).showVersion('v-hack');
    expect((await shown(app))!.recipe.recipeIngredients, hackLines);

    final changed = fassung(
      'v-hack',
      lines: ['400 g Hähnchenhack', ...hackLines.skip(1)],
      portions: 2,
      values: hackValues,
    );
    await app.versions.save(changed);
    await app.settle();

    final page = (await shown(app))!;
    expect(page.recipe.recipeIngredients.first, '400 g Hähnchenhack');
    expect(page.recipe.totalPortions, 2);
    expect(page.saved, original);
  });
}
