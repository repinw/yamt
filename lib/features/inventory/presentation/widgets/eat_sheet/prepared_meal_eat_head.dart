import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yamt/core/constants/hero_tags.dart';
import 'package:yamt/core/data/local_image_asset_ref.dart';
import 'package:yamt/core/data/local_image_store_provider.dart';
import 'package:yamt/core/provider/item_icons.dart';
import 'package:yamt/core/widgets/nutrition_facts_rows.dart';
import 'package:yamt/features/inventory/presentation/controllers/prepared_meal_eat_sheet_state.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_head.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_meal_ingredients_box.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_recipe_picture.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/prepared_meal_eat_sheet_texts.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The head of the eat page of the cooked meal that [state] shows, with its
/// [facts], its picture and what is left of it. The meal of a recipe's last
/// cooking without a photo of its own shows the recipe picture.
EatHead preparedMealEatHead(
  WidgetRef ref, {
  required AppLocalizations l10n,
  required PreparedMealEatSheetState state,
  required bool isInPot,
  required List<NutritionFactsRow> facts,
}) {
  final meal = state.calculator.meal;
  final icons = ref.watch(itemIconsProvider);
  final imageRef = maybeLocalImageAssetRef(meal.imageAssetId);
  final recipe = meal.imageUrl == null && meal.imageAssetId == null
      ? eatRecipePicture(ref, mealId: meal.id)
      : null;
  return EatHead(
    name: meal.name,
    facts: facts,
    caption: isInPot
        ? l10n.inventoryMealInPot
        : meal.hasPendingRecipeIngredients
        ? l10n.cookedOpenRows(meal.pendingRecipeIngredients.length)
        : state.stockLine(l10n),
    imageUrl: recipe == null ? meal.imageUrl : recipe.imageUrl,
    imageBytes: recipe != null
        ? recipe.imageBytes
        : imageRef == null
        ? null
        : ref.watch(localImageBytesProvider(imageRef)).asData?.value,
    foods:
        recipe?.foods ??
        [
          for (final component in meal.components)
            eatMealIngredient(l10n, icons, component).food,
        ],
    heroTag: HeroTags.preparedMealImage(meal.id),
  );
}
