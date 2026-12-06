import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_shelf.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The shown name of [shelf].
String shoppingShelfLabel(AppLocalizations l10n, ShoppingShelf shelf) =>
    switch (shelf) {
      ShoppingShelf.produce => l10n.shoppingShelfProduce,
      ShoppingShelf.bakery => l10n.shoppingShelfBakery,
      ShoppingShelf.meatFish => l10n.shoppingShelfMeatFish,
      ShoppingShelf.chilled => l10n.shoppingShelfChilled,
      ShoppingShelf.frozen => l10n.shoppingShelfFrozen,
      ShoppingShelf.pantry => l10n.shoppingShelfPantry,
      ShoppingShelf.drinks => l10n.shoppingShelfDrinks,
      ShoppingShelf.sweets => l10n.shoppingShelfSweets,
      ShoppingShelf.drugstore => l10n.shoppingShelfDrugstore,
      ShoppingShelf.household => l10n.shoppingShelfHousehold,
      ShoppingShelf.other => l10n.shoppingShelfOther,
    };

/// The Material icon that draws [icon].
IconData shoppingItemIconData(ShoppingItemIcon icon) => switch (icon) {
  ShoppingItemIcon.fruit => Icons.yard_rounded,
  ShoppingItemIcon.vegetable => Icons.eco_rounded,
  ShoppingItemIcon.herb => Icons.grass_rounded,
  ShoppingItemIcon.bread => Icons.bakery_dining_rounded,
  ShoppingItemIcon.pastry => Icons.breakfast_dining_rounded,
  ShoppingItemIcon.cake => Icons.cake_rounded,
  ShoppingItemIcon.meat => Icons.kebab_dining_rounded,
  ShoppingItemIcon.fish => Icons.set_meal_rounded,
  ShoppingItemIcon.milk => Icons.local_drink_rounded,
  ShoppingItemIcon.egg => Icons.egg_rounded,
  ShoppingItemIcon.dairy => Icons.egg_alt_rounded,
  ShoppingItemIcon.frozen => Icons.ac_unit_rounded,
  ShoppingItemIcon.iceCream => Icons.icecream_rounded,
  ShoppingItemIcon.pizza => Icons.local_pizza_rounded,
  ShoppingItemIcon.pasta => Icons.ramen_dining_rounded,
  ShoppingItemIcon.grain => Icons.rice_bowl_rounded,
  ShoppingItemIcon.can => Icons.kitchen_rounded,
  ShoppingItemIcon.spice => Icons.soup_kitchen_rounded,
  ShoppingItemIcon.coffee => Icons.coffee_rounded,
  ShoppingItemIcon.tea => Icons.emoji_food_beverage_rounded,
  ShoppingItemIcon.water => Icons.water_drop_rounded,
  ShoppingItemIcon.juice => Icons.local_cafe_rounded,
  ShoppingItemIcon.beer => Icons.sports_bar_rounded,
  ShoppingItemIcon.wine => Icons.wine_bar_rounded,
  ShoppingItemIcon.sweets => Icons.cookie_rounded,
  ShoppingItemIcon.snack => Icons.fastfood_rounded,
  ShoppingItemIcon.care => Icons.spa_rounded,
  ShoppingItemIcon.medicine => Icons.medication_rounded,
  ShoppingItemIcon.baby => Icons.child_care_rounded,
  ShoppingItemIcon.cleaning => Icons.cleaning_services_rounded,
  ShoppingItemIcon.laundry => Icons.local_laundry_service_rounded,
  ShoppingItemIcon.pet => Icons.pets_rounded,
  ShoppingItemIcon.flower => Icons.local_florist_rounded,
  ShoppingItemIcon.other => Icons.sell_rounded,
};
