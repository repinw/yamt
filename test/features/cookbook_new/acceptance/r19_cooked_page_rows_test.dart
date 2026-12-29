// R19 of lib/features/cookbook_new/CRITERIA.md (#1021): the "Gekocht" page
// shows the ingredients of the meal as shared rows.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/cookbook_new/presentation/cooked_meal_page.dart';
import 'package:yamt/features/inventory/application/prepared_meal_inventory_math.dart';
import 'package:yamt/features/inventory/application/prepared_meals.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_component.dart';
import 'package:yamt/features/kitchen_utensils/application/kitchen_utensil_list_provider.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/fake_vorrat_lists.dart';
import '../../../helpers/kcal_bar_handles.dart';
import '../../../helpers/prepared_meal_edit_harness.dart';

PreparedMealComponent _part(
  String name,
  int grams, {
  double? kcal,
  double? fat,
  double? carbs,
  double? protein,
}) {
  // The stock of the food knows as much as its label.
  final label = GlobalFoodNutrition(
    qualityStatus: GlobalFoodNutritionQualityStatus.verified,
    per100Kcal: kcal,
    per100Fat: fat,
    per100Carbs: carbs,
    per100Protein: protein,
  );
  return buildPreparedMealComponent(
    item: gramItem(name, name, grams: 1000).copyWith(nutrition: label),
    usedAmount: grams,
    usedUnit: InventoryAmountUnit.gram,
    nutrition: label,
  );
}

Future<void> _open(WidgetTester tester, PreparedMeal meal) async {
  tester.view
    ..physicalSize = const Size(400, 2400)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final meals = StreamController<List<PreparedMeal>>();
  addTearDown(meals.close);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        preparedMealsProvider.overrideWith(
          () => FakePreparedMeals(meals.stream),
        ),
        kitchenUtensilListProvider.overrideWith((ref) => Stream.value([])),
      ],
      child: MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: CookedMealPage(mealId: meal.id),
      ),
    ),
  );
  meals.add([meal]);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadRealFonts);

  testWidgets('R19: each ingredient is the shared row with what the meal '
      'holds of it, without an arrow', (tester) async {
    await _open(
      tester,
      mealOf([
        _part('Linsen-Dal', 500, kcal: 98, fat: 3.2, carbs: 11.8, protein: 5.2),
        _part('Basmatireis', 100, kcal: 350, fat: 1, carbs: 78, protein: 7),
        _part('Gewürz', 5, fat: 20),
      ]).copyWith(inPot: true),
    );

    expect(ingredientRowsIn(tester), [
      'Linsen-Dal | 500 g | 490 kcal | F 16 KH 59 E 26',
      'Basmatireis | 100 g | 350 kcal | F 1 KH 78 E 7',
      'Gewürz | 5 g | – | F 1 KH – E –',
    ]);
    expect(find.byIcon(Icons.chevron_right_rounded), findsNothing);
  });
}
