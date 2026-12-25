import 'package:meta/meta.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_entry_details_state.dart';
import 'package:yamt/features/inventory/application/prepared_meal_diary_entry.dart';
import 'package:yamt/features/inventory/domain/inventory_amount_parser.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_rules.dart';

/// State of the plan details page: the plan, and the day, meal, amount or
/// portions the user entered, which save only on confirm.
@immutable
class DiaryPlanDetailsState {
  /// Creates the state.
  const new({
    required this.amount,
    required this.loggedAt,
    required this.mealType,
    required this.now,
    this.meal,
    this.portionsText,
  });

  /// The plan and the typed amount, with the rules of the entry details.
  final DiaryEntryDetailsState amount;

  /// The picked day, at the plan's time of day.
  final DateTime loggedAt;

  /// The picked meal.
  final MealType mealType;

  /// When the page opened, the update time of a plan with other portions.
  final DateTime now;

  /// The cooked meal the plan takes portions of, as it is now, or null.
  final PreparedMeal? meal;

  /// Text of the number of portions of [meal], or null before the user
  /// changes it.
  final String? portionsText;

  /// The plan as stored.
  CalorieEntry get plan => amount.entry;

  /// The plan's share of [meal] in whole portions of the meal as it is now,
  /// or null when the portions cannot change.
  int? get plannedPortions {
    final meal = this.meal;
    return meal == null ? null : preparedMealPlanPortions(plan, meal);
  }

  /// Text of the number while it counts portions.
  String get portionsNumberText => portionsText ?? '${plannedPortions ?? ''}';

  /// The entered portions, or null when the plan has none or the number is no
  /// whole number of portions the plan can take.
  int? get portions {
    final max = maxPortions;
    final entered = parsePositiveDecimalInput(portionsNumberText);
    return max == null ||
            entered == null ||
            entered != entered.roundToDouble() ||
            entered > max
        ? null
        : entered.round();
  }

  /// Most portions the plan can take, or null when its portions cannot
  /// change.
  int? get maxPortions {
    final meal = this.meal;
    final planned = plannedPortions;
    return meal == null || planned == null
        ? null
        : preparedMealPlanMaxPortions(meal, planned);
  }

  /// Whether more portions are entered than the meal has.
  bool get isOverPortions {
    final max = maxPortions;
    final entered = parsePositiveDecimalInput(portionsNumberText);
    return max != null && entered != null && entered > max;
  }

  /// Whether the entered portions cannot be saved.
  bool get hasPortionsError => plannedPortions != null && portions == null;

  /// Whether the plan can be saved.
  bool get canSave => amount.canSave && !hasPortionsError;

  /// The plan with the entered portions, or null when they did not change.
  CalorieEntry? get _resized {
    final meal = this.meal;
    final portions = this.portions;
    if (meal == null || portions == null || portions == plannedPortions) {
      return null;
    }
    return preparedMealPlanWithPortions(plan, meal, portions, now: () => now);
  }

  /// The plan with its totals at the entered amount or portions.
  CalorieEntry get preview => _resized ?? amount.preview;

  /// Whether the main button saves instead of eating the plan as is. An
  /// invalid number counts as changed, so the plan is not eaten as is.
  bool get isChanged =>
      loggedAt != plan.loggedAt ||
      mealType != plan.mealType ||
      _resized != null ||
      hasPortionsError ||
      amount.isChanged;

  /// The plan to save.
  CalorieEntry get changed =>
      preview.copyWith(loggedAt: loggedAt, mealType: mealType);

  /// Copy with the given fields replaced.
  DiaryPlanDetailsState copyWith({
    DiaryEntryDetailsState? amount,
    DateTime? loggedAt,
    MealType? mealType,
    String? portionsText,
  }) {
    return DiaryPlanDetailsState(
      amount: amount ?? this.amount,
      loggedAt: loggedAt ?? this.loggedAt,
      mealType: mealType ?? this.mealType,
      now: now,
      meal: meal,
      portionsText: portionsText ?? this.portionsText,
    );
  }
}
