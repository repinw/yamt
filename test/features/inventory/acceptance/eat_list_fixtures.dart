// The foods of the ingredient list (K133, K134, K135): "Chili sin Carne" with
// Kidneybohnen 240 g (252 kcal, 1,2 g Fett, 36 g Kohlenhydrate, 19 g Eiweiß),
// Mais 140 g, Tomaten, gehackt 400 g and Zwiebel 90 g. The totals of the
// foods are those of the criterion; the rest is made up.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show SizedBox;
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_entry_bundle_component.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_component.dart';

import '../../../helpers/item_icon_finders.dart';
import 'acceptance_harness.dart' show acceptanceNow;
import 'eat_dock_harness.dart' show stockFood;

/// One food of the meal: its id, name, the grams used and the totals of
/// those grams.
typedef ListFood = ({
  String id,
  String name,
  int grams,
  double kcal,
  double fat,
  double carbs,
  double protein,
  String? photo,
  String? icon,
});

/// The four foods of the criterion. "Mais" has a photo, "Tomaten, gehackt"
/// and "Zwiebel" a drawn icon, "Kidneybohnen" neither (K133).
const allFoods = <ListFood>[
  (
    id: 'bohnen',
    name: 'Kidneybohnen',
    grams: 240,
    kcal: 252,
    fat: 1.2,
    carbs: 36,
    protein: 19,
    photo: null,
    icon: null,
  ),
  (
    id: 'mais',
    name: 'Mais',
    grams: 140,
    kcal: 113,
    fat: 1.5,
    carbs: 24,
    protein: 4,
    photo: 'https://example.invalid/mais.jpg',
    icon: null,
  ),
  (
    id: 'tomaten',
    name: 'Tomaten, gehackt',
    grams: 400,
    kcal: 80,
    fat: 0.8,
    carbs: 14,
    protein: 5,
    photo: null,
    icon: 'tomate',
  ),
  (
    id: 'zwiebel',
    name: 'Zwiebel',
    grams: 90,
    kcal: 25,
    fat: 0.2,
    carbs: 4.4,
    protein: 1,
    photo: null,
    icon: 'zwiebel',
  ),
  (
    id: 'paprika',
    name: 'Paprika',
    grams: 120,
    kcal: 36,
    fat: 0.4,
    carbs: 7,
    protein: 1.2,
    photo: null,
    icon: 'paprika',
  ),
];

/// The four foods of the criterion.
final List<ListFood> listFoods = allFoods.take(4).toList();

/// The Vorrat item behind [food].
InventoryItem listItem(ListFood food) {
  final item = stockFood(food.name, id: food.id, left: 1000, initial: 1000)
      .copyWith(
        imageUrl: food.photo,
        nutrition: GlobalFoodNutrition(
          qualityStatus: GlobalFoodNutritionQualityStatus.verified,
          per100Kcal: food.kcal * 100 / food.grams,
          per100Fat: food.fat * 100 / food.grams,
          per100Carbs: food.carbs * 100 / food.grams,
          per100Protein: food.protein * 100 / food.grams,
        ),
      );
  return food.icon == null ? item : withStoredIcon(item, food.icon);
}

/// The component of the cooked meal for [food].
PreparedMealComponent listComponent(ListFood food) => PreparedMealComponent(
  inventoryItemId: food.id,
  name: food.name,
  brand: null,
  imageUrl: food.photo,
  usedAmount: food.grams,
  usedUnit: InventoryAmountUnit.gram,
  totalKcal: food.kcal,
  totalProtein: food.protein,
  totalCarbs: food.carbs,
  totalFat: food.fat,
  sourceItemSnapshot: listItem(food),
);

/// "Chili sin Carne" of the first [count] foods, [portions] of 3 left.
PreparedMeal chiliOf({int count = 4, num portions = 3}) {
  final foods = allFoods.take(count).toList();
  double sum(double Function(ListFood) of) =>
      foods.fold(0, (total, food) => total + of(food));
  return PreparedMeal(
    id: 'chili',
    name: 'Chili sin Carne',
    totalPortions: 3,
    remainingPortions: portions,
    totalKcal: sum((food) => food.kcal),
    totalProtein: sum((food) => food.protein),
    totalCarbs: sum((food) => food.carbs),
    totalFat: sum((food) => food.fat),
    createdAt: acceptanceNow,
    updatedAt: acceptanceNow,
    components: [for (final food in foods) listComponent(food)],
    finalNetWeight: 1140,
  );
}

/// The same foods as the parts of a diary entry.
List<CalorieEntryBundleComponent> listParts({int count = 4}) => [
  for (final food in allFoods.take(count))
    CalorieEntryBundleComponent(
      name: food.name,
      amountLabel: '${food.grams} g',
      totalKcal: food.kcal,
      totalProtein: food.protein,
      totalCarbs: food.carbs,
      totalFat: food.fat,
      imageUrl: food.photo,
      icon: food.icon == null
          ? null
          : ItemIcon(name: food.icon!, generation: 1),
      sourceInventoryItemId: food.id,
    ),
];

/// A diary entry or plan of [portions] portions of the meal at [at].
CalorieEntry chiliEntry({
  int count = 4,
  num portions = 1,
  required DateTime at,
  String id = 'entry-1',
}) {
  final meal = chiliOf(count: count);
  return CalorieEntry.bundle(
    id: id,
    userId: 'user-1',
    name: 'Chili sin Carne',
    mealType: MealType.lunch,
    totalKcal: meal.totalKcal,
    totalProtein: meal.totalProtein,
    totalCarbs: meal.totalCarbs,
    totalFat: meal.totalFat,
    bundleSourcePreparedMealId: 'chili',
    bundleConsumedPortions: portions,
    bundleTotalPortions: 3,
    bundleComponents: listParts(count: count),
    loggedAt: at,
    createdAt: at,
    updatedAt: at,
  );
}

/// The picture of a food is cached on disk; the cache wants a folder. Call it
/// before a page with a photo opens. The image cache also schedules a clean-up
/// of 10 s after a picture loads, which the teardown lets run out.
void mockImageCache(WidgetTester tester) {
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'),
        (_) async => Directory.systemTemp.path,
      );
  addTearDown(
    () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          null,
        ),
  );
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 11));
  });
}
