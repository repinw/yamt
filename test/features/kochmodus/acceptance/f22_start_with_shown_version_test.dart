import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/recipe_estimate.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';

import '../../recipes/cook_run_fixtures.dart';
import 'acceptance_harness.dart';
import 'version_cooking_harness.dart';

// F22: "Vorbereiten" starts the cooking with the Fassung the page shows. The
// target carries only the id of the Fassung (`versionId`); the kochmodus
// reads the Fassung itself. The Original is the target without an id.
const _original = KochmodusTarget.recipe(recipeId: versionCookingRecipeId);
const _hack = KochmodusTarget.recipe(
  recipeId: versionCookingRecipeId,
  versionId: 'v-hack',
);

void main() {
  late VersionCookingHarness household;

  setUp(() async {
    household = await VersionCookingHarness.open();
    await household.save(
      cookVersion(
        id: 'v-hack',
        ignored: const ['200 g Reis'],
        lineWeights: const {
          'Basilikum': RecipeLineWeight(
            amount: 5,
            unit: RecipeLineWeightUnit.gram,
            source: RecipeLineWeightSource.user,
          ),
        },
        ingredients: const ['500 g Hähnchenhack', '200 g Reis', 'Basilikum'],
        originals: const [null, '200 g Reis', null],
      ),
    );
  });

  test('F22: a Fassung: the cooking has its lines, steps, portions, and '
      'remembers it by its id', () async {
    await household.openPage(_hack);

    final run = household.view(_hack)!.run;
    expect(run.lines.map((line) => line.text), [
      '500 g Hähnchenhack',
      '200 g Reis',
      'Basilikum',
    ]);
    expect(run.steps, ['Hack anbraten', 'Reis kochen']);
    expect(run.basePortions, 2);
    expect(run.portions, 2);
    expect(run.versionId, 'v-hack');
  });

  test('F22: a Fassung: lines it leaves out start ignored, the others open, '
      'and the Vorrat chooses nothing', () async {
    await household.openPage(_hack);

    final run = household.view(_hack)!.run;
    expect(run.lineOf('line-0')!.settlement, const LineOpen());
    expect(run.lineOf('line-1')!.settlement, const LineIgnored());
    expect(run.reservations, isEmpty);
  });

  test('F22: a Fassung: the cooking remembers the Original line of each '
      'line, null for an added line, and takes the line weights', () async {
    await household.openPage(_hack);

    final run = household.view(_hack)!.run;
    expect(run.originals, {
      'line-0': null,
      'line-1': '200 g Reis',
      'line-2': null,
    });
    expect(run.lineOf('line-2')!.roughWeight, isNotNull);
  });

  test('F22: a Fassung at 6 portions: the cooking keeps its base portions '
      'and cooks 6', () async {
    const at6 = KochmodusTarget.recipe(
      recipeId: versionCookingRecipeId,
      portions: 6,
      versionId: 'v-hack',
    );

    await household.openPage(at6);

    final run = household.view(at6)!.run;
    expect(run.basePortions, 2);
    expect(run.portions, 6);
    expect(run.versionId, 'v-hack');
  });

  test(
    'F22: "Original": the Original lines, no Fassung, no originals',
    () async {
      await household.openPage(_original);

      final run = household.view(_original)!.run;
      expect(run.lines.map((line) => line.text), ['200 g Reis', 'Salz']);
      expect(run.steps, ['Kochen']);
      expect(run.basePortions, 4);
      expect(run.versionId, isNull);
      expect(run.originals, isEmpty);
    },
  );

  test('F22: a stored cooking wins: another Fassung id continues it '
      'unchanged', () async {
    await seedRun(household.cook, buildCookRun(portions: 6), generation: 'g1');

    await household.openPage(_hack);

    final view = household.view(_hack)!;
    expect(view.saved, isTrue);
    expect(view.run.portions, 6);
    expect(view.run.versionId, isNull);
    expect(
      view.run.lines.map((line) => line.text),
      isNot(contains('500 g Hähnchenhack')),
    );
  });

  test('F22: a Fassung id that is gone: the Original is cooked, without a '
      'Fassung', () async {
    const gone = KochmodusTarget.recipe(
      recipeId: versionCookingRecipeId,
      versionId: 'v-gone',
    );

    await household.openPage(gone);

    final run = household.view(gone)!.run;
    expect(run.lines.map((line) => line.text), ['200 g Reis', 'Salz']);
    expect(run.versionId, isNull);
  });

  test('F22: a Fassung of another recipe: the Original is cooked, without a '
      'Fassung', () async {
    await household.save(cookVersion(id: 'v-other', recipeId: 'chili'));
    const other = KochmodusTarget.recipe(
      recipeId: versionCookingRecipeId,
      versionId: 'v-other',
    );

    await household.openPage(other);

    final run = household.view(other)!.run;
    expect(run.lines.map((line) => line.text), ['200 g Reis', 'Salz']);
    expect(run.versionId, isNull);
  });

  test('F22: the Fassung changed or deleted after the start leaves the '
      'cooking unchanged, and the recipe is not written', () async {
    final before = List.of(household.cook.templates.templates);
    final controller = await household.openPage(_hack);
    await controller.change((run) => run.copyWith(portions: 3));
    await household.settle();

    await household.versions.delete(['v-hack']);
    await household.settle();

    final stored = (await household.cook.runs.load('recipe-t1'))!;
    expect(stored.lines.map((line) => line.text), [
      '500 g Hähnchenhack',
      '200 g Reis',
      'Basilikum',
    ]);
    expect(stored.versionId, 'v-hack');
    expect(stored.portions, 3);
    expect(household.cook.templates.templates, before);
  });
}
