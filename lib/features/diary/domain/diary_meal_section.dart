import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_entry_bundle_component.dart';
import 'package:yamt/features/diary/domain/diary_meal_entry_group.dart';

/// Diary entry data needed by meal cards.
class DiaryMealEntry {
  /// Creates diary meal entry presentation data.
  const new({
    required this.id,
    required this.mealType,
    required this.name,
    required this.totalKcal,
    required this.totalProtein,
    required this.totalCarbs,
    required this.totalFat,
    this.imageUrl,
    this.imageAssetId,
    this.consumedAmount,
    this.consumedUnit,
    this.bundleConsumedPortions,
    this.bundleTotalPortions,
    this.combinedFoods,
    this.portionAmount,
    this.portionLabel,
    this.nutritionPending = false,
    this.nutritionEstimated = false,
  });

  /// Entry id.
  final String id;

  /// Meal section.
  final MealType mealType;

  /// Display name.
  final String name;

  /// Image URL from the food source.
  final String? imageUrl;

  /// Local image asset id.
  final String? imageAssetId;

  /// Total kcal.
  final double totalKcal;

  /// Total protein in grams.
  final double totalProtein;

  /// Total carbs in grams.
  final double totalCarbs;

  /// Total fat in grams.
  final double totalFat;

  /// Consumed amount (e.g. in grams or milliliters).
  final double? consumedAmount;

  /// Consumed unit (grams or milliliters).
  final ConsumedUnit? consumedUnit;

  /// Consumed portions if part of a bundle.
  final num? bundleConsumedPortions;

  /// Total portions if part of a bundle.
  final int? bundleTotalPortions;

  /// Foods of a combined entry, or null when the entry is one food or a
  /// prepared meal.
  final List<CalorieEntryBundleComponent>? combinedFoods;

  /// Size of the named portion the user counted, in [consumedUnit].
  final double? portionAmount;

  /// Name of the portion the user counted, e.g. "Brotscheibe".
  final String? portionLabel;

  /// Whether the entry is a plan of a meal without known nutrition, a
  /// reminder without kcal.
  final bool nutritionPending;

  /// Whether the kcal and macros are the AI's rough estimate of a recipe.
  final bool nutritionEstimated;

  /// Whether the entry is portions of a prepared meal.
  bool get isPreparedMeal =>
      combinedFoods == null && (bundleTotalPortions ?? 0) > 0;
}

/// Diary meal section with entries and kcal total.
class DiaryMealSection {
  /// Creates a diary meal section.
  new({
    required this.mealType,
    required this.entries,
    required this.plannedEntries,
    required this.countsPlans,
    required this.totalKcal,
  }) : entryGroups = groupDiaryMealEntries(entries);

  /// A meal time without entries or plans.
  factory empty(MealType mealType) => DiaryMealSection(
    mealType: mealType,
    entries: const [],
    plannedEntries: const [],
    countsPlans: false,
    totalKcal: 0,
  );

  /// Meal type.
  final MealType mealType;

  /// Entries in this meal section.
  final List<DiaryMealEntry> entries;

  /// Plans in this meal. They show below [entries] and never merge with them.
  final List<DiaryMealEntry> plannedEntries;

  /// Whether [plannedEntries] are the day itself, as on a planned day, and
  /// so count toward [totalKcal]. The open plans of today count on the
  /// user's choice instead, in [headingTotal].
  final bool countsPlans;

  /// Section kcal total, with the plans when they count toward the day.
  final double totalKcal;

  /// Whether the meal time has neither entries nor plans.
  bool get isEmpty => entries.isEmpty && plannedEntries.isEmpty;

  /// The kcal of the meal heading and how many rows it sums up: the merged
  /// entries, and the plans when they count toward the day or
  /// [withOpenPlans] (today's head counts them on the user's choice). A
  /// reminder without kcal is no counted row.
  ({double kcal, int rows}) headingTotal({required bool withOpenPlans}) {
    final plans = _countedPlans(withOpenPlans: withOpenPlans);
    return (
      kcal: countsPlans
          ? totalKcal
          : plans.fold(totalKcal, (sum, plan) => sum + plan.totalKcal),
      rows: entryGroups.length + plans.length,
    );
  }

  /// The plans that count in the meal's numbers: all of them when they are
  /// the day itself or [withOpenPlans], else none. A reminder without kcal
  /// never counts.
  List<DiaryMealEntry> _countedPlans({required bool withOpenPlans}) =>
      countsPlans || withOpenPlans
      ? [
          for (final plan in plannedEntries)
            if (!plan.nutritionPending) plan,
        ]
      : const <DiaryMealEntry>[];

  /// The protein, carbs and fat of the meal heading: the eaten entries, and
  /// the plans that count, as [headingTotal] counts them.
  ({double protein, double carbs, double fat}) headingMacros({
    required bool withOpenPlans,
  }) {
    final plans = _countedPlans(withOpenPlans: withOpenPlans);
    return (
      protein: plans.fold(totalProtein, (sum, p) => sum + p.totalProtein),
      carbs: plans.fold(totalCarbs, (sum, p) => sum + p.totalCarbs),
      fat: plans.fold(totalFat, (sum, p) => sum + p.totalFat),
    );
  }

  /// The kcal the bar of the meal shows: what was eaten, and next to it the
  /// plans that count, as [headingTotal] counts them. Unlike [totalKcal],
  /// the eaten part never holds a plan of a planned day.
  ({double eaten, double planned}) barKcal({required bool withOpenPlans}) => (
    eaten: entries.fold(0, (sum, entry) => sum + entry.totalKcal),
    planned: _countedPlans(withOpenPlans: withOpenPlans)
        .fold(0, (sum, plan) => sum + plan.totalKcal),
  );

  /// [entries] with identical foods merged, computed once.
  final List<DiaryMealEntryGroup> entryGroups;

  /// Total protein in grams across all entries in this section.
  double get totalProtein =>
      entries.fold<double>(0, (sum, entry) => sum + entry.totalProtein);

  /// Total carbohydrates in grams across all entries in this section.
  double get totalCarbs =>
      entries.fold<double>(0, (sum, entry) => sum + entry.totalCarbs);

  /// Total fat in grams across all entries in this section.
  double get totalFat =>
      entries.fold<double>(0, (sum, entry) => sum + entry.totalFat);
}
