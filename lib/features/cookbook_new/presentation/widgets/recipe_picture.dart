import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/data/local_image_asset_ref.dart';
import 'package:yamt/core/data/local_image_store_provider.dart';
import 'package:yamt/core/utils/product_image_url.dart';
import 'package:yamt/core/widgets/app_image_placeholder.dart';
import 'package:yamt/core/widgets/product_image_collage.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_picture_ingredients.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cookbook_meal_picture.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'recipe_line_picture.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/presentation/widgets/prepared_meals/'
    'prepared_meal_cover.dart';

/// The picture of a saved recipe, the same wherever it shows: its own photo,
/// else its four heaviest ingredients, heaviest top left, else the first
/// letter of its name. A Vorlage is no recipe and shows its meal picture.
/// It fills the bounded space its parent gives it.
class RecipePicture extends ConsumerWidget {
  /// Creates the picture of [recipe].
  const new({
    required this.recipe,
    this.fillsFrame = false,
    this.isUnderName = false,
    super.key,
  });

  /// The saved recipe or Vorlage.
  final PreparedMeal recipe;

  /// Whether the picture fills a frame that has its own corners and hairline,
  /// such as a card: then it has no round corners and no hairline of its own.
  final bool fillsFrame;

  /// Whether the recipe's name stands on the picture, so a broken image link
  /// shows no letter behind it.
  final bool isUnderName;

  /// Whether the picture of [recipe] is made of its ingredients: it has
  /// lines and shows neither a photo of its own nor one of its link. Not yet
  /// while its own photo loads.
  static bool showsIngredients(WidgetRef ref, PreparedMeal recipe) {
    if (recipe.recipeIngredients.isEmpty ||
        normalizeProductImageUrl(recipe.imageUrl) != null) {
      return false;
    }
    final stored = _storedPhoto(ref, recipe);
    return !(stored?.isLoading ?? false) && stored?.asData?.value == null;
  }

  /// Whether the picture of [recipe], which has no lines, is its icon or
  /// letter: it has no photo, no link, and no picture of a food.
  static bool showsOnlyLetter(PreparedMeal recipe) =>
      recipe.recipeIngredients.isEmpty &&
      recipe.imageAssetId == null &&
      normalizeProductImageUrl(recipe.imageUrl) == null &&
      productCollageImageUrls([
        for (final component in recipe.components) component.imageUrl,
      ]).isEmpty;

  static AsyncValue<Uint8List?>? _storedPhoto(
    WidgetRef ref,
    PreparedMeal recipe,
  ) {
    final imageRef = maybeLocalImageAssetRef(recipe.imageAssetId);
    return imageRef == null
        ? null
        : ref.watch(localImageBytesProvider(imageRef));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (recipe.recipeIngredients.isEmpty) {
      return CookbookMealPicture(meal: recipe, fillsFrame: fillsFrame);
    }
    final stored = _storedPhoto(ref, recipe);
    final bytes = stored?.asData?.value;
    if (bytes != null || normalizeProductImageUrl(recipe.imageUrl) != null) {
      return PreparedMealCover(
        label: recipe.name,
        imageBytes: bytes,
        imageUrl: recipe.imageUrl,
        size: double.infinity,
        showsInitial: !isUnderName,
        borderRadius: fillsFrame
            ? BorderRadius.zero
            : BorderRadius.circular(AppRadius.md),
      );
    }
    return AppImageSurface(
      fillsFrame: fillsFrame,
      // No ingredients flash up before the own photo while it loads.
      child: stored?.isLoading ?? false
          ? const SizedBox.expand()
          : _Ingredients(recipe: recipe),
    );
  }
}

/// The ingredients in a square of two by two; with fewer than four, a row
/// that is not full stands centered.
class _Ingredients extends ConsumerWidget {
  const new({required this.recipe});

  final PreparedMeal recipe;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ingredients = ref.watch(recipePictureIngredientsProvider(recipe.id));
    if (ingredients.isEmpty) {
      return AppImagePlaceholder(name: recipe.name, surface: false);
    }
    return Center(
      // As wide and high as the shorter side of the picture.
      child: AspectRatio(
        aspectRatio: 1,
        child: FractionallySizedBox(
          widthFactor: AppGraphit.recipePictureIngredientsShare,
          heightFactor: AppGraphit.recipePictureIngredientsShare,
          child: LayoutBuilder(
            builder: (context, constraints) => Wrap(
              alignment: WrapAlignment.center,
              runAlignment: WrapAlignment.center,
              children: [
                for (final ingredient in ingredients)
                  RecipeLinePicture(
                    line: ingredient.line,
                    icon: ingredient.icon,
                    chosen: ingredient.chosen,
                    size: constraints.maxWidth / 2,
                    surface: false,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
