import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import 'acceptance_harness.dart';

/// Wednesday 2026-12-09, the "today" of the criteria for planning days.
final planToday = DateTime(2026, 12, 9, 12);

/// The "Planen" part of the split button (K29).
final Finder planPart = find.byKey(const Key('eat_page_plan_button'));

/// The arrow part of the split button (K29).
final Finder planArrow = find.byKey(const Key('eat_page_plan_days_button'));

/// The title of the sheet "Für welche Tage?" (found by its text: the sheet
/// is the standard sheet of #1040, K31).
final Finder planSheetTitle = find.text('Für welche Tage?');

/// Saturday 2026-12-12, the "today" of K40 to K43.
final planToday12 = DateTime(2026, 12, 12, 12);

/// The confirm button of the sheet ("N Tage planen").
final Finder planConfirm = find.byKey(const Key('eat_plan_days_confirm'));

/// The cell of a day in the sheet (no zero padding).
Finder dayCell(int year, int month, int day) =>
    find.byKey(Key('eat_plan_days_$year-$month-$day'));

/// 500 g "Haferflocken", 362 kcal per 100 g: 60 g are 217 kcal (K31).
InventoryItem haferflocken() =>
    pack('hafer-1', 500, name: 'Haferflocken').copyWith(
      nutrition: const GlobalFoodNutrition(
        qualityStatus: GlobalFoodNutritionQualityStatus.verified,
        per100Kcal: 362,
        per100Fat: 7,
        per100Carbs: 59,
        per100Sugar: 1,
        per100Protein: 13,
        per100Salt: 0.01,
      ),
    );

/// [item] with the drawn icon [name].
InventoryItem withIcon(InventoryItem item, String name) => item.copyWith(
  productSnapshot: item.productSnapshot.copyWith(icon: ItemIcon.given(name)),
);

/// Taps the arrow and lets the sheet open.
Future<void> openDaysSheet(WidgetTester tester) async {
  expect(planArrow, findsOneWidget, reason: 'the arrow next to "Planen"');
  await tester.tap(planArrow);
  await settle(tester);
}

/// Picks the days (year, month, day) in the open sheet.
Future<void> pickDays(WidgetTester tester, List<(int, int, int)> days) async {
  for (final (year, month, day) in days) {
    final cell = dayCell(year, month, day);
    expect(cell, findsOneWidget, reason: 'the grid shows $year-$month-$day');
    await tester.ensureVisible(cell);
    await tester.tap(cell);
    await tester.pump();
  }
  await settle(tester);
}

/// The plans on [day], from the fake store.
List<CalorieEntry> plansOn(List<CalorieEntry> plans, int month, int day) => [
  for (final plan in plans)
    if (plan.loggedAt.year == 2026 &&
        plan.loggedAt.month == month &&
        plan.loggedAt.day == day)
      plan,
];

/// The meal of a plan.
MealType mealOf(CalorieEntry plan) => plan.mealType;
