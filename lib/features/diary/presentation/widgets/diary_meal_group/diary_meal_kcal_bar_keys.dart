import 'package:flutter/foundation.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_bar_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_page/diary_meal_page_keys.dart';

/// The keys of the parts of a `DiaryMealKcalBar`. The bar with a [number]
/// is the thick one of the view "Balken"; without one it is the thin bar of
/// the meal page, which has no text.
class DiaryMealKcalBarKeys {
  /// Creates the keys of a bar.
  const new({
    required this.bar,
    required this.eaten,
    required this.over,
    required this.planned,
    this.number,
    this.plannedLabel,
    this.overLabel,
  });

  /// The keys of the thick bar of [meal] in the view "Balken".
  new ofMeal(MealType meal)
    : bar = DiaryMealBarKeys.bar(meal),
      eaten = DiaryMealBarKeys.barEaten(meal),
      over = DiaryMealBarKeys.barOver(meal),
      planned = DiaryMealBarKeys.barPlanned(meal),
      number = DiaryMealBarKeys.barNumber(meal),
      plannedLabel = DiaryMealBarKeys.barPlannedLabel(meal),
      overLabel = DiaryMealBarKeys.barOverLabel(meal);

  /// The keys of the thin bar of the meal page.
  const new page()
    : bar = DiaryMealPageKeys.kcalBar,
      eaten = DiaryMealPageKeys.kcalBarEaten,
      over = DiaryMealPageKeys.kcalBarOver,
      planned = DiaryMealPageKeys.kcalBarPlanned,
      number = null,
      plannedLabel = null,
      overLabel = null;

  /// The track of the bar.
  final Key bar;

  /// The eaten part.
  final Key eaten;

  /// The part above the target.
  final Key over;

  /// The planned part.
  final Key planned;

  /// The number "eaten / target"; null for a bar without text.
  final Key? number;

  /// The "+N" label of the planned part; null for a bar without text.
  final Key? plannedLabel;

  /// The "+N" label above the target; null for a bar without text.
  final Key? overLabel;
}
