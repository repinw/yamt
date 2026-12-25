import 'package:collection/collection.dart';
import 'package:yamt/features/inventory/domain/eat_portion.dart';
import 'package:yamt/features/inventory/domain/eat_portions.dart';
import 'package:yamt/features/inventory/domain/global_food_serving_suggestion.dart';
import 'package:yamt/features/inventory/domain/inventory_item_eat_amounts.dart';
import 'package:yamt/features/inventory/presentation/controllers/inventory_item_eat_sheet_state.dart';

/// [state] with the portions that [learned] and the item offer, and, unless
/// the amount is chosen, the amount the page starts with.
InventoryItemEatSheetState withLearned(
  InventoryItemEatSheetState state,
  GlobalFoodServingSuggestionSet learned,
) {
  final known = eatPortions(
    item: state.calculator.item,
    learned: learned,
    names: state.names,
    packageSize: state.calculator.packageSize,
    countsPieces: state.isPieceStock,
  );
  final next = state.copyWith(
    learned: learned,
    portions: known.portions,
    unit: () => known.unit,
  );
  if (next.didEditAmount) {
    // A count typed for pieces of an unknown weight stays a count of them.
    return state.unit == null && next.unit != null && next.isPieceStock
        ? next.copyWith(portion: () => next.piecePortion)
        : next;
  }
  final start = eatStart(
    portions: next.offeredPortions,
    lastEaten: learned.personalSuggestion,
    unit: next.unit,
    maxAmount: next.left,
    usual: next.isPieceStock ? next.piecePortion : null,
    package: next.portions.lastWhereOrNull(
      (portion) => portion.name == state.names.package,
    ),
  );
  return next.copyWith(
    portion: () => start.portion,
    numberText: next.formatNumber(start.count),
  );
}

/// [state] with the amount the caller picked, in stock units: grams and
/// milliliters keep their decimal, and pieces of a known weight are counted
/// in that weight.
InventoryItemEatSheetState withStartAmount(
  InventoryItemEatSheetState state,
  num? start,
) {
  // Less than half a gram rounds to no stock, so the usual start stays.
  if (start == null || start.round() < 1) return state;
  final calculator = state.calculator;
  final amount =
      start.clamp(0, calculator.maxAmount) / calculator.inventoryAmountScale;
  final piece = state.isPieceStock && state.unit != null
      ? state.piecePortion
      : null;
  return state.copyWith(
    portion: () => piece,
    numberText: state.formatNumber(amount),
    didEditAmount: true,
  );
}

/// [state] with [picked] counted once.
InventoryItemEatSheetState withPortion(
  InventoryItemEatSheetState state,
  EatPortion picked,
) {
  return state.copyWith(
    portion: () => picked,
    numberText: '1',
    didEditAmount: true,
    errors: const {},
  );
}

/// [state] counting the unit itself: the amount stays.
InventoryItemEatSheetState withUnit(InventoryItemEatSheetState state) {
  final total = state.total;
  return state.copyWith(
    portion: () => null,
    numberText: total == null ? state.numberText : state.formatNumber(total),
    didEditAmount: true,
    errors: const {},
  );
}

/// [state] without the user's portion [name]. When the number counted it,
/// the amount stays and counts the unit. When the last weight of a piece goes
/// with it, the number counts the pieces again.
InventoryItemEatSheetState withoutOwnPortion(
  InventoryItemEatSheetState state,
  String name,
) {
  final kept = state.portion?.name == name ? withUnit(state) : state;
  final learned = kept.learned;
  final next = withLearned(
    kept.copyWith(didEditAmount: true),
    GlobalFoodServingSuggestionSet(
      personalSuggestion: learned.personalSuggestion,
      globalSuggestions: learned.globalSuggestions,
      ownPortions: [
        for (final portion in learned.ownPortions)
          if (portion.label?.trim().toLowerCase() != name.toLowerCase())
            portion,
      ],
    ),
  );
  final pieces = state.pieces;
  return state.unit != null && next.unit == null && pieces != null
      ? next.copyWith(numberText: next.formatNumber(pieces))
      : next;
}

/// [state] with [amount] of the unit, such as all that is left. Pieces of a
/// known weight that are given as pieces are counted in that weight.
InventoryItemEatSheetState withAmount(
  InventoryItemEatSheetState state,
  double amount, {
  bool inPieces = false,
}) {
  return state.copyWith(
    portion: () => inPieces ? state.piecePortion : null,
    numberText: state.formatNumber(amount),
    didEditAmount: true,
    errors: const {},
  );
}

/// [state] with what was entered on [before], the page of the same food.
InventoryItemEatSheetState withInputOf(
  InventoryItemEatSheetState state,
  InventoryItemEatSheetState before,
) {
  final picked = before.portion;
  return state.copyWith(
    portion: () => picked == null
        ? null
        : state.portions.firstWhereOrNull(
                (known) => known.name == picked.name,
              ) ??
              picked,
    numberText: before.numberText,
    didEditAmount: before.didEditAmount,
    inedibleAmountText: before.inedibleAmountText,
    isInedibleExpanded: before.isInedibleExpanded,
    loggedAt: before.loggedAt,
    mealType: before.mealType,
  );
}
