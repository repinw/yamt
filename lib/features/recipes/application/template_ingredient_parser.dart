import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/utils/flexible_decimal_parser.dart';
import 'package:yamt/features/recipes/domain/cook_line_text.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';

part 'template_ingredient_parser.g.dart';

/// Defines template ingredient parser.
class TemplateIngredientParser {
  /// The template ingredient parser.
  const new();

  /// What the recipe line [ingredient] needs for [selectedPortions] of
  /// [basePortions], read from its normal form ([normalizeCookLineText]).
  TemplateIngredientRequirement? parseRequirement({
    required String ingredient,
    required int selectedPortions,
    required int basePortions,
  }) => _parse(
    normalizeCookLineText(ingredient).trim(),
    selectedPortions,
    basePortions,
  );

  /// Whether the count labels [a] and [b] name the same measure, as "EL" and
  /// "Esslöffel" do.
  bool sameCountMeasure(String a, String b) {
    final measure = _unitConversions[_normalizeToken(a)]?.measure;
    return measure != null &&
        measure == _unitConversions[_normalizeToken(b)]?.measure;
  }

  /// What the name of a food or product says, read as written: a pack size
  /// ("Mozzarella 125 g"), but no number word ("Drei …" names no amount).
  TemplateIngredientRequirement? parseName(String name) =>
      _parse(name.trim(), 1, 1);

  TemplateIngredientRequirement? _parse(
    String trimmed,
    int selectedPortions,
    int basePortions,
  ) {
    if (selectedPortions < 1 || basePortions < 1) return null;

    final match = RegExp(r'^(\d+\s+\d+/\d+|\d+/\d+|\d+(?:[.,\s]\d+)*)\s*(.+)$')
        .firstMatch(trimmed);
    if (match == null) {
      return _parseEmbeddedAmountRequirement(
        ingredient: trimmed,
        selectedPortions: selectedPortions,
        basePortions: basePortions,
      );
    }

    final rawQuantity = match.group(1);
    final rawTail = match.group(2);
    if (rawQuantity == null || rawTail == null) {
      return null;
    }

    final parsedQuantity = _parseQuantity(rawQuantity);
    if (parsedQuantity == null || parsedQuantity <= 0) {
      return null;
    }

    final conversion = _resolveUnitConversion(rawTail);
    final packageCountLabel = _packageCountLabel(
      quantity: parsedQuantity,
      selectedPortions: selectedPortions,
      basePortions: basePortions,
    );
    final embeddedRequirement = _parseEmbeddedAmountRequirement(
      ingredient: trimmed,
      selectedPortions: selectedPortions,
      basePortions: basePortions,
      packageCount: parsedQuantity,
      packageCountLabel: packageCountLabel,
    );
    if (conversion == null) {
      return embeddedRequirement;
    }
    if (embeddedRequirement != null &&
        _shouldPreferEmbeddedAmount(rawTail, conversion)) {
      return embeddedRequirement;
    }

    final ingredientName = conversion.consumesUnitToken
        ? rawTail.split(RegExp(r'\s+')).skip(1).join(' ').trim()
        : rawTail.trim();
    final scaledQuantity =
        parsedQuantity *
        conversion.multiplier *
        selectedPortions /
        basePortions;
    final roundedAmount = scaledQuantity.round();
    if (roundedAmount < 1) {
      return null;
    }

    return TemplateIngredientRequirement(
      amount: roundedAmount,
      unit: conversion.unit,
      name: ingredientName.isEmpty ? rawTail.trim() : ingredientName,
      countMeasureLabel: conversion.countMeasureLabel,
      allowsDirectPieceInventoryMatch:
          conversion.allowsDirectPieceInventoryMatch,
    );
  }

  /// Pending ingredient label.
  String pendingIngredientLabel({
    required String originalIngredient,
    required TemplateIngredientRequirement? requirement,
  }) {
    if (requirement == null) {
      return originalIngredient.trim();
    }
    return formatPendingIngredient(
      amount: requirement.amount,
      unit: requirement.unit,
      name: requirement.name,
      countMeasureLabel: requirement.countMeasureLabel,
      packageCountLabel: requirement.packageCountLabel,
    );
  }

  /// Format pending ingredient.
  String formatPendingIngredient({
    required int amount,
    required TemplateIngredientUnit unit,
    required String name,
    String? countMeasureLabel,
    String? packageCountLabel,
  }) {
    final packageLabel = packageCountLabel?.trim();
    final amountLabel = countMeasureLabel?.trim();
    final unitLabel = unit == TemplateIngredientUnit.piece ? '' : unit.code;
    if (packageLabel?.isNotEmpty == true && unitLabel.isNotEmpty) {
      return '$packageLabel $amount$unitLabel $name';
    }
    final resolvedAmountLabel = amountLabel?.isNotEmpty == true
        ? amountLabel
        : unit.code;
    return '$amount $resolvedAmountLabel $name';
  }

