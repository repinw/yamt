import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/core/domain/known_item_icons.dart';
import 'package:yamt/features/inventory/domain/cook_line_food.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';

/// What a recipe keeps the drawn icon of the ingredient line [line] by
/// (#967): its food, so "2 Zwiebel" keeps the icon of "1 Zwiebel".
String recipeLineIconKey(String line) =>
    KnownItemIcons.keyOf(cookLineShownFood(line));

/// Under which [KnownItemIcons] knows the icon that the recipe [recipeId]
/// stores for the food of [line].
String recipeLineIconId(String recipeId, String line) =>
    '$recipeId/${recipeLineIconKey(line)}';

/// The named icon that the ingredient line [line] shows, when the recipe
/// stores [stored] for it; null for the letter. A line put on the shopping
/// list takes it along.
ItemIcon? shownRecipeLineIcon(
  String line,
  ItemIcon? stored,
  KnownItemIcons known,
) {
  var icon = stored?.name != null
      ? stored
      : known.ofName(cookLineShownFood(line));
  // The server's answer is known under the name it was asked with.
  if (icon?.name == null) icon = known.ofName(cookLineAskedFood(line));
  return icon?.name == null ? null : icon;
}

/// The named icons that the lines of [recipes] store, for the icons of the
/// household.
List<KnownItemIcon> recipeKnownIcons(List<PreparedMeal> recipes) => [
  for (final recipe in recipes)
    for (final MapEntry(key: food, value: icon)
        in recipe.recipeLineIcons.entries)
      if (icon.name != null)
        // [food] is a `recipeLineIconKey`, which [recipeLineIconId] ends
        // with.
        (itemId: '${recipe.id}/$food', name: food, icon: icon),
];

/// [recipe] with the [icons] (by [recipeLineIconKey]) of the foods that its
/// ingredient [lines] still name and that have no named icon; null when none
/// changes. Nothing else of the recipe changes.
PreparedMeal? recipeWithLineIcons(
  PreparedMeal recipe,
  List<String> lines,
  Map<String, ItemIconToStore> icons,
) {
  final foods = {for (final line in lines) recipeLineIconKey(line)};
  final added = {
    for (final MapEntry(key: food, value: toStore) in icons.entries)
      if (foods.contains(food) &&
          replacesIcon(recipe.recipeLineIcons[food], toStore.icon))
        food: toStore.icon,
  };
  return added.isEmpty
      ? null
      : recipe.copyWith(recipeLineIcons: {...recipe.recipeLineIcons, ...added});
}
