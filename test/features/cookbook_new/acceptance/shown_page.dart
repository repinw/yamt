// What a recipe page does when it opens and closes (#1028, step 3), through
// the names the builder adds. Everything that needs a new name stands here
// and in the tests; shown_harness.dart needs none.
//
// Assumed entries, to be settled with the builder (see the report):
// - the shown recipe: `shownRecipeProvider(recipeId)` of a `ShownRecipe`, in
//   presentation/controllers/shown_recipe.dart;
// - the page asks for a missing estimate with
//   `RecipeController.estimateIfMissing(ShownRecipe)`;
// - the page reads whether it waits with
//   `RecipeDraft.waitsForEstimate(ShownRecipe)`.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_controller.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_planned_nutrition.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/shown_recipe.dart';
import 'package:yamt/features/cookbook_new/presentation/models/recipe_draft.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/application/prepared_meal_templates.dart';
import 'package:yamt/features/recipes/application/cook_run_providers.dart';

import 'shown_harness.dart';

export 'package:yamt/features/cookbook_new/application/recipe_versions.dart';
export 'package:yamt/features/cookbook_new/presentation/controllers/shown_recipe.dart';

RecipeController controllerOf(ShownApp app) =>
    app.container.read(recipeControllerProvider(recipeId).notifier);

RecipeDraft draftOf(ShownApp app) =>
    app.container.read(recipeControllerProvider(recipeId));

/// An open recipe page: it watches the draft and the shown recipe.
class OpenPage {
  new _(this._draft, this._shown);

  final ProviderSubscription<RecipeDraft> _draft;
  final ProviderSubscription<AsyncValue<ShownRecipe?>> _shown;

  RecipeDraft get draft => _draft.read();

  ShownRecipe? get shown => _shown.read().value;

  /// Whether the page waits for the estimate of what it shows.
  bool get waits => draft.waitsForEstimate(shown!);

  /// Closes the page and lets what only it kept alive go.
  Future<void> close() async {
    _draft.close();
    _shown.close();
    await Future<void>.delayed(const Duration(milliseconds: 50));
  }
}

/// Opens the recipe page, with the Fassung [versionId] chosen when given, and
/// lets it ask for the estimate that the shown Fassung lacks.
Future<OpenPage> openPage(ShownApp app, {String? versionId}) async {
  final container = app.container;
  final draft = container.listen(recipeControllerProvider(recipeId), (_, _) {});
  final shown = container.listen(shownRecipeProvider(recipeId), (_, _) {});
  if (versionId != null) {
    controllerOf(app).showVersion(versionId);
  }
  final value = await loaded(container, shownRecipeProvider(recipeId));
  if (value != null) {
    controllerOf(app).estimateIfMissing(value);
  }
  return OpenPage._(draft, shown);
}

/// One portion of what the page shows, once everything it reads is loaded.
Future<({NutritionFacts facts, bool estimated, int openLines})?> shownPortion(
  ShownApp app,
) async {
  final container = app.container;
  final subscription = container.listen(
    shownRecipePortionProvider(recipeId),
    (_, _) {},
  );
  try {
    await loaded(container, shownRecipeProvider(recipeId));
    await container.read(recipeCookRunProvider(recipeId).future);
    await container.read(inventoryItemsProvider.future);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    return subscription.read();
  } finally {
    subscription.close();
  }
}

/// One portion as the Kochbuch card reads it, once everything is loaded.
Future<RecipePortion?> cardPortion(ShownApp app) async {
  final container = app.container;
  final subscription = container.listen(
    recipePortionProvider(recipeId),
    (_, _) {},
  );
  try {
    await container.read(preparedMealTemplatesProvider.future);
    await container.read(recipeCookRunProvider(recipeId).future);
    await container.read(inventoryItemsProvider.future);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    return subscription.read();
  } finally {
    subscription.close();
  }
}
