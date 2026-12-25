import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/domain/inventory_amount_parser.dart';
import 'package:yamt/features/inventory/domain/inventory_amount_unit_aliases.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/serving_suggestion_labels.dart';

const _servingAmountParser = InventoryAmountParser();

/// A serving of a product in its own unit.
class InventoryServingCandidate {
  /// The inventory serving candidate.
  const new({
    required this.label,
    required this.amount,
    required this.unit,
    this.portionLabel,
  });

  /// User-facing label.
  final String label;

  /// Amount in [unit].
  final double amount;

  /// Stock unit of [amount].
  final InventoryAmountUnit unit;

  /// User-facing portion name, for example "slice" or "can".
  final String? portionLabel;
}

/// The consumed unit that matches a stock unit, null for pieces.
ConsumedUnit? consumedUnitForInventoryUnit(InventoryAmountUnit unit) {
  return switch (unit) {
    InventoryAmountUnit.gram => ConsumedUnit.grams,
    InventoryAmountUnit.milliliter => ConsumedUnit.milliliters,
    InventoryAmountUnit.piece => null,
  };
}

/// The serving the product data of [item] names, unless it only repeats the
/// package weight.
InventoryServingCandidate? resolvedServingCandidate(InventoryItem item) {
  final structuredSuggestion = _structuredServingCandidate(item);
  if (structuredSuggestion != null &&
      !_matchesPackageWeight(item, structuredSuggestion)) {
    return structuredSuggestion;
  }

  final servingSize = item.servingSize;
  if (servingSize == null) {
    return null;
  }

  final parsed = _servingAmountParser.tryParse(
    rawWeight: servingSize,
    quantity: 1,
  );
  if (parsed == null || parsed.amount < 1) {
    return null;
  }

  final suggestion = InventoryServingCandidate(
    label: servingSize,
    amount: parsed.amount.toDouble(),
    unit: parsed.unit,
    portionLabel: derivePortionLabel(servingSize),
  );
  if (_matchesPackageWeight(item, suggestion)) {
    return null;
  }
  return suggestion;
}

InventoryServingCandidate? _structuredServingCandidate(InventoryItem item) {
  final quantity = item.servingQuantity;
  if (quantity == null || quantity <= 0) {
    return null;
  }

  final unit = item.servingQuantityUnit;
  final converted = servingInBaseUnit(quantity, unit);
  if (converted == null || converted.amount <= 0) {
    return null;
  }
  // Container words such as "Portion" or "Flasche" count as pieces in the
  // stock, but as a serving they name no amount: the serving size text
  // carries it, for example "1 Portion (30 g)".
  if (converted.unit == InventoryAmountUnit.piece &&
      !isInventoryPieceWord(unit)) {
    return null;
  }

  return InventoryServingCandidate(
    label: item.servingSize ?? formatServingAmountLabel(converted),
    amount: converted.amount,
    unit: converted.unit,
    portionLabel: derivePortionLabel(item.servingSize),
  );
}

bool _matchesPackageWeight(
  InventoryItem item,
  InventoryServingCandidate suggestion,
) {
  final weight = item.weight;
  if (weight == null) {
    return false;
  }

  final parsedWeight = _servingAmountParser.tryParse(
    rawWeight: weight,
    quantity: 1,
  );
  if (parsedWeight != null &&
      parsedWeight.unit == suggestion.unit &&
      parsedWeight.amount.toDouble() == suggestion.amount) {
    return true;
  }

  final normalizedWeight = _normalizeComparableAmountText(weight);
  final normalizedServing = _normalizeComparableAmountText(suggestion.label);
  return normalizedWeight.isNotEmpty && normalizedWeight == normalizedServing;
}

String _normalizeComparableAmountText(String raw) {
  return raw.trim().toLowerCase().replaceAll(RegExp(r'\s+'), '');
}
