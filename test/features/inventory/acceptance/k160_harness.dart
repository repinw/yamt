import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/application/prepared_meal_mutation_models.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_rules.dart';

import 'acceptance_harness.dart';
import 'eat_dock_handles.dart' show norm;
import 'k159_harness.dart';
import 'meal_edit_harness.dart';

// The kitchen of K160: "Reis" (350 kcal per 100 g) 80 g and "Butter" (740
// kcal per 100 g) 90 g, 1 portion, 946 kcal. "Milch" has 64 kcal per 100 ml.

/// The Vorrat before the meal is combined.
List<InventoryItem> k160Vorrat() => [
  k159Food('reis', 'Reis', 350),
  k159Food('butter', 'Butter', 740),
  k159Food('milch', 'Milch', 64, unit: InventoryAmountUnit.milliliter),
  k159Food('kaese', 'Käse', 300),
];

/// The meal "Reisbutter" as "In den Vorrat" leaves it: 170 g, never weighed.
/// [weighed] gives it its weight another way (K24).
Future<MealEditApp> pumpK160Meal(
  WidgetTester tester, {
  int portions = 1,
  PreparedMeal Function(PreparedMeal meal)? weighed,
}) => pumpCombinedMealOf(
  tester,
  vorrat: k160Vorrat(),
  inputs: const [
    PreparedMealItemInput(itemId: 'reis', usedAmount: 80),
    PreparedMealItemInput(itemId: 'butter', usedAmount: 90),
  ],
  startWeight: 170,
  portions: portions,
  weighed: weighed,
);

/// A meal of 4 portions, 1000 kcal ("Reis" 200 g with 300 kcal per 100 g,
/// "Butter" 50 g with 800 kcal per 100 g), weighed at 800 g at "Gekocht",
/// changed by [state] (portions eaten, a weighing of the food left).
Future<MealEditApp> pumpK160Eaten(
  WidgetTester tester, {
  required PreparedMeal Function(PreparedMeal meal) state,
  int portions = 4,
  int? startWeight = 800,
}) => pumpCombinedMealOf(
  tester,
  vorrat: [k159Food('reis', 'Reis', 300), k159Food('butter', 'Butter', 800)],
  inputs: const [
    PreparedMealItemInput(itemId: 'reis', usedAmount: 200),
    PreparedMealItemInput(itemId: 'butter', usedAmount: 50),
  ],
  startWeight: startWeight,
  portions: portions,
  weighed: state,
);

/// The meal after "Gewicht ändern" to [grams] (the whole meal, 1 portion).
PreparedMeal weighedAt(PreparedMeal meal, int grams) =>
    meal.withWeightLeft(grams, 1, acceptanceNow);

/// The energy of the amount column, such as "798 kcal".
String eatenKcal(WidgetTester tester) {
  final row = theTable(tester).rows
      .firstWhere((row) => row.label.toLowerCase().contains('brennwert'));
  // The app writes thousands with a dot: "1.074 kcal".
  return norm(row.eaten).replaceAll('.', '');
}

/// Expects the table that is on screen: header, energy, energy per 100 g
/// (null: no column "Je 100 g").
void expectTable(
  WidgetTester tester, {
  required String header,
  required String kcal,
  required String? per100,
  String reason = 'the editor',
}) {
  expect(tableHeader(tester), header, reason: '$reason: header');
  expect(eatenKcal(tester), contains(kcal), reason: '$reason: kcal');
  if (per100 == null) {
    expect(theTable(tester).per100Header, isNull, reason: '$reason: no column');
  } else {
    expect(per100Kcal(tester), contains(per100), reason: '$reason: Je 100 g');
  }
}

/// What the table on screen says, to compare two screens: the editor's
/// header ("Portion 200 g") and the eat page's ("1 Portion · 200 g") differ
/// in words, so the grams, the kcal and "Je 100 g" are compared.
({String grams, String kcal, String per100}) tableNow(WidgetTester tester) => (
  grams: RegExp(r'(\d+(?:,\d+)?) g').firstMatch(tableHeader(tester))!.group(1)!,
  kcal: eatenKcal(tester),
  per100: per100Kcal(tester),
);

/// Sets [grams] of "Butter" (row 1) in the editor.
Future<void> butterIn(WidgetTester tester, int grams) =>
    butterTo(tester, grams);

/// Adds 200 ml "Milch" in the editor as the third row.
Future<void> addMilk(WidgetTester tester) async {
  await addFoodsInEditor(tester, ['milch']);
  await openAmountField(tester, 2, name: 'Milch');
  await typeAmount(tester, 2, '200');
  await closeRow(tester, 2, name: 'Milch');
}

/// The meal with one "Ei" in Stück as a third food (the editor offers only g
/// and ml to add, K156).
Future<MealEditApp> pumpK160EggMeal(
  WidgetTester tester, {
  PreparedMeal Function(PreparedMeal meal)? weighed,
}) => pumpCombinedMealOf(
  tester,
  vorrat: [
    ...k160Vorrat(),
    pack('ei', 0, name: 'Ei').copyWith(
      amountUnit: InventoryAmountUnit.piece,
      amountScale: inventoryPieceAmountScale,
      initialAmount: 10 * inventoryPieceAmountScale,
      currentAmount: 10 * inventoryPieceAmountScale,
      weight: '10 Stk',
    ),
  ],
  inputs: const [
    PreparedMealItemInput(itemId: 'reis', usedAmount: 80),
    PreparedMealItemInput(itemId: 'butter', usedAmount: 90),
    PreparedMealItemInput(itemId: 'ei', usedAmount: inventoryPieceAmountScale),
  ],
  startWeight: null,
  weighed: weighed,
);
