import 'package:yamt/features/recipes/domain/template_ingredient_quantity.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_units.dart';

/// What [ingredient] needs when its weight or volume is written inside the
/// line ("1 Dose Tomaten (400 g)"), scaled from [basePortions] to
/// [selectedPortions].
///
/// [packageCount] multiplies an amount written per package ("à 400 g").
/// [packageCountLabel] is kept for a total amount.
TemplateIngredientRequirement? parseEmbeddedAmountRequirement({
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

  final parsedQuantity = parseTemplateIngredientQuantity(rawQuantity);
  final conversion =
      templateIngredientUnitConversions[normalizeIngredientToken(rawUnit)];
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
    final token = normalizeIngredientToken(tokens.first);
    if (!isEmbeddedAmountIngredientPrefixToken(token) &&
        !_isQuantityPrefixToken(tokens.first)) {
      break;
    }
    tokens.removeAt(0);
  }
  // "Tomaten, je 400 g" leaves the comma behind.
  return tokens.join(' ').replaceFirst(RegExp(r'[\s,;:]+$'), '');
}

/// Whether [token], normalized, is a package or size word that may stand
/// before the name of an ingredient with an embedded amount ("Dose", "groß").
bool isEmbeddedAmountIngredientPrefixToken(String token) {
  return _embeddedAmountIngredientPrefixTokens.contains(token);
}

bool _isQuantityPrefixToken(String token) {
  return RegExp(r'^(\d+(?:[.,]\d+)?|\d+/\d+)$').hasMatch(token.trim());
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
