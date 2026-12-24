import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/known_item_icons.dart';
import 'package:yamt/features/calories/domain/combined_calorie_entry.dart';
import 'package:yamt/features/inventory/domain/eat_meal_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_icon.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_head.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_meal_table.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The head of the meal that the hub builds from [foods], such as "Gouda +
/// Bread" with "2 Zutaten · 140 g" and the pictures of the foods.
EatHead eatHubMealHead(
  BuildContext context,
  KnownItemIcons icons, {
  required EatMealNutrition meal,
  required List<InventoryItem> foods,
}) {
  final l10n = AppLocalizations.of(context)!;
  final count = l10n.preparedMealIngredientsCount(foods.length);
  final amounts = eatMealAmounts(l10n, meal);
  return EatHead(
    name: combinedFoodName([for (final food in foods) food.name]),
    facts: eatMealFacts(context, meal),
    caption: amounts.isEmpty ? count : l10n.eatPageHeadLine(count, amounts),
    foods: [
      for (final food in foods)
        (
          name: food.name,
          imageUrl: food.imageUrl,
          imageBytes: null,
          icon: inventoryItemIcon(food, icons),
        ),
    ],
  );
}
