// Shared setup of the acceptance tests for the section "Geplant" and for
// dragging a row to a meal (#1061, GP1 ff. in lib/features/diary/CRITERIA.md).
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meals_section_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_plans_without_meal/diary_plans_without_meal_section.dart';

import 'acceptance_harness.dart';
import 'meal_views_harness.dart';

/// The section "Geplant" before the meals.
final Finder openPlansSection = find.byKey(
  DiaryPlansWithoutMealSection.sectionKey,
);

/// "Lasagne" (480 kcal, F 20, K 48, E 27), planned without a meal.
CalorieEntry openLasagne() => food(
  'lasagne',
  'Lasagne',
  MealType.lunch,
  kcal: 480,
  fat: 20,
  carbs: 48,
  protein: 27,
).copyWith(withoutMeal: true);

/// "Gurkensalat" (141 kcal, F 9, K 12, E 3), planned without a meal.
CalorieEntry openSalad() => food(
  'salat',
  'Gurkensalat',
  MealType.lunch,
  kcal: 141,
  fat: 9,
  carbs: 12,
  protein: 3,
).copyWith(withoutMeal: true);

/// "Apfel" (105 kcal), eaten at [meal].
CalorieEntry apple({String id = 'apfel', MealType meal = MealType.dinner}) =>
    food(id, 'Apfel', meal, kcal: 105, carbs: 25, protein: 1, hour: 19);

/// The row of the eaten entry [id].
Finder eatenRow(String id) => find.byKey(DiaryMealsSectionKeys.entryTile(id));

/// The row of the plan [id].
Finder planRow(String id) =>
    find.byKey(DiaryMealsSectionKeys.plannedEntryTile(id));

/// The plan [id] as it is stored now.
CalorieEntry storedPlan(DiaryAcceptanceHarness harness, String id) =>
    harness.plans.plans.firstWhere((plan) => plan.id == id);

/// The eaten entry [id] as it is stored now.
CalorieEntry storedEntry(DiaryAcceptanceHarness harness, String id) =>
    harness.log.entries.firstWhere((entry) => entry.id == id);

/// Holds [row] at its picture until it lifts.
Future<TestGesture> lift(WidgetTester tester, Finder row) async {
  await tester.ensureVisible(row.first);
  await settle(tester);
  final rect = tester.getRect(row.first);
  final gesture = await tester.startGesture(
    Offset(rect.left + 20, rect.center.dy),
  );
  await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
  await tester.pump();
  return gesture;
}

/// Moves the finger of [gesture] to [target].
Future<void> dragOver(
  WidgetTester tester,
  TestGesture gesture,
  Finder target,
) async {
  await gesture.moveTo(tester.getCenter(target.first));
  await tester.pump();
}

/// Lets go and waits for what it saved.
Future<void> letGo(WidgetTester tester, TestGesture gesture) async {
  await gesture.up();
  await settle(tester);
}