  double? _parseQuantity(String rawValue) {
    final normalized = rawValue.trim();
    final mixedFractionMatch = RegExp(r'^(\d+)\s+(\d+)/(\d+)$')
        .firstMatch(normalized);
    if (mixedFractionMatch != null) {
      final whole = _parseNumber(mixedFractionMatch.group(1)!);
      final numerator = _parseNumber(mixedFractionMatch.group(2)!);
      final denominator = _parseNumber(mixedFractionMatch.group(3)!);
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

      final numerator = _parseNumber(parts[0]);
      final denominator = _parseNumber(parts[1]);
      if (numerator == null || denominator == null || denominator == 0) {
        return null;
      }
      return numerator / denominator;
    }

    return _parseNumber(normalized);
  }

  double? _parseNumber(String value) {
    return parseFlexibleDecimal(value);
  }

  _TemplateIngredientUnitConversion? _resolveUnitConversion(String rawTail) {
    final tokens = rawTail.split(RegExp(r'\s+'));
    final rawToken = tokens.isEmpty ? null : tokens.first.trim();
    final normalizedToken = tokens.isEmpty
        ? null
        : _normalizeToken(tokens.first);

    if (normalizedToken != null) {
      if (_isPackageSizePrefixToken(
        rawToken: rawToken,
        normalizedToken: normalizedToken,
      )) {
        return const _TemplateIngredientUnitConversion(
          unit: TemplateIngredientUnit.piece,
          multiplier: 1,
          consumesUnitToken: false,
        );
      }
      final mappedConversion = _unitConversions[normalizedToken];
      final conversion = mappedConversion == null
          ? null
          : mappedConversion.unit == TemplateIngredientUnit.piece
          ? mappedConversion.copyWith(countMeasureLabel: rawToken)
          : mappedConversion;
      if (conversion != null) {
        return conversion;
      }
      if (_unsupportedMeasureTokens.contains(normalizedToken)) {
        return null;
      }
    }

    return const _TemplateIngredientUnitConversion(
      unit: TemplateIngredientUnit.piece,
      multiplier: 1,
      consumesUnitToken: false,
    );
  }

  String _normalizeToken(String value) {
    return value.trim().toLowerCase().replaceAll(RegExp('[^a-z0-9äöüß]+'), '');
  }

  TemplateIngredientRequirement? _parseEmbeddedAmountRequirement({
    required String ingredient,
    required int selectedPortions,
    required int basePortions,
    double packageCount = 1,
    String? packageCountLabel,
  }) {
    final match = RegExp(
      r'(?:(?<![a-zA-ZäöüÄÖÜß])(à|á|a|je)\s*)?'
      r'(?:ca\.?|circa|approx\.?)?\s*'
      r'(\d+\s+\d+/\d+|\d+/\d+|\d+(?:[.,]\d+)?)\s*'
      '(kg|kgs|kilogramm|kilograms|kilogram|g|gr|gramm|grams|gram|mg|ml|'
      'milliliters|cl|dl|l|liters|litres|liter|litre)'
      '(?![a-zA-ZäöüÄÖÜß.])',
      caseSensitive: false,
    ).firstMatch(ingredient);
    if (match == null) {
      return null;
    }

    // "2 Dosen (à 400 g)" names the size of one, "2 Dosen (800 g)" a total.
    final perPackage = match.group(1) != null;
    final rawQuantity = match.group(2);
    final rawUnit = match.group(3);
    if (rawQuantity == null || rawUnit == null) {
      return null;
    }

    final parsedQuantity = _parseQuantity(rawQuantity);
    final conversion = _unitConversions[_normalizeToken(rawUnit)];
    if (parsedQuantity == null ||
        parsedQuantity <= 0 ||
        conversion == null ||
        conversion.unit == TemplateIngredientUnit.piece) {
      return null;
    }

    final scaledQuantity =
        parsedQuantity *
        (perPackage ? packageCount : 1) *
        conversion.multiplier *
        selectedPortions /
        basePortions;
    final roundedAmount = scaledQuantity.round();
    if (roundedAmount < 1) {
      return null;
    }

    final name = _cleanEmbeddedAmountIngredientName(
      ingredient: ingredient,
      amountMatch: match,
    );
    return TemplateIngredientRequirement(
      amount: roundedAmount,
      unit: conversion.unit,
      name: name.isEmpty ? ingredient.trim() : name,
      // The amount is the total already, so no count multiplies it in a label.
      packageCountLabel: perPackage ? null : packageCountLabel,
    );
  }

