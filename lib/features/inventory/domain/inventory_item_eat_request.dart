import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/utils/date_utils.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';

/// Defines inventory item eat request.
class InventoryItemEatRequest {
  /// The inventory item eat request.
  const new({
    required this.inventoryAmount,
    required this.loggedAt,
    required this.mealType,
    this.calorieAmount,
    this.calorieUnit,
    this.portionBaseAmount,
    this.portionBaseUnit,
    this.portionCount,
    this.portionLabel,
    this.isPlan = false,
    this.planDays = const [],
  }) : assert(
         (calorieAmount == null) == (calorieUnit == null),
         'calorieAmount and calorieUnit must either both be null or set.',
       ),
       assert(
         (portionBaseAmount == null &&
                 portionBaseUnit == null &&
                 portionCount == null) ||
             (portionBaseAmount != null &&
                 portionBaseUnit != null &&
                 portionCount != null),
         'Portion amount, unit, and count must all be set together.',
       );

  /// The inventory amount.
  final int inventoryAmount;

  /// The logged at.
  final DateTime loggedAt;

  /// The meal type.
  final MealType mealType;

  /// The calorie amount.
  final double? calorieAmount;

  /// The calorie unit.
  final ConsumedUnit? calorieUnit;

  /// The learned base amount per portion.
  final double? portionBaseAmount;

  /// The learned base unit per portion.
  final ConsumedUnit? portionBaseUnit;

  /// The selected portion count.
  final double? portionCount;

  /// The user-facing portion label.
  final String? portionLabel;

  /// Whether the user plans the food instead of eating it, even on today.
  /// A day after today is always a plan.
  final bool isPlan;

  /// The days to plan the food on, one plan each, when the user planned
  /// several days. Then [isPlan] is set and [loggedAt] lies on the first of
  /// them.
  final List<DateTime> planDays;

  /// This request with the given changes.
  InventoryItemEatRequest copyWith({
    int? inventoryAmount,
    DateTime? loggedAt,
    MealType? mealType,
    List<DateTime>? planDays,
  }) {
    return InventoryItemEatRequest(
      inventoryAmount: inventoryAmount ?? this.inventoryAmount,
      loggedAt: loggedAt ?? this.loggedAt,
      mealType: mealType ?? this.mealType,
      calorieAmount: calorieAmount,
      calorieUnit: calorieUnit,
      portionBaseAmount: portionBaseAmount,
      portionBaseUnit: portionBaseUnit,
      portionCount: portionCount,
      portionLabel: portionLabel,
      isPlan: isPlan,
      planDays: planDays ?? this.planDays,
    );
  }

  /// This request planned on the days [carried] from an earlier page, as
  /// long as it picked no days itself and [loggedAt] still lies on the first
  /// of them; else this request.
  InventoryItemEatRequest withCarriedDays(List<DateTime> carried) {
    final keeps =
        planDays.isEmpty &&
        carried.isNotEmpty &&
        isSameCalendarDay(loggedAt, carried.first);
    return keeps ? copyWith(planDays: carried) : this;
  }

  /// Whether manual calorie portion.
  bool get hasManualCaloriePortion {
    return calorieAmount != null && calorieUnit != null;
  }

  /// Whether request carries portion learning data.
  bool get hasPortionLearning {
    return portionBaseAmount != null &&
        portionBaseUnit != null &&
        portionCount != null;
  }
}
