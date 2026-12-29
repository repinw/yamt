import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/known_item_icons.dart';
import 'package:yamt/core/provider/item_icons.dart';
import 'package:yamt/core/utils/decimal_mark.dart';
import 'package:yamt/core/widgets/ingredients/app_ingredient.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_entry_bundle_component.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_head.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_ingredient.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_ingredient_list.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The picture of the logged [food].
EatFoodPicture _foodPicture(
  KnownItemIcons icons,
  CalorieEntryBundleComponent food,
) => eatFoodPicture(
  food.name,
  imageUrl: food.imageUrl,
  icon: icons.shownIcon(
    food.name,
    food.icon ??
        switch (food.sourceInventoryItemId) {
          final itemId? => icons.ofItem(itemId),
          null => null,
        },
  ),
);

/// The pictures of the foods of the bundle [entry].
List<EatFoodPicture> diaryBundlePictures(
  KnownItemIcons icons,
  CalorieEntry entry,
) => [for (final food in entry.bundleComponents) _foodPicture(icons, food)];

/// The rows of list A for the foods of the bundle [entry], with the amounts
/// as they were logged, in the language [localeName].
List<AppIngredient> diaryBundleIngredients(
  KnownItemIcons icons,
  CalorieEntry entry,
  String localeName,
) {
  final foods = entry.bundleComponents;
  final ids = eatRowIds([
    for (final food in foods) food.sourceInventoryItemId ?? food.name,
  ]);
  return [
    for (final (index, food) in foods.indexed)
      AppIngredient(
        id: ids[index],
        name: food.name,
        picture: eatIngredientPicture(_foodPicture(icons, food)),
        amount: localizeDecimalMark(food.amountLabel, localeName),
        kcal: food.totalKcal,
        fat: food.totalFat,
        carbs: food.totalCarbs,
        protein: food.totalProtein,
      ),
  ];
}

/// The list "Zutaten" of a diary entry or plan of several foods.
class DiaryEntryIngredients extends ConsumerWidget {
  /// Creates the list for the bundle [entry].
  const new({required this.entry, super.key});

  /// The entry, with the totals of the entered amount.
  final CalorieEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) => EatIngredientList(
    ingredients: diaryBundleIngredients(
      ref.watch(itemIconsProvider),
      entry,
      AppLocalizations.of(context)!.localeName,
    ),
  );
}
