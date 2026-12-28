import 'package:yamt/features/calories/domain/calorie_goal_settings.dart';
import 'package:yamt/features/calories/domain/macro_budget_calculator.dart';
import 'package:yamt/features/calories/domain/macro_day_targets.dart';
import 'package:yamt/features/calories/domain/macro_goal_settings.dart';

/// What the macro goals sheet shows for the settings of its switch and
/// sliders: the diary's macro targets for today's base goal.
final class SettingsMacroGoalsPreviewData {
  const new _({
    required this.isSportActive,
    required this.goalKcal,
    required this.weightKg,
    required this.adjustedWeightKg,
    required this.fatGrams,
    required this.carbsGrams,
    required this.proteinGrams,
    required this.unadjustedFatGrams,
  });

  /// Computes the preview of [draft] for [today].
  factory from({
    required MacroGoalSettings draft,
    required CalorieGoalSettings? goalSettings,
    required DateTime today,
  }) {
    final base = resolveMacroBaseTargets(
      macroSettings: draft,
      goalSettings: goalSettings,
      today: today,
    );
    return SettingsMacroGoalsPreviewData._(
      isSportActive: draft.resolveSportActive(
        hasTrainingDays: base.hasTrainingDays,
      ),
      goalKcal: base.baseGoalKcal.round(),
      weightKg: base.weightKg,
      adjustedWeightKg: base.adjustedWeightKg,
      fatGrams: base.targets.fat.round(),
      carbsGrams: base.targets.carbs.round(),
      proteinGrams: base.targets.protein.round(),
      unadjustedFatGrams: base.unadjustedFatGrams.round(),
    );
  }

  /// Whether the sport recommendation applies, as the switch shows it.
  final bool isSportActive;

  /// Today's base goal in kcal.
  final int goalKcal;

  /// The weight that protein and fat count against.
  final double weightKg;

  /// [weightKg] when it is adjusted for the height, else `null`.
  final double? adjustedWeightKg;

  /// Target fat in grams.
  final int fatGrams;

  /// Target carbohydrates in grams.
  final int carbsGrams;

  /// Target protein in grams.
  final int proteinGrams;

  /// Fat in grams as set or recommended, before the rule adjusts it.
  final int unadjustedFatGrams;

  /// The shares of the three gram values in percent.
  ({int fat, int carbs, int protein}) get percents => macroKcalPercents(
    fatGrams: fatGrams,
    carbsGrams: carbsGrams,
    proteinGrams: proteinGrams,
  );

  /// Fat grams shown per kg, to one decimal.
  double get fatGramsPerKg => _perKg(fatGrams);

  /// Protein grams shown per kg, to one decimal.
  double get proteinGramsPerKg => _perKg(proteinGrams);

  /// Whether protein and fat still hold more kcal than the base goal.
  bool get isBudgetExceeded =>
      proteinGrams * MacroBudgetCalculator.standardProteinKcalPerGram +
          fatGrams * MacroBudgetCalculator.standardFatKcalPerGram >
      goalKcal;

  double _perKg(int grams) =>
      double.parse((grams / weightKg).toStringAsFixed(1));
}
