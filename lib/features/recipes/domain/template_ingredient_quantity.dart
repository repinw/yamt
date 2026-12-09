import 'package:yamt/core/utils/flexible_decimal_parser.dart';

/// The number a recipe line starts with: "2", "1,5", "1/2" or "1 1/2".
double? parseTemplateIngredientQuantity(String rawValue) {
  final normalized = rawValue.trim();
  final mixedFractionMatch = RegExp(r'^(\d+)\s+(\d+)/(\d+)$')
      .firstMatch(normalized);
  if (mixedFractionMatch != null) {
    final whole = parseFlexibleDecimal(mixedFractionMatch.group(1)!);
    final numerator = parseFlexibleDecimal(mixedFractionMatch.group(2)!);
    final denominator = parseFlexibleDecimal(mixedFractionMatch.group(3)!);
    if (whole == null ||
        numerator == null ||
        denominator == null ||
        denominator == 0) {
      return null;
    }
    return whole + (numerator / denominator);
  }

  if (normalized.contains('/')) {
    final parts = normalized.split('/');
    if (parts.length != 2) {
      return null;
    }

    final numerator = parseFlexibleDecimal(parts[0]);
    final denominator = parseFlexibleDecimal(parts[1]);
    if (numerator == null || denominator == null || denominator == 0) {
      return null;
    }
    return numerator / denominator;
  }

  return parseFlexibleDecimal(normalized);
}

/// [value] with at most two decimals and no trailing zeros ("1.5", "2").
String formatTemplateIngredientQuantity(double value) {
  if (value == value.roundToDouble()) {
    return value.round().toString();
  }
  return value
      .toStringAsFixed(2)
      .replaceFirst(RegExp(r'0+$'), '')
      .replaceFirst(RegExp(r'\.$'), '');
}
