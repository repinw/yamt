import 'package:yamt/core/domain/known_item_icons.dart';
import 'package:yamt/features/diary/domain/diary_meal_section.dart';

/// The plans of a day that belong to no meal yet: the section "Geplant"
/// before the meals.
class DiaryPlansWithoutMeal {
  /// Creates the section of [rows].
  const new(this.rows);

  /// One row per plan.
  final List<DiaryMealEntry> rows;

  /// Whether the day has no such plan, so that no section shows.
  bool get isEmpty => rows.isEmpty;

  /// These plans with the known icons on their rows, see
  /// [DiaryMealEntry.withKnownIcons].
  DiaryPlansWithoutMeal withKnownIcons(KnownItemIcons known) =>
      DiaryPlansWithoutMeal([
        for (final row in rows) row.withKnownIcons(known),
      ]);

  /// Their kcal; a plan without values adds nothing.
  double get kcal => _sum((row) => row.totalKcal);

  /// Their protein in grams.
  double get protein => _sum((row) => row.totalProtein);

  /// Their carbohydrates in grams.
  double get carbs => _sum((row) => row.totalCarbs);

  /// Their fat in grams.
  double get fat => _sum((row) => row.totalFat);

  double _sum(double Function(DiaryMealEntry row) value) =>
      rows.fold(0, (sum, row) => row.nutritionPending ? sum : sum + value(row));
}
