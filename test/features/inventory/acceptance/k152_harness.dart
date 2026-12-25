// Shared setup of the acceptance tests of K152 (every value of a cooked
// meal reaches the diary) and diary AM8 / M31. The tests read what the user
// sees: the table of the eat page and the table of the entry page. They never
// name a stored field.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_entry_label_section.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_component.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_label_table.dart';

import '../../diary/acceptance/am_harness.dart' show openEntry;
import 'acceptance_harness.dart';
import 'eat_dock_handles.dart';
import 'eat_dock_harness.dart' show openMealPage;

/// A food of the criteria's table: [grams] of it were used, values per 100 g
/// ("null" = the food does not list it).
PreparedMealComponent _ingredient({
  required String id,
  required String name,
  required int grams,
  required double kcal,
  required double fat,
  required double carbs,
  required double protein,
  double? saturatedFat,
  double? sugar,
  double? fiber,
  double? salt,
}) {
  final item = InventoryItem.create(
    id: id,
    name: name,
    entryDate: DateTime.utc(2026, 11),
    storeName: 'Aldi',
    quantity: 1,
    weight: '500 g',
    initialAmount: 500,
    currentAmount: 0,
    amountUnit: InventoryAmountUnit.gram,
    nutrition: GlobalFoodNutrition(
      qualityStatus: GlobalFoodNutritionQualityStatus.verified,
      per100Kcal: kcal,
      per100Fat: fat,
      per100SaturatedFat: saturatedFat,
      per100Carbs: carbs,
      per100Sugar: sugar,
      per100Fiber: fiber,
      per100Protein: protein,
      per100Salt: salt,
    ),
  );
  final factor = grams / 100;
  return PreparedMealComponent(
    inventoryItemId: id,
    name: name,
    brand: null,
    imageUrl: null,
    usedAmount: grams,
    usedUnit: InventoryAmountUnit.gram,
    totalKcal: kcal * factor,
    totalProtein: protein * factor,
    totalCarbs: carbs * factor,
    totalFat: fat * factor,
    sourceItemSnapshot: item,
  );
}

/// "Skyr mit Hafer" of the K152 table: 2 portions of 150 g; Skyr Natur 200 g
/// (no Ballaststoffe, no mehrfach ungesättigte Fettsäuren) and Haferflocken
/// 100 g (Ballaststoffe 10 g per 100 g, no mehrfach ungesättigte).
PreparedMeal skyrMitHafer() => PreparedMeal(
  id: 'skyr-hafer',
  name: 'Skyr mit Hafer',
  totalPortions: 2,
  remainingPortions: 2,
  totalKcal: 496,
  totalProtein: 35,
  totalCarbs: 67,
  totalFat: 7.4,
  createdAt: acceptanceNow,
  updatedAt: acceptanceNow,
  finalNetWeight: 300,
  components: [
    _ingredient(
      id: 'skyr',
      name: 'Skyr Natur',
      grams: 200,
      kcal: 63,
      fat: 0.2,
      saturatedFat: 0.1,
      carbs: 4,
      sugar: 4,
      protein: 11,
      salt: 0.1,
    ),
    _ingredient(
      id: 'hafer',
      name: 'Haferflocken',
      grams: 100,
      kcal: 370,
      fat: 7,
      saturatedFat: 1.2,
      carbs: 59,
      sugar: 1,
      fiber: 10,
      protein: 13,
      salt: 0,
    ),
  ],
);

/// The rows of the nutrition table, by their German label.
const rowLabels = [
  'Brennwert',
  'Fett',
  'davon gesättigte Fettsäuren',
  'davon mehrfach ungesättigte Fettsäuren',
  'Kohlenhydrate',
  'davon Zucker',
  'Ballaststoffe',
  'Eiweiß',
  'Salz',
];

/// The eaten value of every row of [rowLabels] in the first table of [type]
/// on the page ("mind. 5 g", "3,7 g", for the energy row "1.038 kJ 248 kcal");
/// a row the table does not have is null.
///
/// The table lays a row out in one line or in two (label above value), so
/// the value of a row is the right-most text between the middle of the gap
/// to the row above and the middle of the gap to the row below.
Map<String, String?> eatenValues(
  WidgetTester tester, [
  Type type = EatLabelTable,
]) {
  final table = find.byType(type).first;
  final texts = find.descendant(of: table, matching: find.byType(Text));
  final all = [for (var i = 0; i < texts.evaluate().length; i++) texts.at(i)];
  final labels = <String, double>{};
  for (final text in all) {
    final plain = plainOf(tester.widget<Text>(text));
    if (rowLabels.contains(plain)) {
      labels[plain] = tester.getCenter(text).dy;
    }
  }
  final centers = labels.values.toList()..sort();
  final result = <String, String?>{};
  for (final label in rowLabels) {
    final center = labels[label];
    if (center == null) {
      result[label] = null;
      continue;
    }
    final index = centers.indexOf(center);
    final from = index == 0 ? center - 30 : (centers[index - 1] + center) / 2;
    final to = index == centers.length - 1
        ? center + 40
        : (center + centers[index + 1]) / 2;
    String? best;
    var bestLeft = -1.0;
    for (final text in all) {
      final plain = plainOf(tester.widget<Text>(text));
      final y = tester.getCenter(text).dy;
      final left = tester.getTopLeft(text).dx;
      if (rowLabels.contains(plain) || y < from || y >= to) continue;
      if (left > bestLeft) {
        bestLeft = left;
        best = plain;
      }
    }
    result[label] = best;
  }
  return result;
}

