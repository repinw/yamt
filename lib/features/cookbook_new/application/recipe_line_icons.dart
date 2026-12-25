import 'package:collection/collection.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/domain/known_item_icons.dart';
import 'package:yamt/core/provider/item_icon_sweep.dart';
import 'package:yamt/core/provider/item_icons.dart';
import 'package:yamt/features/cookbook_new/application/recipe_assignment_service.dart';
import 'package:yamt/features/cookbook_new/application/recipe_versions.dart';
import 'package:yamt/features/cookbook_new/application/vorlage_as_recipe.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_version.dart';
import 'package:yamt/features/inventory/application/prepared_meal_templates.dart';
import 'package:yamt/features/inventory/data/'
    'prepared_meal_template_repository.dart';
import 'package:yamt/features/inventory/domain/cook_line_food.dart';
import 'package:yamt/features/inventory/domain/inventory_item_icon.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/recipe_line_icon.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';

part 'recipe_line_icons.g.dart';

/// Gives the ingredient lines of the saved recipe or Vorlage [recipeId] the
/// drawn icon of their food (#967) while a page that shows it watches this,
/// and stores it on the recipe. Only the food of a line goes to the server,
/// without any number ([cookLineAskedFood]).
/// Storing is no change of the cook: nothing else of the recipe changes.
@riverpod
void recipeLineIcons(Ref ref, String recipeId) {
  final templates = ref.watch(preparedMealTemplateRepositoryProvider);
  // A food that only a Fassung names gets its icon onto the recipe too.
  final ofVersions = [
    for (final version
        in ref.watch(recipeVersionsProvider(recipeId)).value ??
            const <RecipeVersion>[])
      ...version.ingredients,
  ];
  List<String> linesOf(PreparedMeal recipe) => [
    ...recipe.assignmentLines,
    ...ofVersions,
  ];
  PreparedMeal? recipe() => ref
      .read(preparedMealTemplatesProvider)
      .value
      ?.firstWhereOrNull((t) => t.id == recipeId);
  sweepItemIcons(
    ref,
    items: preparedMealTemplatesProvider,
    candidates: () => switch (recipe()) {
      final found? => _candidates(
        found,
        linesOf(found),
        ref.read(itemIconsProvider),
      ),
      null => const [],
    },
    // A choice is for the whole food, which may hold a number.
    shownAs: () => {
      for (final line in [if (recipe() case final found?) ...linesOf(found)])
        recipeLineIconKey(line): cookLineShownFood(line),
    },
    store: (icons) async {
      await templates.update(
        recipeId,
        (latest) => recipeWithLineIcons(latest, linesOf(latest), icons),
      );
    },
  );
}

/// One candidate per food the [lines] of [recipe] name.
List<ItemIconCandidate> _candidates(
  PreparedMeal recipe,
  List<String> lines,
  KnownItemIcons known,
) {
  // A line of a Vorlage stands for Vorrat items. Its food never goes to the
  // server when the name of one of them may not.
  final heldBack = {
    if (recipe.recipeIngredients.isEmpty)
      for (final (:line, :food) in vorlageFoods(
        recipe,
        const TemplateIngredientParser(),
      ))
        if (recipe.components.any(
          (component) =>
              food.itemIds.contains(component.inventoryItemId) &&
              !mayAskInventoryItemIcon(component.sourceItemSnapshot),
        ))
          recipeLineIconKey(line),
  };
  return {
    for (final line in lines)
      recipeLineIconKey(line): (
        id: recipeLineIconKey(line),
        // A same-named item is found by the whole food; the server is only
        // asked without its numbers.
        name: known.ofName(cookLineShownFood(line))?.name != null
            ? cookLineShownFood(line)
            : cookLineAskedFood(line),
        icon: recipe.recipeLineIcons[recipeLineIconKey(line)],
        mayAsk: !heldBack.contains(recipeLineIconKey(line)),
      ),
  }.values.toList();
}
