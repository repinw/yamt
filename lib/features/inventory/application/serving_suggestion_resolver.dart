import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/domain/global_food_serving_suggestion.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_serving_candidates.dart';
import 'package:yamt/features/inventory/domain/serving_suggestion_labels.dart';

/// Defines serving suggestion resolution.
class ServingSuggestionResolution {
  /// The serving suggestion resolution.
  const new({
    required this.inventoryServingOptions,
    required this.manualServingSuggestions,
    required this.portionSuggestions,
    required this.inventoryDefaultAmount,
    required this.manualDefaultSuggestion,
    required this.portionDefaultSuggestion,
    this.recentSuggestion,
    this.productServing,
  });

  /// Inventory amount quick options.
  final List<InventoryServingOption> inventoryServingOptions;

  /// Suggested servings for manual calorie amount input.
  final List<PortionSuggestion> manualServingSuggestions;

  /// Suggested portions for multiplier input.
  final List<PortionSuggestion> portionSuggestions;

  /// The inventory default amount.
  final int? inventoryDefaultAmount;

  /// The default manual serving suggestion.
  final PortionSuggestion? manualDefaultSuggestion;

  /// The default portion suggestion.
  final PortionSuggestion? portionDefaultSuggestion;

  /// What the user ate of this food last time, if it fits the item.
  final PortionSuggestion? recentSuggestion;

  /// The serving the product data names, if it fits the item.
  final PortionSuggestion? productServing;
}

/// Inventory amount quick option.
class InventoryServingOption {
  /// The inventory serving option.
  const new({required this.label, required this.value});

  /// User-facing label.
  final String label;

  /// Inventory amount value in the item's storage scale.
  final int value;
}

/// Portion suggestion with display and learning metadata.
class PortionSuggestion {
  /// The portion suggestion.
  const new({
    required this.label,
    required this.amount,
    required this.unit,
    this.portionLabel,
  });

  /// User-facing suggestion label.
  final String label;

  /// Base amount per portion.
  final double amount;

  /// Unit for [amount].
  final ConsumedUnit unit;

  /// User-facing portion name, for example "slice" or "can".
  final String? portionLabel;
}

/// Defines serving suggestion resolver.
class ServingSuggestionResolver {
  /// The serving suggestion resolver.
  const new();

  /// Resolve.
  ServingSuggestionResolution resolve({
    required InventoryItem item,
    required GlobalFoodServingSuggestionSet learned,
    required int maxAmount,
    required bool requiresManualPortion,
  }) {
    final inventoryServingSuggestions = [
      for (final candidate in inventoryServingCandidates(
        item: item,
        learned: learned,
        maxAmount: maxAmount,
      ))
        InventoryServingOption(
          label: candidate.label,
          value: candidate.amount.round(),
        ),
    ];
    final personal = learned.personalSuggestion;
    final recent =
        personal != null && canUsePortionSuggestionForItem(item, personal.unit)
        ? _learnedSuggestion(personal)
        : null;
    final serving = _productServing(item);
    final productServing =
        serving != null && canUsePortionSuggestionForItem(item, serving.unit)
        ? serving
        : null;
    final portionSuggestions = <PortionSuggestion>[];
    final seenKeys = <String>{};
    for (final suggestion in [
      ?recent,
      for (final global in learned.globalSuggestions)
        if (canUsePortionSuggestionForItem(item, global.unit))
          _learnedSuggestion(global),
      ?productServing,
    ]) {
      if (seenKeys.add(
        _manualSuggestionKey(amount: suggestion.amount, unit: suggestion.unit),
      )) {
        portionSuggestions.add(suggestion);
      }
    }
    final firstSuggestions = portionSuggestions.take(5).toList(growable: false);
    final manualServingSuggestions = requiresManualPortion
        ? firstSuggestions
        : const <PortionSuggestion>[];

    final inventoryDefault = _resolveInventoryDefault(
      item: item,
      learned: learned,
      maxAmount: maxAmount,
    );
    final manualDefault = _resolveManualDefault(
      learned: learned,
      requiresManualPortion: requiresManualPortion,
    );
    final portionDefault = _resolvePortionDefault(item: item, learned: learned);

    return ServingSuggestionResolution(
      inventoryServingOptions: inventoryServingSuggestions,
      manualServingSuggestions: manualServingSuggestions,
      portionSuggestions: firstSuggestions,
      inventoryDefaultAmount: inventoryDefault,
      manualDefaultSuggestion: manualDefault,
      portionDefaultSuggestion: portionDefault,
      recentSuggestion: recent,
      productServing: productServing,
    );
  }

  int? _resolveInventoryDefault({
    required InventoryItem item,
    required GlobalFoodServingSuggestionSet learned,
    required int maxAmount,
  }) {
    final suggestion = learned.defaultSuggestion;
    if (suggestion == null || !item.usesAmountProgress) {
      return null;
    }

    final inventoryUnit = inventoryUnitForConsumedUnit(suggestion.unit);
    if (inventoryUnit != item.amountUnit ||
        !isWholeServingAmount(suggestion.amount)) {
      return null;
    }

    final value = suggestion.amount.round();
    if (value < 1 || value > maxAmount) {
      return null;
    }
    return value;
  }

  PortionSuggestion? _resolveManualDefault({
    required GlobalFoodServingSuggestionSet learned,
    required bool requiresManualPortion,
  }) {
    if (!requiresManualPortion) {
      return null;
    }
    final suggestion = learned.defaultSuggestion;
    return suggestion == null ? null : _learnedSuggestion(suggestion);
  }

  PortionSuggestion? _resolvePortionDefault({
    required InventoryItem item,
    required GlobalFoodServingSuggestionSet learned,
  }) {
    final learnedSuggestion = learned.defaultSuggestion;
    if (learnedSuggestion != null &&
        canUsePortionSuggestionForItem(item, learnedSuggestion.unit)) {
      return _learnedSuggestion(learnedSuggestion);
    }
    return _productServing(item);
  }

  PortionSuggestion _learnedSuggestion(ServingSizeSuggestion suggestion) {
    return PortionSuggestion(
      label: formatLearnedServingLabel(
        amount: suggestion.amount,
        unit: suggestion.unit,
        portionLabel: suggestion.label,
      ),
      amount: suggestion.amount,
      unit: suggestion.unit,
      portionLabel: suggestion.label,
    );
  }

  PortionSuggestion? _productServing(InventoryItem item) {
    final structured = resolvedServingCandidate(item);
    if (structured == null) {
      return null;
    }
    final unit = consumedUnitForInventoryUnit(structured.unit);
    if (unit == null) {
      return null;
    }
    return PortionSuggestion(
      label: structured.label,
      amount: structured.amount,
      unit: unit,
      portionLabel: structured.portionLabel,
    );
  }

  String _manualSuggestionKey({
    required double amount,
    required ConsumedUnit unit,
  }) {
    return '${unit.jsonValue}:${buildServingSuggestionAmountKey(amount)}';
  }
}
