import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/core/domain/meal_type.dart';

/// The plan a product is for: its local calendar day and its meal, null for
/// a plan that belongs to no meal yet.
typedef ShoppingPlannedMeal = ({DateTime day, MealType? mealType});

/// Orders [a] and [b] by day, and within a day in diary order with the plans
/// without a meal first, as the diary shows them.
int compareShoppingPlannedMeals(ShoppingPlannedMeal a, ShoppingPlannedMeal b) {
  int place(MealType? mealType) =>
      mealType == null ? -1 : MealType.sectionOrder.indexOf(mealType);
  final byDay = a.day.compareTo(b.day);
  return byDay != 0 ? byDay : place(a.mealType).compareTo(place(b.mealType));
}

/// The stored fields of [plan], without words, so every member reads it in
/// their language. A plan without a meal has a field of its own: versions up
/// to 3.12.0 cannot read a "planned_for" without a meal.
/// Temporary compatibility, added in 3.13.0: from 3.16.0 on such a plan is
/// a "planned_for" with only its day.
Map<String, Object?> shoppingPlannedMealToJson(ShoppingPlannedMeal? plan) =>
    switch (plan) {
      null => {'planned_for': null},
      (:final day, mealType: null) => {
        'planned_for': null,
        'planned_day': localDayKey(day),
      },
      (:final day, :final mealType?) => {
        'planned_for': {
          'day': localDayKey(day),
          'meal_type': mealType.jsonValue,
        },
      },
    };

/// Reads what [shoppingPlannedMealToJson] stored in [json]; null when the
/// product is for no plan. Throws a [FormatException] for anything else.
ShoppingPlannedMeal? shoppingPlannedMealFromJson(Map<String, dynamic> json) {
  final plannedFor = json['planned_for'];
  final plannedDay = json['planned_day'];
  if (plannedFor == null && plannedDay == null) return null;
  if (plannedFor == null) {
    final day = plannedDay is String ? parseLocalDayKey(plannedDay) : null;
    if (day != null) return (day: day, mealType: null);
  }
  if (plannedFor case {
    'day': final String dayKey,
    'meal_type': final String mealKey,
  }) {
    final day = parseLocalDayKey(dayKey);
    final mealType = MealType.values
        .where((type) => type.jsonValue == mealKey)
        .firstOrNull;
    if (day != null && mealType != null) {
      return (day: day, mealType: mealType);
    }
  }
  throw FormatException(
    'Expected a planned meal but got: ${plannedFor ?? plannedDay}',
  );
}
