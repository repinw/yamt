import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/inventory/application/prepared_meal_from_items.dart';
import 'package:yamt/features/inventory/application/prepared_meal_mutation_models.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/presentation/models/inventory_list_entry.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_label_table.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_meal_portions_row.dart';
import 'package:yamt/features/inventory/presentation/widgets/inventory_list/'
    'inventory_entry_row.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/look_text_checks.dart';
import 'acceptance_harness.dart';
import 'eat_dock_handles.dart';
import 'meal_edit_harness.dart';

// The kitchen of K159: "Reis" 80 g, "Butter" 60 g and "Zwiebel" 100 g,
// combined and put in the Vorrat with "In den Vorrat" (1 portion), never
// weighed. With "Butter" at 90 g the meal has 986 kcal (0,8 * 400 + 0,9 * 700
// + 36), so it counts 365 kcal per 100 g over 270 g and 411 over 240 g.

InventoryItem k159Food(
  String id,
  String name,
  int kcal, {
  int stock = 1000,
  InventoryAmountUnit unit = InventoryAmountUnit.gram,
}) => InventoryItem.create(
  id: id,
  name: name,
  entryDate: DateTime.utc(2026, 11),
  storeName: 'Aldi',
  quantity: 1,
  weight: '1000 g',
  initialAmount: 1000,
  currentAmount: stock,
  amountUnit: unit,
  nutrition: GlobalFoodNutrition(
    qualityStatus: GlobalFoodNutritionQualityStatus.verified,
    per100Kcal: kcal.toDouble(),
    per100Fat: 1,
    per100Carbs: 1,
    per100Protein: 1,
  ),
);

/// The Vorrat before the meal is combined.
List<InventoryItem> k159Vorrat() => [
  k159Food('reis', 'Reis', 400),
  k159Food('butter', 'Butter', 700),
  k159Food('zwiebel', 'Zwiebel', 36),
  k159Food('kaese', 'Käse', 300),
  k159Food('milch', 'Milch', 50, unit: InventoryAmountUnit.milliliter),
];

/// Opens the app with the meal "Reisbutter" as "In den Vorrat" leaves it:
/// the sum of the ingredients (240 g) is its weight, nothing was weighed.
/// With [withMilk] the meal has 200 ml "Milch" as a fourth food. With
/// [weighed] the meal got its weight another way, from the caller's copy of
/// the meal (a pot at "Gekocht", "Gewicht ändern").
Future<MealEditApp> pumpCombinedMeal(
  WidgetTester tester, {
  int portions = 1,
  bool withMilk = false,
  PreparedMeal Function(PreparedMeal meal)? weighed,
}) => pumpCombinedMealOf(
  tester,
  vorrat: k159Vorrat(),
  inputs: const [
    PreparedMealItemInput(itemId: 'reis', usedAmount: 80),
    PreparedMealItemInput(itemId: 'butter', usedAmount: 60),
    PreparedMealItemInput(itemId: 'zwiebel', usedAmount: 100),
  ],
  startWeight: 240,
  portions: portions,
  withMilk: withMilk,
  weighed: weighed,
);

/// The same, for any Vorrat and any foods [inputs] of the meal. [startWeight]
/// is the weight the meal has when it comes from "In den Vorrat" (the sum of
/// its ingredients in grams, or none).
Future<MealEditApp> pumpCombinedMealOf(
  WidgetTester tester, {
  required List<InventoryItem> vorrat,
  required List<PreparedMealItemInput> inputs,
  required int? startWeight,
  int portions = 1,
  bool withMilk = false,
  PreparedMeal Function(PreparedMeal meal)? weighed,
}) {
  final built = buildPreparedMealCreationResult(
    currentItems: vorrat,
    preparedMealId: 'meal-1',
    now: acceptanceNow,
    name: 'Reisbutter',
    imageAssetId: null,
    totalPortions: portions,
    inputs: [
      ...inputs,
      if (withMilk)
        const PreparedMealItemInput(itemId: 'milch', usedAmount: 200),
    ],
  );
  final meal = built.preparedMeal.copyWith(finalNetWeight: startWeight);
  return pumpMealEditOf(
    tester,
    vorratItems: built.nextItems,
    meal: weighed == null ? meal : weighed(meal),
  );
}

/// The table that is on screen now (the editor's or the detail page's).
EatLabelTable theTable(WidgetTester tester) =>
    tester.widget<EatLabelTable>(find.byType(EatLabelTable).first);

/// The kcal per 100 g of the table, as the energy row writes them.
String per100Kcal(WidgetTester tester) {
  final row = theTable(tester).rows
      .firstWhere((row) => row.label.toLowerCase().contains('brennwert'));
  return norm(row.per100 ?? '');
}

/// The header of the amount column, such as "gesamt 270 g".
String tableHeader(WidgetTester tester) =>
    norm(theTable(tester).eatenHeader ?? '');

/// Opens the amount field of "Butter" (row 1) and types [grams].
Future<void> butterTo(WidgetTester tester, int grams) async {
  await openAmountField(tester, 1, name: 'Butter');
  await typeAmount(tester, 1, '$grams');
  await closeRow(tester, 1, name: 'Butter');
}

/// Takes the portion row of the editor to [portions].
Future<void> portionsTo(WidgetTester tester, int portions) async {
  final more = find.byKey(EatMealPortionsRow.increaseKey);
  for (var i = 1; i < portions; i++) {
    await tester.ensureVisible(more);
    await tester.tap(more);
    await settle(tester);
  }
}

/// Shows the Vorrat row of the saved meal and expects [grams] on it.
Future<void> expectVorratRowGrams(
  WidgetTester tester,
  MealEditApp app,
  int grams,
) async {
  await _showVorratRow(tester, app);
  expect(paragraphOf('von $grams g'), findsOneWidget);
}

/// The portion field of the meal's page, after it was opened again.
Future<String> portionFieldAfterReopen(WidgetTester tester) async {
  await reopenMeal(tester);
  return portionFieldText(tester);
}

/// Shows the Vorrat row of the saved meal and expects portions, no grams.
Future<void> expectVorratRowPortions(
  WidgetTester tester,
  MealEditApp app,
) async {
  await _showVorratRow(tester, app);
  expect(
    paragraphWhere(
      (text) => text.startsWith('von ') && !text.endsWith(' g'),
      description: 'a row "von ... Portion", not in grams',
    ),
    findsOneWidget,
  );
}

/// Replaces the screen with the Vorrat row of the saved meal.
Future<void> _showVorratRow(WidgetTester tester, MealEditApp app) async {
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: app.container,
      child: MaterialApp(
        locale: const Locale('de'),
        theme: ThemeData(extensions: const [FoodLabelColors.dark]),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: InventoryEntryRow(
            entry: InventoryMealEntry(app.meal),
            pictureWidth: 64,
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}
