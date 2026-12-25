import 'package:yamt/features/inventory/domain/inventory_item_eat_request.dart';
import 'package:yamt/features/inventory/presentation/controllers/inventory_item_eat_sheet_state.dart';
import 'package:yamt/features/inventory/presentation/models/inventory_item_eat_sheet_result.dart';

/// Result of pressing a confirm button on the item eat page.
sealed class InventoryItemEatSubmitOutcome {
  const new();
}

/// The input is valid; the page closes with [result].
final class InventoryItemEatSubmitted extends InventoryItemEatSubmitOutcome {
  /// Creates the submitted outcome.
  const new(this.result);

  /// Result to close the page with.
  final InventoryItemEatSheetResult result;
}

/// The input has errors, which the state now shows.
final class InventoryItemEatRejected extends InventoryItemEatSubmitOutcome {
  /// Creates the rejected outcome.
  const new();
}

/// The errors that keep [state] from being saved.
Set<InventoryItemEatSheetError> inventoryItemEatErrors(
  InventoryItemEatSheetState state,
) {
  final inedibleText = state.inedibleAmountText.trim();
  final inedible = state.inedibleAmount;
  final takesInedible = state.calculator.supportsInedibleAmountAdjustment;
  return {
    if (!state.canSubmit) InventoryItemEatSheetError.invalidInventoryAmount,
    if (takesInedible && inedibleText.isNotEmpty && inedible == null)
      InventoryItemEatSheetError.invalidInedibleAmount,
    if (takesInedible &&
        inedible != null &&
        inedible > 0 &&
        inedible >= (state.total ?? double.infinity))
      InventoryItemEatSheetError.inedibleTooLarge,
  };
}

/// Builds the eat request for a [state] without errors.
///
/// The request always names the eaten amount and its unit, and the portion
/// and its count when the number counts one. Pieces of an unknown weight name
/// only their count, as portions of 1.
InventoryItemEatRequest buildInventoryItemEatRequest(
  InventoryItemEatSheetState state, {
  bool isPlan = false,
}) {
  final unit = state.unit;
  final portion = state.portion;
  final isCounted = unit == null || portion != null;
  return InventoryItemEatRequest(
    inventoryAmount: state.stockAmount!,
    loggedAt: state.loggedAt,
    mealType: state.mealType,
    calorieAmount: state.consumedAmount,
    calorieUnit: unit,
    portionBaseAmount: isCounted ? portion?.amount ?? 1 : null,
    portionBaseUnit: isCounted ? state.nutritionConsumedUnit : null,
    portionCount: isCounted ? state.number : null,
    portionLabel: unit == null ? state.names.piece : portion?.name,
    isPlan: isPlan,
  );
}
