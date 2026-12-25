import 'dart:math' as math;

import 'package:collection/collection.dart';
import 'package:meta/meta.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/diary_day_status.dart';
import 'package:yamt/features/inventory/domain/eat_nutrition.dart';
import 'package:yamt/features/inventory/domain/eat_portion.dart';
import 'package:yamt/features/inventory/domain/eat_portions.dart';
import 'package:yamt/features/inventory/domain/global_food_serving_suggestion.dart';
import 'package:yamt/features/inventory/domain/inventory_amount_parser.dart';
import 'package:yamt/features/inventory/domain/inventory_item_eat_calculator.dart';
import 'package:yamt/features/inventory/domain/inventory_stock_count.dart';

/// Room for the rounding of amounts that are compared with what is left.
const _tolerance = 0.001;

/// Input errors the item eat page shows next to its fields.
enum InventoryItemEatSheetError {
  /// The amount is missing or larger than the stock.
  invalidInventoryAmount,

  /// The inedible amount is not a number.
  invalidInedibleAmount,

  /// The inedible amount is not smaller than the eaten amount.
  inedibleTooLarge,
}

/// State of the inventory item eat page: one number, counted in one portion
/// or in the unit of the food.
@immutable
class InventoryItemEatSheetState {
  /// Creates the state.
  const new({
    required this.calculator,
    required this.names,
    required this.learned,
    required this.portions,
    required this.unit,
    required this.portion,
    required this.numberText,
    required this.didEditAmount,
    required this.inedibleAmountText,
    required this.isInedibleExpanded,
    required this.loggedAt,
    required this.today,
    required this.mealType,
    required this.errors,
  });

  /// Amount rules of the item.
  final InventoryItemEatCalculator calculator;

  /// Names of the portions the food data does not name.
  final EatPortionNames names;

  /// What the user ate of the food before, and known portions.
  final GlobalFoodServingSuggestionSet learned;

  /// Every known portion of the food, smallest first.
  final List<EatPortion> portions;

  /// Unit of the amount, or null for pieces of an unknown weight.
  final ConsumedUnit? unit;

  /// The portion the number counts, or null when it counts [unit].
  final EatPortion? portion;

  /// Text of the number field.
  final String numberText;

  /// Whether the user or the caller chose the amount, which nothing learned
  /// later replaces.
  final bool didEditAmount;

  /// Text of the inedible amount field.
  final String inedibleAmountText;

  /// Whether the inedible section is open.
  final bool isInedibleExpanded;

  /// When the food is logged.
  final DateTime loggedAt;

  /// The current day.
  final DateTime today;

  /// Meal the food is logged to.
  final MealType mealType;

  /// Errors to show.
  final Set<InventoryItemEatSheetError> errors;

  /// Whether the food is saved as a plan: its day lies after [today].
  bool get isPlan => DiaryDayStatus.of(day: loggedAt, today: today).isFuture;

  /// Whether the food is logged on a day before [today].
  bool get isPastDay => DiaryDayStatus.of(day: loggedAt, today: today).isPast;

  /// Whether the stock counts pieces.
  bool get isPieceStock => calculator.countsPieces;

  /// The typed number, or null when it is empty or zero.
  double? get number => parsePositiveDecimalInput(numberText);

  /// The amount in [unit] as a field for that unit shows it: what was typed
  /// into it, else what the counted portion adds up to.
  String get amountText {
    final amount = total;
    return portion == null || amount == null
        ? numberText
        : formatNumber(amount);
  }

  /// The amount in [unit], or in pieces without one.
  double? get total {
    final typed = number;
    return typed == null ? null : typed * (portion?.amount ?? 1);
  }

  /// What one piece of the stock weighs: the portion of the item's piece
  /// weight, else the one named "Stück", else the smallest.
  EatPortion? get piecePortion =>
      portions.firstWhereOrNull(
        (known) => known.amount == calculator.item.servingQuantity,
      ) ??
      portions.firstWhereOrNull((known) => known.name == names.piece) ??
      portions.firstWhereOrNull((known) => !known.isPackage);

  /// The pieces the amount takes, in a piece stock.
  double? get pieces {
    final typed = number;
    if (typed == null || unit == null) return typed;
    if (portion case final counted?) return typed * _piecesOf(counted);
    final weight = piecePortion?.amount;
    return weight == null ? null : typed / weight;
  }

  /// The pieces that one [counted] portion takes from a stock of pieces.
  double _piecesOf(EatPortion counted) =>
      piecesOfPortion(calculator.item, counted.amount, piecePortion?.amount);

  /// What the amount takes from the stock, in stock units; null when the
  /// stock cannot take it.
  int? get stockAmount {
    // A new food without a unit takes whole packs, one for an amount in
    // grams; its stock is set to what was eaten anyway.
    if (!isPieceStock && calculator.fixedCalorieUnit == null) {
      final count = portion == null ? 1 : number;
      return number == null ? null : count?.ceil();
    }
    final amount = isPieceStock ? pieces : total;
    if (amount == null) return null;
    // A stock of whole pieces takes a started one as a whole one.
    if (isPieceStock && calculator.inventoryAmountScale == 1) {
      return amount <= 0 ? null : pieceStockAmount(calculator.item, amount);
    }
    return calculator.parseInventoryAmount(formatEatNumber(amount, '.'));
  }

