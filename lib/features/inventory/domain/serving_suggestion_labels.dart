import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/domain/inventory_amount_parser.dart';
import 'package:yamt/features/inventory/domain/inventory_amount_unit_aliases.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

/// Formats a number for a serving label: whole numbers without decimals.
String formatServingValue(double value) {
  final hasFraction = value % 1 != 0;
  return hasFraction ? value.toStringAsFixed(1) : value.toStringAsFixed(0);
}

/// Label for a serving given as a base amount, for example "30 g".
String formatServingAmountLabel(InventoryBaseAmount serving) {
  final code = serving.unit.code;
  final value = serving.unit == InventoryAmountUnit.piece
      ? formatInventoryAmountValue(
          amount: serving.amount.round(),
          unit: serving.unit,
          scale: inventoryPieceAmountScale,
        )
      : formatServingValue(serving.amount);
  return code.isEmpty ? value : '$value $code';
}

/// Label for a learned serving, for example "slice - 30 grams".
String formatLearnedServingLabel({
  required double amount,
  required ConsumedUnit unit,
  String? portionLabel,
}) {
  final amountLabel = '${formatServingValue(amount)} ${unit.jsonValue}';
  final normalizedLabel = portionLabel?.trim();
  if (normalizedLabel == null || normalizedLabel.isEmpty) {
    return amountLabel;
  }
  return '$normalizedLabel - $amountLabel';
}

/// The portion name inside a serving size text, for example "slice" in
/// "1 slice (30 g)", or null when the text names no portion.
String? derivePortionLabel(String? servingSize) {
  final raw = servingSize?.trim();
  if (raw == null || raw.isEmpty) {
    return null;
  }

  final withoutParentheses = raw
      .replaceAll(RegExp(r'\([^)]*\)'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  final withoutLeadingCount = withoutParentheses
      .replaceFirst(RegExp(r'^\d+(?:[.,]\d+)?\s*(?:x|X)?\s*'), '')
      .trim();
  if (withoutLeadingCount.isEmpty ||
      withoutLeadingCount.contains(RegExp(r'\d'))) {
    return null;
  }
  if (!withoutLeadingCount.contains(RegExp('[A-Za-zÀ-ÖØ-öø-ÿ]'))) {
    return null;
  }

  final normalized = withoutLeadingCount.toLowerCase();
  const amountUnits = <String>{
    'g',
    'gr',
    'gram',
    'grams',
    'kg',
    'mg',
    'ml',
    'cl',
    'dl',
    'l',
    'liter',
    'liters',
    'litre',
    'litres',
  };
  if (amountUnits.contains(normalized)) {
    return null;
  }
  return withoutLeadingCount;
}
