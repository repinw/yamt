import 'dart:typed_data';

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yamt/core/data/local_image_asset_ref.dart';
import 'package:yamt/core/data/local_image_store_provider.dart';
import 'package:yamt/core/provider/item_icons.dart';
import 'package:yamt/core/utils/product_image_url.dart';
import 'package:yamt/features/inventory/application/prepared_meal_templates.dart';
import 'package:yamt/features/inventory/domain/cook_line_food.dart';
import 'package:yamt/features/inventory/domain/recipe_heaviest_lines.dart';
import 'package:yamt/features/inventory/domain/recipe_line_icon.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_head.dart';
import 'package:yamt/features/recipes/application/recipe_last_cook_providers.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';

/// The picture of a saved recipe for the head of an eat page: its own photo,
/// else its four heaviest ingredients, heaviest first.
typedef EatRecipePicture = ({
  String? imageUrl,
  Uint8List? imageBytes,
  List<EatFoodPicture> foods,
});

/// The picture of the saved recipe [recipeId], else of the recipe whose last
/// cooking made the meal [mealId]. `null` without such a recipe, and while
/// the recipes or its own photo load.
EatRecipePicture? eatRecipePicture(
  WidgetRef ref, {
  String? recipeId,
  String? mealId,
}) {
  final id =
      recipeId ??
      (mealId == null
          ? null
          : ref
                .watch(recipeLastCooksProvider)
                .value
                ?.firstWhereOrNull(
                  (cook) => cook.meals.any((meal) => meal.mealId == mealId),
                )
                ?.recipeId);
  if (id == null) return null;
  final recipe = ref
      .watch(preparedMealTemplatesProvider)
      .value
      ?.firstWhereOrNull((template) => template.id == id);
  // A Vorlage has no lines and is no recipe.
  if (recipe == null || recipe.recipeIngredients.isEmpty) return null;
  final imageRef = maybeLocalImageAssetRef(recipe.imageAssetId);
  final stored = imageRef == null
      ? null
      : ref.watch(localImageBytesProvider(imageRef));
  if (stored?.isLoading ?? false) return null;
  final bytes = stored?.asData?.value;
  if (bytes != null || normalizeProductImageUrl(recipe.imageUrl) != null) {
    return (
      imageUrl: recipe.imageUrl,
      imageBytes: bytes,
      foods: const <EatFoodPicture>[],
    );
  }
  final icons = ref.watch(itemIconsProvider);
  final parser = ref.watch(templateIngredientParserProvider);
  final heaviest = heaviestRecipeLines(
    recipe,
    read: (line) => parser.parseRequirement(
      ingredient: line,
      selectedPortions: 1,
      basePortions: 1,
    ),
  );
  return (
    imageUrl: null,
    imageBytes: null,
    foods: [
      for (final line in heaviest.map((i) => recipe.recipeIngredients[i]))
        (
          name: cookLineShownFood(line),
          imageUrl: null,
          imageBytes: null,
          icon:
              icons.choiceFor(cookLineShownFood(line)) ??
              shownRecipeLineIcon(
                line,
                recipe.recipeLineIcons[recipeLineIconKey(line)],
                icons,
              )?.name,
        ),
    ],
  );
}