  String _cleanEmbeddedAmountIngredientName({
    required String ingredient,
    required RegExpMatch amountMatch,
  }) {
    final withoutAmount = _removeEmbeddedAmountText(
      ingredient: ingredient,
      amountMatch: amountMatch,
    );
    final tokens = withoutAmount.trim().split(RegExp(r'\s+')).toList();
    while (tokens.isNotEmpty) {
      final token = _normalizeToken(tokens.first);
      if (!_isEmbeddedAmountIngredientPrefixToken(token) &&
          !_isQuantityPrefixToken(tokens.first)) {
        break;
      }
      tokens.removeAt(0);
    }
    // "Tomaten, je 400 g" leaves the comma behind.
    return tokens.join(' ').replaceFirst(RegExp(r'[\s,;:]+$'), '');
  }

  bool _shouldPreferEmbeddedAmount(
    String rawTail,
    _TemplateIngredientUnitConversion conversion,
  ) {
    if (conversion.unit != TemplateIngredientUnit.piece) {
      return false;
    }
    final tokens = rawTail.split(RegExp(r'\s+'));
    final firstToken = tokens.isEmpty ? '' : _normalizeToken(tokens.first);
    return _isEmbeddedAmountIngredientPrefixToken(firstToken) ||
        conversion.countMeasureLabel != null ||
        !conversion.consumesUnitToken;
  }

  bool _isEmbeddedAmountIngredientPrefixToken(String token) {
    return _embeddedAmountIngredientPrefixTokens.contains(token);
  }

  bool _isPackageSizePrefixToken({
    required String? rawToken,
    required String normalizedToken,
  }) {
    final hasAbbreviationDot = rawToken?.contains('.') == true;
    return hasAbbreviationDot &&
        _packageSizePrefixTokens.contains(normalizedToken);
  }

  bool _isQuantityPrefixToken(String token) {
    return RegExp(r'^(\d+(?:[.,]\d+)?|\d+/\d+)$').hasMatch(token.trim());
  }

  String _packageCountLabel({
    required double quantity,
    required int selectedPortions,
    required int basePortions,
  }) {
    final scaledQuantity = quantity * selectedPortions / basePortions;
    return '${_formatQuantityLabel(scaledQuantity)}x';
  }

  String _formatQuantityLabel(double value) {
    if (value == value.roundToDouble()) {
      return value.round().toString();
    }
    return value
        .toStringAsFixed(2)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }

  String _removeEmbeddedAmountText({
    required String ingredient,
    required RegExpMatch amountMatch,
  }) {
    final openParen = ingredient.lastIndexOf('(', amountMatch.start);
    final closeParen = ingredient.indexOf(')', amountMatch.end);
    if (openParen >= 0 && closeParen >= amountMatch.end) {
      return [
        ingredient.substring(0, openParen),
        ingredient.substring(closeParen + 1),
      ].join(' ').trim();
    }
    return [
      ingredient.substring(0, amountMatch.start),
      ingredient.substring(amountMatch.end),
    ].join(' ').trim();
  }
}

/// Provides the template ingredient parser.
@Riverpod(keepAlive: true)
TemplateIngredientParser templateIngredientParser(Ref ref) {
  return const TemplateIngredientParser();
}

class _TemplateIngredientUnitConversion {
  const new({
    required this.unit,
    required this.multiplier,
    required this.consumesUnitToken,
    this.countMeasureLabel,
    this.measure,
    this.allowsDirectPieceInventoryMatch = true,
  });

  final TemplateIngredientUnit unit;
  final double multiplier;
  final bool consumesUnitToken;
  final String? countMeasureLabel;

  // The measure the spellings of a count have in common ("EL", "Esslöffel").
  final String? measure;
  final bool allowsDirectPieceInventoryMatch;

  _TemplateIngredientUnitConversion copyWith({String? countMeasureLabel}) {
    return _TemplateIngredientUnitConversion(
      unit: unit,
      multiplier: multiplier,
      consumesUnitToken: consumesUnitToken,
      countMeasureLabel: countMeasureLabel ?? this.countMeasureLabel,
      measure: measure,
      allowsDirectPieceInventoryMatch: allowsDirectPieceInventoryMatch,
    );
  }
}

