// Z3: the AI is asked once per recipe and once per Fassung. A recipe and its
// own Fassung that have their estimate and step assignment are never asked
// again, however often the page opens or the app starts.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/cookbook_new/application/recipe_assignment_service.dart';
import 'package:yamt/features/cookbook_new/application/recipe_estimate_service.dart';

import 'version_harness.dart';

void main() {
  final recipe = originalRecipe();

  Future<void> askEverything(VersionApp app, String versionId) async {
    final estimates = app.container.read(recipeEstimateServiceProvider);
    final assignments = app.container.read(recipeAssignmentServiceProvider);
    for (final id in [null, versionId]) {
      await estimates.estimate(recipe.id, versionId: id);
      await assignments.assign(recipe.id, versionId: id);
      estimates.estimateInBackground(recipe.id, versionId: id);
    }
    await app.settle();
  }

  test('Z3: opening the page, switching, cooking, and opening the app again '
      'ask nothing for the recipe or the Fassung', () async {
    final first = await VersionApp.open(recipes: [recipe]);
    final own = await first.service.saveNew(
      recipe: recipe,
      content: contentOf(
        recipe,
        editLines(recipe, amount: {3: ('2 Zwiebeln', 2)}),
      ),
      name: 'Mit Hähnchenhack',
    );
    await first.settle();
    await askEverything(first, own.id);
    expect(first.estimates.calls, 0);
    expect(first.assignments.calls, 0);

    // The app starts again on the same data.
    final again = await VersionApp.open(recipes: [recipe], store: first.store);
    await askEverything(again, own.id);

    expect(again.estimates.calls, 0);
    expect(again.assignments.calls, 0);
  });

  test(
    'Z3: a Fassung that the AI was asked for once is not asked again',
    () async {
      final app = await VersionApp.open(recipes: [recipe]);
      final own = await app.service.saveNew(
        recipe: recipe,
        content: contentOf(
          recipe,
          editLines(recipe, swap: {1: '800 g Chinakohl'}),
        ),
        name: 'Mit Chinakohl',
      );
      await app.settle();
      expect(app.estimates.calls, 1);
      expect(app.assignments.calls, 1);

      await askEverything(app, own.id);

      expect(app.estimates.calls, 1);
      expect(app.assignments.calls, 1);
    },
  );
}
