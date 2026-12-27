import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_line_states.dart';
import 'package:yamt/features/inventory/application/prepared_meal_templates.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/recipe_heaviest_lines.dart';
import 'package:yamt/features/inventory/domain/recipe_line_icon.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';

part 'recipe_picture_ingredients.g.dart';

/// One ingredient of a recipe's picture: its line, the drawn icon the recipe
/// stores for it, and the Vorrat item the cook chose for it.
typedef RecipePictureIngredient = ({
  String line,
  ItemIcon? icon,
  InventoryItem? chosen,
});

/// The ingredients that the picture of the saved recipe [recipeId] shows
/// without an own photo, heaviest first ([heaviestRecipeLines]).
@riverpod
List<RecipePictureIngredient> recipePictureIngredients(
  Ref ref,
  String recipeId,
) {
  final recipe = ref.watch(
    preparedMealTemplatesProvider.select(
      (templates) => templates.value?.firstWhereOrNull((t) => t.id == recipeId),
    ),
  );
  if (recipe == null) {
    return const [];
  }
  final states = ref.watch(recipeLineStatesProvider(recipeId));
  final parser = ref.watch(templateIngredientParserProvider);
  final heaviest = heaviestRecipeLines(
    recipe,
    read: (line) => parser.parseRequirement(
      ingredient: line,
      selectedPortions: 1,
      basePortions: 1,
    ),
  );
  return [
    for (final index in heaviest)
      (
        line: recipe.recipeIngredients[index],
        icon:
            recipe.recipeLineIcons[recipeLineIconKey(
              recipe.recipeIngredients[index],
            )],
        chosen: switch (recipeLineStateAt(
          states,
          cookRecipeLineId(index),
          recipe.recipeIngredients[index],
        )) {
          RecipeLineAssigned(:final item) => item,
          _ => null,
        },
      ),
  ];
}
