// Items for the tests of "Icon ändern" (see icon_choice_harness.dart).
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';

import '../../../helpers/item_icon_finders.dart';

const photoUrl = 'https://example.test/photo.jpg';

/// An entry of the shopping list. [photo] gives it a product photo, [icon] a
/// stored icon, [isPrivate] puts it on the private list.
ShoppingListItem shoppingEntry(
  String name, {
  String? id,
  String? icon,
  bool photo = false,
  bool isPrivate = false,
}) => ShoppingListItem(
  id: id ?? name,
  name: name,
  normalizedName: name.trim().toLowerCase(),
  normalizedBrand: '',
  quantity: 1,
  estimatedUnitPrice: 0,
  isPrivate: isPrivate,
  icon: icon == null ? null : ItemIcon(name: icon, generation: 1),
  stock: photo ? (itemId: 'stock-$name', imageUrl: photoUrl) : null,
);

/// A Vorrat item without a picture, with [icon] stored if given.
InventoryItem vorratItem(
  String name, {
  String? id,
  String? icon,
  bool photo = false,
  bool aiEstimated = false,
}) {
  final item = InventoryItem.create(
    id: id ?? 'v-$name',
    name: name,
    entryDate: DateTime.utc(2026, 11),
    storeName: 'Laden',
    quantity: 1,
    imageUrl: photo ? photoUrl : null,
    aiEstimated: aiEstimated,
  );
  return icon == null ? item : withStoredIcon(item, icon);
}

/// A recipe whose only line is "2 EL [food]".
PreparedMeal recipeOf(
  String food, {
  String id = 'r1',
  String amount = '2 EL',
}) => PreparedMeal(
  id: id,
  name: 'Salat',
  totalPortions: 2,
  remainingPortions: 0,
  totalKcal: 0,
  totalProtein: 0,
  totalCarbs: 0,
  totalFat: 0,
  createdAt: DateTime.utc(2026, 12),
  updatedAt: DateTime.utc(2026, 12),
  components: const [],
  recipeIngredients: ['$amount $food'],
);

/// An eaten diary entry of today.
CalorieEntry diaryEntry(String name, {String id = 'd1'}) {
  final at = DateTime(2026, 12, 22, 12);
  return CalorieEntry.create(
    id: id,
    userId: 'user-1',
    name: name,
    mealType: MealType.lunch,
    consumedAmount: 100,
    consumedUnit: ConsumedUnit.grams,
    per100Kcal: 800,
    per100Protein: 0,
    per100Carbs: 0,
    per100Fat: 90,
    loggedAt: at,
    createdAt: at,
    updatedAt: at,
  );
}
