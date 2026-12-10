import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/domain/global_food_serving_suggestion.dart';
import 'package:yamt/features/inventory/domain/inventory_amount_parser.dart';
import 'package:yamt/features/inventory/domain/inventory_amount_unit_aliases.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/serving_suggestion_labels.dart';

const _servingAmountParser = InventoryAmountParser();

/// A serving in the stock unit of an item, before it becomes a quick option.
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

/// Whether [value] has no fraction.
bool isWholeServingAmount(double value) => value == value.roundToDouble();

/// The stock unit that matches a consumed unit.
InventoryAmountUnit? inventoryUnitForConsumedUnit(ConsumedUnit unit) {
  return switch (unit) {
    ConsumedUnit.grams => InventoryAmountUnit.gram,
    ConsumedUnit.milliliters => InventoryAmountUnit.milliliter,
  };
}

/// The consumed unit that matches a stock unit, null for pieces.
ConsumedUnit? consumedUnitForInventoryUnit(InventoryAmountUnit unit) {
  return switch (unit) {
    InventoryAmountUnit.gram => ConsumedUnit.grams,
    InventoryAmountUnit.milliliter => ConsumedUnit.milliliters,
    InventoryAmountUnit.piece => null,
  };
}

/// Whether a portion in [unit] fits the stock of [item].
bool canUsePortionSuggestionForItem(InventoryItem item, ConsumedUnit unit) {
  if (!item.usesAmountProgress) {
    return true;
  }
  final inventoryUnit = inventoryUnitForConsumedUnit(unit);
  return inventoryUnit == item.amountUnit ||
      item.amountUnit == InventoryAmountUnit.piece;
}

/// The servings that fit the stock of [item] as whole amounts within
/// [maxAmount]: learned from the user first, then from others, then the
/// product's own serving, without repeated amounts.
List<InventoryServingCandidate> inventoryServingCandidates({
  required InventoryItem item,
  required GlobalFoodServingSuggestionSet learned,
  required int maxAmount,
}) {
  if (!item.usesAmountProgress || item.amountUnit == null) {
    return const <InventoryServingCandidate>[];
  }

  final candidates = <InventoryServingCandidate>[];
  final seenValues = <int>{};

  for (final suggestion in _learnedCandidates(learned)) {
    if (suggestion.unit != item.amountUnit ||
        !isWholeServingAmount(suggestion.amount)) {
      continue;
    }

    final value = suggestion.amount.round();
    if (value < 1 || value > maxAmount || !seenValues.add(value)) {
      continue;
    }
    candidates.add(suggestion);
  }

  final structured = resolvedServingCandidate(item);
  if (structured != null &&
      structured.unit == item.amountUnit &&
      isWholeServingAmount(structured.amount)) {
    final value = structured.amount.round();
    if (value >= 1 && value <= maxAmount && seenValues.add(value)) {
      candidates.add(structured);
    }
  }

  return candidates;
}

List<InventoryServingCandidate> _learnedCandidates(
  GlobalFoodServingSuggestionSet learned,
) {
  final suggestions = <InventoryServingCandidate>[];
  final personal = learned.personalSuggestion;
  if (personal != null) {
    final inventoryUnit = inventoryUnitForConsumedUnit(personal.unit);
    if (inventoryUnit != null) {
      suggestions.add(
        InventoryServingCandidate(
          label: formatLearnedServingLabel(
            amount: personal.amount,
            unit: personal.unit,
            portionLabel: personal.label,
          ),
          amount: personal.amount,
          unit: inventoryUnit,
          portionLabel: personal.label,
        ),
      );
    }
  }

  for (final suggestion in learned.globalSuggestions) {
    final inventoryUnit = inventoryUnitForConsumedUnit(suggestion.unit);
    if (inventoryUnit == null) {
      continue;
    }
    suggestions.add(
      InventoryServingCandidate(
        label: formatLearnedServingLabel(
          amount: suggestion.amount,
          unit: suggestion.unit,
          portionLabel: suggestion.label,
        ),
        amount: suggestion.amount,
        unit: inventoryUnit,
        portionLabel: suggestion.label,
      ),
    );
  }
  return suggestions;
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