/// What the eat page of [skyrMitHafer] showed and what it saved.
typedef MealEaten = ({Map<String, String?> page, CalorieEntry entry});

/// How much to eat on the page.
enum MealAmount {
  /// 1 "Portion (150 g)".
  onePortion,

  /// 2 "Portion (150 g)".
  twoPortions,

  /// "Gramm", 60.
  sixtyGrams,
}

/// Opens the eat page of [skyrMitHafer], sets [amount], reads its table,
/// taps "Ins Tagebuch" and returns both the table and the saved entry.
Future<MealEaten> eatSkyrMitHafer(
  WidgetTester tester,
  MealAmount amount,
) async {
  final world = await openMealPage(tester, skyrMitHafer());
  switch (amount) {
    case MealAmount.onePortion:
      break;
    case MealAmount.twoPortions:
      await typeNumber(tester, '2');
    case MealAmount.sixtyGrams:
      await openPortionList(tester);
      await pickPortion(tester, 'Gramm');
      await typeNumber(tester, '60');
  }
  await closeKeyboardIfOpen(tester);
  final page = eatenValues(tester);
  final button = find.byKey(eatDockMainButtonKey);
  await tester.ensureVisible(button);
  await tester.tap(button);
  await settle(tester);
  expect(world.diary.entries, hasLength(1), reason: 'one entry is saved');
  return (page: page, entry: world.diary.entries.single);
}

/// Closes the keyboard when it is open.
Future<void> closeKeyboardIfOpen(WidgetTester tester) async {
  if (keyboardOpen(tester)) {
    await closeKeyboard(tester);
  }
}

/// The eaten values of the K152 table, by row label, for 1 "Portion (150 g)".
/// The energy value is the end of the text of its row ("1.038 kJ 248 kcal").
const onePortion = {
  'Brennwert': '248 kcal',
  'Fett': '3,7 g',
  'davon gesättigte Fettsäuren': '0,7 g',
  'Kohlenhydrate': '33,5 g',
  'davon Zucker': '4,5 g',
  'Ballaststoffe': 'mind. 5 g',
  'Eiweiß': '17,5 g',
  'Salz': '0,1 g',
};

/// The same for 2 "Portion (150 g)".
const twoPortions = {
  'Brennwert': '496 kcal',
  'Fett': '7,4 g',
  'davon gesättigte Fettsäuren': '1,4 g',
  'Kohlenhydrate': '67 g',
  'davon Zucker': '9 g',
  'Ballaststoffe': 'mind. 10 g',
  'Eiweiß': '35 g',
  'Salz': '0,2 g',
};

/// The same for "Gramm", 60.
const sixtyGrams = {
  'Brennwert': '99 kcal',
  'Fett': '1,5 g',
  'davon gesättigte Fettsäuren': '0,3 g',
  'Kohlenhydrate': '13,4 g',
  'davon Zucker': '1,8 g',
  'Ballaststoffe': 'mind. 2 g',
  'Eiweiß': '7 g',
  'Salz': '0 g',
};

/// [table] (from [eatenValues]) shows every row of [expected] with its
/// value, and no row of "davon mehrfach ungesättigte Fettsäuren": no
/// ingredient lists it.
void expectTable(
  Map<String, String?> table,
  Map<String, String> expected,
  String where,
) {
  for (final row in expected.entries) {
    final shown = table[row.key];
    final ok = row.key == 'Brennwert'
        ? (shown ?? '').endsWith(row.value)
        : shown == row.value;
    expect(
      ok,
      isTrue,
      reason: '$where: "${row.key}" shows "${row.value}", not "$shown"',
    );
  }
  expect(
    table['davon mehrfach ungesättigte Fettsäuren'],
    isNull,
    reason: '$where: no ingredient lists it, so no row',
  );
}

/// Opens the entry page of [entry], which the page reads as id "entry-1" of
/// "user-1", and returns the eaten values of its table.
Future<Map<String, String?>> entryPageValues(
  WidgetTester tester,
  CalorieEntry entry, {
  List<PreparedMeal> meals = const [],
}) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await openEntry(
    tester,
    entry.copyWith(id: 'entry-1', userId: 'user-1'),
    meals: meals.isEmpty ? [skyrMitHafer()] : meals,
  );
  return eatenValues(tester, DiaryEntryLabelSection);
}
