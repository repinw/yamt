import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_component.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'acceptance_harness.dart' show acceptanceNow;
import 'eat_dock_handles.dart';
import 'eat_dock_harness.dart';
import 'eat_head_pages.dart';

// Source: K135 in lib/features/inventory/CRITERIA.md (#1062; code review
// 2026-12-24, correction): a meal with the same Vorrat item in two rows,
// "Milch" 200 ml and "Milch" 50 ml, shows each row with its own amount, kcal
// and macros: on the Vorrat page of the meal and when it is opened to eat.

const _per100 = GlobalFoodNutrition(
  qualityStatus: GlobalFoodNutritionQualityStatus.verified,
  per100Kcal: 60,
  per100Fat: 4,
  per100Carbs: 6,
  per100Protein: 3,
);

PreparedMealComponent _milch(int ml) => PreparedMealComponent(
  inventoryItemId: 'milch',
  name: 'Milch',
  brand: null,
  imageUrl: null,
  usedAmount: ml,
  usedUnit: InventoryAmountUnit.milliliter,
  totalKcal: ml * 0.6,
  totalProtein: ml * 0.03,
  totalCarbs: ml * 0.06,
  totalFat: ml * 0.04,
  sourceItemSnapshot: stockFood(
    'Milch',
    id: 'milch',
    left: 1000,
    unit: InventoryAmountUnit.milliliter,
  ).copyWith(nutrition: _per100),
);

PreparedMeal _kakao() => PreparedMeal(
  id: 'kakao',
  name: 'Kakao',
  totalPortions: 1,
  remainingPortions: 1,
  totalKcal: 150,
  totalProtein: 7.5,
  totalCarbs: 15,
  totalFat: 10,
  createdAt: acceptanceNow,
  updatedAt: acceptanceNow,
  components: [_milch(200), _milch(50)],
  finalNetWeight: 250,
);

// An item that occurs twice gets the position of its row as a suffix.
final _rows = find.byWidgetPredicate(
  (widget) =>
      widget.key is ValueKey<String> &&
      (widget.key! as ValueKey<String>).value.startsWith(
        'eat_ingredient_row_milch#',
      ),
  description: 'the rows of "Milch"',
);

final _removes = find.byWidgetPredicate(
  (widget) =>
      widget.key is Key &&
      widget.key.toString().contains('eat_ingredient_remove_milch'),
  description: 'the X of a "Milch" row',
);

void _expectOwnValues(WidgetTester tester) {
  expect(_rows, findsNWidgets(2), reason: 'one row for each of the two');
  final first = textsUnder(tester, _rows.at(0));
  final second = textsUnder(tester, _rows.at(1));
  expect(first, containsAll(['200 ml', '120 kcal', 'F 8', 'KH 12', 'E 6']));
  expect(second, containsAll(['50 ml', '30 kcal', 'F 2', 'KH 3', 'E 1,5']));
  expect(first, isNot(contains('50 ml')));
  expect(second, isNot(contains('200 ml')));
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('K135: Vorrat page of a meal with "Milch" 200 ml and 50 ml: '
      'each row has its own amount, kcal and macros', (tester) async {
    phone(tester);
    await openMealPage(tester, _kakao());
    _expectOwnValues(tester);
  });

  testWidgets('K135: the second X takes out the second "Milch" (50 ml), not '
      'the first', (tester) async {
    phone(tester);
    final world = await openMealPage(
      tester,
      _kakao(),
      items: [
        stockFood(
          'Milch',
          id: 'milch',
          left: 750,
          unit: InventoryAmountUnit.milliliter,
        ).copyWith(nutrition: _per100),
      ],
    );
    expect(_removes, findsNWidgets(2));
    await tester.ensureVisible(_removes.at(1));
    await tester.tap(_removes.at(1));
    await dockSettle(tester);

    expect(
      find.text('Zuordnung konnte nicht entfernt werden.'),
      findsNothing,
      reason: 'taking the food out works',
    );
    // The meal keeps the first "Milch" (200 ml); the 50 ml are out.
    final left = world.meals.meals.single.components;
    expect(left.map((component) => component.usedAmount), [200]);
    // Only the 50 ml go back to the Vorrat item.
    expect(world.vorrat.items.single.currentAmount, 800);
  });

  testWidgets('K135: the same meal opened only to eat: each row has its own '
      'amount, kcal and macros', (tester) async {
    phone(tester);
    await openMealOnlyToEat(tester, _kakao());
    _expectOwnValues(tester);
  });
}
