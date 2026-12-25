import 'package:meta/meta.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/domain/diary_day_status.dart';
import 'package:yamt/features/inventory/domain/eat_meal_nutrition.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_component.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_eat_calculator.dart';

/// State of the prepared meal eat sheet.
@immutable
class PreparedMealEatSheetState {
  /// Creates the sheet state.
  const new({
    required this.calculator,
    required this.localeName,
    required this.amountText,
    required this.mode,
    required this.loggedAt,
    required this.today,
    required this.mealType,
    this.potGrossText = '',
  });

  /// Amount rules of the meal.
  final PreparedMealEatCalculator calculator;

  /// Locale the amount text is formatted in.
  final String localeName;

  /// Text of the amount field.
  final String amountText;

  /// Unit of the amount field.
  final PreparedMealEatAmountMode mode;

  /// When the food is logged.
  final DateTime loggedAt;

  /// The current day.
  final DateTime today;

  /// Whether the food is saved as a plan: its day lies after [today].
  bool get isPlan => DiaryDayStatus.of(day: loggedAt, today: today).isFuture;

  /// Whether the food is logged on a day before [today].
  bool get isPastDay => DiaryDayStatus.of(day: loggedAt, today: today).isPast;

  /// Meal the food is logged to.
  final MealType mealType;

  /// Text of the field for the pot on the scale; empty when not weighed.
  final String potGrossText;

  /// Grams of food in the pot after a weighing on this page: the pot on the
  /// scale minus the empty pot, or null without one or when the pot is not
  /// heavier than empty.
  int? get freshPotNetWeight {
    final tare = calculator.meal.potTareWeight;
    final gross = int.tryParse(potGrossText);
    if (tare == null || gross == null || gross <= tare) {
      return null;
    }
    return gross - tare;
  }

  /// Whether the pot was weighed but is not heavier than empty.
  bool get isPotTooLight =>
      potGrossText.isNotEmpty && freshPotNetWeight == null;

  /// Amount parsed from the field.
  num? get amount => parsePreparedMealAmountInput(amountText);

  /// Portions of the entered amount, or one portion without one.
  num get portionsOrOne {
    final entered = amount;
    final portions = entered == null
        ? null
        : calculator.portionsFor(entered, mode);
    return portions ?? 1;
  }

  /// Whether the first mark takes the rest of the pot: the meal was weighed
  /// in its pot, so eating it empty sets the sum right without a scale.
  bool get offersRest => calculator.meal.potTareWeight != null;

  /// Whether the entered amount is everything left, up to the rounding of
  /// the amount field. More than is left is an error, not the rest.
  bool get takesRest {
    final portions = calculator.validPortions(amount, mode);
    return portions != null && calculator.isEverythingLeft(portions);
  }

  /// Grams of [portionsOrOne], or null when the meal has no known weight.
  int? get portionGrams => calculator.portionsToGrams(portionsOrOne)?.round();

  /// Nutrition of [portionsOrOne], with the values in 100 g of the food left
  /// once its weight is known, also from a weighing on this page.
  EatMealNutrition? get nutrition {
    final meal = calculator.meal;
    if (meal.totalPortions < 1) {
      return null;
    }
    return EatMealNutrition.ofPreparedMeal(
      meal,
      portionsOrOne / meal.totalPortions,
    );
  }

  /// Bound ingredients with the amounts in [portionsOrOne].
  List<({PreparedMealComponent component, double amount})> get components {
    return calculator.scaledComponents(portionsOrOne);
  }

  /// Creates a copy with the given fields replaced.
  PreparedMealEatSheetState copyWith({
    PreparedMealEatCalculator? calculator,
    String? amountText,
    PreparedMealEatAmountMode? mode,
    DateTime? loggedAt,
    MealType? mealType,
    String? potGrossText,
  }) {
    return PreparedMealEatSheetState(
      calculator: calculator ?? this.calculator,
      localeName: localeName,
      amountText: amountText ?? this.amountText,
      mode: mode ?? this.mode,
      loggedAt: loggedAt ?? this.loggedAt,
      today: today,
      mealType: mealType ?? this.mealType,
      potGrossText: potGrossText ?? this.potGrossText,
    );
  }
}
