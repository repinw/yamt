// Shared by the tests of S73 to S76 (#940): an AI that estimates a food, the
// way through "Mit KI schätzen" and "Selbst eintragen" while collecting, and
// the day and meal of the list.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/inventory/domain/food_estimate.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_when_menu.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_when_text.dart';
import 'package:yamt/features/product_search_hub/data/'
    'food_estimate_repository.dart';
import 'package:yamt/features/product_search_hub/domain/food_estimate.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_ai_search_page.dart';

import 'collect_scenario.dart';
import 'round2_harness.dart';

/// An AI that estimates the food [name] for every description.
class FixedEstimates implements FoodEstimateRepository {
  /// Creates the AI.
  const new([this.name = 'Nudeln mit Pesto']);

  /// The name of the estimated food.
  final String name;

  @override
  Future<List<FoodEstimatePhoto>> loadPhotos({
    required bool fromCamera,
  }) async => const [];

  @override
  Future<FoodEstimate> loadEstimate({
    required String description,
    required List<FoodEstimatePhoto> photos,
  }) async => FoodEstimate(
    name: name,
    portionGrams: 400,
    kcalLean: 600,
    kcalRich: 900,
    per100: const GlobalFoodNutrition(
      qualityStatus: GlobalFoodNutritionQualityStatus.unverified,
      per100Kcal: 180,
      per100Fat: 7,
      per100SaturatedFat: 1,
      per100Carbs: 22,
      per100Sugar: 2,
      per100Fiber: 2,
      per100Protein: 6,
      per100Salt: 0.8,
    ),
    ingredients: const [
      FoodEstimateIngredient(name: 'Nudeln', grams: 300, kcal: 450),
    ],
  );
}

/// The day and meal at the top of the page in front, "Heute · Snack": on the
/// pill, or as text beside the button "Ändern".
String whenLabel(WidgetTester tester) {
  final button = find.byKey(EatWhenMenu.buttonKey);
  expect(button, findsWidgets, reason: 'the button of day and meal');
  final pill = tester.widget<PopupMenuButton<Object>>(button.last).tooltip!;
  if (pill.isNotEmpty) return pill;
  final texts = find.descendant(
    of: find.byKey(EatWhenText.textKey).last,
    matching: find.byType(Text),
  );
  return tester.widgetList<Text>(texts).map((text) => text.data).join(' · ');
}

/// Picks [meal] in the menu of the page in front.
Future<void> pickMeal(WidgetTester tester, MealType meal) async {
  await tester.tap(find.byKey(EatWhenMenu.buttonKey).last);
  await settle(tester);
  await tester.tap(find.byKey(EatWhenMenu.mealKey(meal)));
  await settle(tester);
}

/// Picks the day before [today] in the menu of the page in front.
Future<void> pickYesterday(WidgetTester tester) async {
  await tester.tap(find.byKey(EatWhenMenu.buttonKey).last);
  await settle(tester);
  await tester.tap(find.byKey(EatWhenMenu.pickDayKey));
  await settle(tester);
  await tester.tap(find.text('${today.day - 1}'));
  await tester.pump();
  await tester.tap(find.text('OK'));
  await settle(tester);
}

/// Taps "Zurück zur Suche" on the list.
Future<void> backToSearch(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel('Zurück zur Suche').first);
  await settle(tester);
}

/// Opens "Mit KI schätzen" and lets the AI estimate [description]; stops on
/// the page of the estimate.
Future<void> askTheAi(
  WidgetTester tester, {
  String description = 'Nudeln mit Pesto',
}) async {
  await tester.tap(find.byKey(aiActionKey));
  await settle(tester);
  await tester.enterText(
    find.byKey(ManualProductAiSearchPage.descriptionKey),
    description,
  );
  await tester.pump();
  await tester.tap(find.byKey(ManualProductAiSearchPage.analyzeKey));
  await settle(tester);
}

/// Confirms the page of an estimate or of a new product unchanged (its main
/// button).
Future<void> confirmThePage(WidgetTester tester) async {
  // While something is collected the page says "Hinzufügen" (K52).
  final adds = find.text('Hinzufügen');
  await tester.tap(
    adds.evaluate().isNotEmpty ? adds.last : find.text('Ins Tagebuch').last,
  );
  await settle(tester);
}

Future<void> _fill(WidgetTester tester, String key, String text) async {
  await tester.enterText(find.byKey(Key(key)), text);
  await tester.pump(const Duration(milliseconds: 200));
}

/// Opens "Selbst eintragen" and saves a new product [name] (of [brand]); stops
/// on the page of the new product. It has no barcode, or with [keepsBarcode]
/// the one the form came with.
Future<void> enterOwnFood(
  WidgetTester tester,
  String name, {
  String? brand,
  bool keepsBarcode = false,
}) async {
  await tester.tap(find.byKey(ownActionKey));
  await settle(tester);
  await _fill(tester, 'receipt_review_manual_name_field', name);
  if (brand != null) {
    await _fill(tester, 'receipt_review_manual_brand_field', brand);
  }
  if (!keepsBarcode) {
    await tester.tap(
      find.byKey(const Key('receipt_review_manual_no_barcode_checkbox')),
    );
    await tester.pump();
  }
  await _fill(tester, 'receipt_review_manual_weight_field', '500');
  await tester.tap(
    find.byKey(const Key('receipt_review_manual_weight_unit_field')),
  );
  await tester.pump();
  await _fill(tester, 'receipt_review_manual_kcal_field', '360');
  await _fill(tester, 'receipt_review_manual_fat_field', '6');
  await _fill(tester, 'receipt_review_manual_saturated_fat_field', '1');
  await _fill(tester, 'receipt_review_manual_carbs_field', '60');
  await _fill(tester, 'receipt_review_manual_sugar_field', '1');
  await _fill(tester, 'receipt_review_manual_protein_field', '12');
  await _fill(tester, 'receipt_review_manual_salt_field', '0.1');
  await tester.tap(find.byKey(const Key('receipt_review_manual_save_button')));
  await settle(tester);
}