  /// What is left, in pieces or in grams or milliliters.
  double get _stockLeft =>
      calculator.maxAmount / calculator.inventoryAmountScale;

  /// What is left, in [unit] or in pieces without one; null when the stock
  /// sets no limit.
  double? get left {
    if (calculator.hasOpenStock) return null;
    if (!isPieceStock || unit == null) return _stockLeft;
    final weight = piecePortion?.amount;
    return weight == null ? null : _stockLeft * weight;
  }

  /// Whether more is entered than is left.
  bool get isOverStock {
    final max = left;
    if (max == null) return false;
    final amount = isPieceStock && portion != null ? pieces : total;
    final limit = isPieceStock && portion != null ? _stockLeft : max;
    return amount != null && amount > limit + _tolerance;
  }

  /// Whether the amount can be saved.
  bool get canSubmit => (stockAmount ?? 0) >= 1 && !isOverStock;

  /// The portions the list offers: those that are left, without a package
  /// that is all of it. A stock of pieces counts what is left in pieces. The
  /// weight of an AI estimate is no package, so it offers none.
  List<EatPortion> get offeredPortions {
    final real = calculator.item.aiEstimated
        ? [
            for (final portion in portions)
              if (!portion.isPackage) portion,
          ]
        : portions;
    final inUnit = left;
    if (inUnit == null) return real;
    final inPieces = isPieceStock && unit != null;
    final max = inPieces ? _stockLeft : inUnit;
    return [
      for (final known in real)
        if (inPieces ? _piecesOf(known) : known.amount case final taken
            when taken <= max + _tolerance &&
                !(known.isPackage && (taken - max).abs() <= _tolerance))
          known,
    ];
  }

  /// Whether [offered] is a portion the user named, which they can delete.
  bool isOwnPortion(EatPortion offered) => learned.ownPortions.any(
    (own) =>
        own.unit == unit &&
        own.amount == offered.amount &&
        own.label?.trim().toLowerCase() == offered.name.toLowerCase(),
  );

  /// What was eaten last time, in [unit], when it is still left.
  double? get lastAmount {
    final last = learned.personalSuggestion;
    final max = left ?? double.infinity;
    return last == null || last.unit != unit || last.amount > max + _tolerance
        ? null
        : last.amount;
  }

  /// Inedible amount parsed from the field.
  double? get inedibleAmount =>
      parseNonNegativeDecimalInput(inedibleAmountText.trim());

  /// Whether the inedible part is opened or has input.
  bool get hasInedibleInput =>
      isInedibleExpanded || inedibleAmountText.trim().isNotEmpty;

  /// What is eaten, without the inedible part, or null without an amount or
  /// for pieces of an unknown weight.
  double? get consumedAmount {
    final amount = total;
    if (amount == null || unit == null) return null;
    final inedible = calculator.supportsInedibleAmountAdjustment
        ? inedibleAmount ?? 0
        : 0;
    final consumed = ((amount - inedible) * 10).round() / 10;
    return consumed <= 0 ? null : consumed;
  }

  /// Unit the nutrition is calculated in.
  ConsumedUnit get nutritionConsumedUnit => unit ?? ConsumedUnit.grams;

  /// Nutrition of the amount, or null when the food has none.
  EatNutrition? get nutrition {
    final values = calculator.item.nutrition;
    if (values == null || !values.hasAnyNutritionValue) return null;
    final amount = consumedAmount;
    return amount == null
        ? EatNutrition.per100Only(values)
        : EatNutrition.fromPer100(values, amount);
  }

  /// The number with [amount] in it.
  String formatNumber(double amount) =>
      formatEatNumber(math.max(0, amount), names.decimalSeparator);

  /// Creates a copy with the given fields replaced.
  InventoryItemEatSheetState copyWith({
    GlobalFoodServingSuggestionSet? learned,
    List<EatPortion>? portions,
    ConsumedUnit? Function()? unit,
    EatPortion? Function()? portion,
    String? numberText,
    bool? didEditAmount,
    String? inedibleAmountText,
    bool? isInedibleExpanded,
    DateTime? loggedAt,
    MealType? mealType,
    Set<InventoryItemEatSheetError>? errors,
  }) {
    return InventoryItemEatSheetState(
      calculator: calculator,
      names: names,
      learned: learned ?? this.learned,
      portions: portions ?? this.portions,
      unit: unit == null ? this.unit : unit(),
      portion: portion == null ? this.portion : portion(),
      numberText: numberText ?? this.numberText,
      didEditAmount: didEditAmount ?? this.didEditAmount,
      inedibleAmountText: inedibleAmountText ?? this.inedibleAmountText,
      isInedibleExpanded: isInedibleExpanded ?? this.isInedibleExpanded,
      loggedAt: loggedAt ?? this.loggedAt,
      today: today,
      mealType: mealType ?? this.mealType,
      errors: errors ?? this.errors,
    );
  }
}