const _unitConversions = <String, _TemplateIngredientUnitConversion>{
  'g': _TemplateIngredientUnitConversion(
    unit: TemplateIngredientUnit.gram,
    multiplier: 1,
    consumesUnitToken: true,
  ),
  'gr': _TemplateIngredientUnitConversion(
    unit: TemplateIngredientUnit.gram,
    multiplier: 1,
    consumesUnitToken: true,
  ),
  'gramm': _TemplateIngredientUnitConversion(
    unit: TemplateIngredientUnit.gram,
    multiplier: 1,
    consumesUnitToken: true,
  ),
  'gram': _TemplateIngredientUnitConversion(
    unit: TemplateIngredientUnit.gram,
    multiplier: 1,
    consumesUnitToken: true,
  ),
  'grams': _TemplateIngredientUnitConversion(
    unit: TemplateIngredientUnit.gram,
    multiplier: 1,
    consumesUnitToken: true,
  ),
  'kg': _TemplateIngredientUnitConversion(
    unit: TemplateIngredientUnit.gram,
    multiplier: 1000,
    consumesUnitToken: true,
  ),
  'kgs': _TemplateIngredientUnitConversion(
    unit: TemplateIngredientUnit.gram,
    multiplier: 1000,
    consumesUnitToken: true,
  ),
  'kilogramm': _TemplateIngredientUnitConversion(
    unit: TemplateIngredientUnit.gram,
    multiplier: 1000,
    consumesUnitToken: true,
  ),
  'kilogram': _TemplateIngredientUnitConversion(
    unit: TemplateIngredientUnit.gram,
    multiplier: 1000,
    consumesUnitToken: true,
  ),
  'kilograms': _TemplateIngredientUnitConversion(
    unit: TemplateIngredientUnit.gram,
    multiplier: 1000,
    consumesUnitToken: true,
  ),
  'ml': _TemplateIngredientUnitConversion(
    unit: TemplateIngredientUnit.milliliter,
    multiplier: 1,
    consumesUnitToken: true,
  ),
  'milliliter': _TemplateIngredientUnitConversion(
    unit: TemplateIngredientUnit.milliliter,
    multiplier: 1,
    consumesUnitToken: true,
  ),
  'milliliters': _TemplateIngredientUnitConversion(
    unit: TemplateIngredientUnit.milliliter,
    multiplier: 1,
    consumesUnitToken: true,
  ),
  'millilitre': _TemplateIngredientUnitConversion(
    unit: TemplateIngredientUnit.milliliter,
    multiplier: 1,
    consumesUnitToken: true,
  ),
  'millilitres': _TemplateIngredientUnitConversion(
    unit: TemplateIngredientUnit.milliliter,
    multiplier: 1,
    consumesUnitToken: true,
  ),
  'cl': _TemplateIngredientUnitConversion(
    unit: TemplateIngredientUnit.milliliter,
    multiplier: 10,
    consumesUnitToken: true,
  ),
  'dl': _TemplateIngredientUnitConversion(
    unit: TemplateIngredientUnit.milliliter,
    multiplier: 100,
    consumesUnitToken: true,
  ),
  'l': _TemplateIngredientUnitConversion(
    unit: TemplateIngredientUnit.milliliter,
    multiplier: 1000,
    consumesUnitToken: true,
  ),
  'liter': _TemplateIngredientUnitConversion(
    unit: TemplateIngredientUnit.milliliter,
    multiplier: 1000,
    consumesUnitToken: true,
  ),
  'liters': _TemplateIngredientUnitConversion(
    unit: TemplateIngredientUnit.milliliter,
    multiplier: 1000,
    consumesUnitToken: true,
  ),
  'litre': _TemplateIngredientUnitConversion(
    unit: TemplateIngredientUnit.milliliter,
    multiplier: 1000,
    consumesUnitToken: true,
  ),
  'litres': _TemplateIngredientUnitConversion(
    unit: TemplateIngredientUnit.milliliter,
    multiplier: 1000,
    consumesUnitToken: true,
  ),
  'pc': _TemplateIngredientUnitConversion(
    unit: TemplateIngredientUnit.piece,
    multiplier: 1,
    consumesUnitToken: true,
    measure: 'piece',
  ),
  'piece': _TemplateIngredientUnitConversion(
    unit: TemplateIngredientUnit.piece,
    multiplier: 1,
    consumesUnitToken: true,
    measure: 'piece',
  ),
  'pieces': _TemplateIngredientUnitConversion(
    unit: TemplateIngredientUnit.piece,
    multiplier: 1,
    consumesUnitToken: true,
    measure: 'piece',
  ),
  'stk': _TemplateIngredientUnitConversion(
    unit: TemplateIngredientUnit.piece,
    multiplier: 1,
    consumesUnitToken: true,
    measure: 'piece',
  ),
  'stuck': _TemplateIngredientUnitConversion(
    unit: TemplateIngredientUnit.piece,
    multiplier: 1,
    consumesUnitToken: true,
    measure: 'piece',
  ),
  'stueck': _TemplateIngredientUnitConversion(
    unit: TemplateIngredientUnit.piece,
    multiplier: 1,
    consumesUnitToken: true,
    measure: 'piece',
  ),
  'stück': _TemplateIngredientUnitConversion(
    unit: TemplateIngredientUnit.piece,
    multiplier: 1,
    consumesUnitToken: true,
    measure: 'piece',
  ),
  'stücke': _TemplateIngredientUnitConversion(
    unit: TemplateIngredientUnit.piece,
    multiplier: 1,
    consumesUnitToken: true,
    measure: 'piece',
  ),
  'el': _TemplateIngredientUnitConversion(
    unit: TemplateIngredientUnit.piece,
    multiplier: 1,
    consumesUnitToken: true,
    measure: 'tablespoon',
    allowsDirectPieceInventoryMatch: false,
  ),
  'essloeffel': _TemplateIngredientUnitConversion(
    unit: TemplateIngredientUnit.piece,
    multiplier: 1,
    consumesUnitToken: true,
    measure: 'tablespoon',
    allowsDirectPieceInventoryMatch: false,
  ),
  'esslöffel': _TemplateIngredientUnitConversion(
    unit: TemplateIngredientUnit.piece,
    multiplier: 1,
    consumesUnitToken: true,
    measure: 'tablespoon',
    allowsDirectPieceInventoryMatch: false,
  ),
  'tbsp': _TemplateIngredientUnitConversion(
    unit: TemplateIngredientUnit.piece,
    multiplier: 1,
    consumesUnitToken: true,
    measure: 'tablespoon',
    allowsDirectPieceInventoryMatch: false,
  ),
  'tl': _TemplateIngredientUnitConversion(
    unit: TemplateIngredientUnit.piece,
    multiplier: 1,
    consumesUnitToken: true,
    measure: 'teaspoon',
    allowsDirectPieceInventoryMatch: false,
  ),
  'teeloeffel': _TemplateIngredientUnitConversion(
    unit: TemplateIngredientUnit.piece,
    multiplier: 1,
    consumesUnitToken: true,
    measure: 'teaspoon',
    allowsDirectPieceInventoryMatch: false,
  ),
  'teelöffel': _TemplateIngredientUnitConversion(
    unit: TemplateIngredientUnit.piece,
    multiplier: 1,
    consumesUnitToken: true,
    measure: 'teaspoon',
    allowsDirectPieceInventoryMatch: false,
  ),
  'teaspoon': _TemplateIngredientUnitConversion(
    unit: TemplateIngredientUnit.piece,
    multiplier: 1,
    consumesUnitToken: true,
    measure: 'teaspoon',
    allowsDirectPieceInventoryMatch: false,
  ),
  'teaspoons': _TemplateIngredientUnitConversion(
    unit: TemplateIngredientUnit.piece,
    multiplier: 1,
    consumesUnitToken: true,
    measure: 'teaspoon',
    allowsDirectPieceInventoryMatch: false,
  ),
  'tsp': _TemplateIngredientUnitConversion(
    unit: TemplateIngredientUnit.piece,
    multiplier: 1,
    consumesUnitToken: true,
    measure: 'teaspoon',
    allowsDirectPieceInventoryMatch: false,
  ),
};

const _unsupportedMeasureTokens = <String>{
  'cup',
  'cups',
  'lb',
  'lbs',
  'ounce',
  'ounces',
  'oz',
  'pinch',
  'pinches',
  'pound',
  'pounds',
  'prise',
  'prisen',
};

const _embeddedAmountIngredientPrefixTokens = <String>{
  'becher',
  'dose',
  'dosen',
  'glas',
  'glaeser',
  'gläser',
  'gr',
  'gross',
  'grosse',
  'grossen',
  'groß',
  'große',
  'großen',
  'kl',
  'klein',
  'kleine',
  'kleinen',
  'm',
  'mgross',
  'mgrosse',
  'mgroß',
  'mgroße',
  'mittel',
  'mittelgross',
  'mittelgrosse',
  'mittelgroß',
  'mittelgroße',
  'packung',
  'packungen',
  'stk',
  'stueck',
  'stück',
};

const _packageSizePrefixTokens = <String>{
  'gr',
  'gross',
  'grosse',
  'groß',
  'große',
  'kl',
  'klein',
  'kleine',
};
