import 'package:intl/intl.dart';

const List<String> _units = [
  'tsp',
  'tbsp',
  'oz',
  'cup',
  'pint',
  'quart',
  'gal',
  'gallon',
  'lb',
  'kg',
  'g',
  'mg',
  'cl',
  'dl',
  'ml',
  'l',
  'EL',
  'TL',
  'Prise',
  'Prisen',
  'Bund',
  'Bunde',
  'Dose',
  'Dosen',
  'Pck.',
  'Packung',
  'Packungen',
  'Msp.',
  'Zehe',
  'Zehen',
  'Scheibe',
  'Scheiben',
  'Stk.',
  'Stück',
  'Glas',
  'Gläser',
  'Zweig',
  'Zweige',
];

final String _unitsPattern = '(?:${_units.join('|')})';

/// Represents a parsed recipe ingredient.
class Ingredient {
  /// Creates an ingredient representation.
  const new({required this.name, required this.quantity, this.unit});

  /// Parses an ingredient string into an [Ingredient].
  factory fromIngredientString(String ingredientString) {
    return _calculateIngredient(ingredientString);
  }

  /// The name of the ingredient.
  final String name;

  /// The numeric quantity. `null` when the line names no amount (for
  /// example "etwas Schnittlauch" or "Prise Salz"): no quantity is invented.
  final num? quantity;

  /// The unit of measurement (optional).
  final String? unit;
}

Ingredient _calculateIngredient(String rawIngredientString) {
  final ingredientString = _replaceFractions(rawIngredientString.trim());
  if (ingredientString.isEmpty) {
    return const Ingredient(name: '', quantity: null);
  }

  final ingredientParts = ingredientString.split(RegExp(r'\s+'));
  if (ingredientParts.isEmpty) {
    return const Ingredient(name: '', quantity: null);
  }

  // Handle cases like "100g" -> "100 g"
  for (final unit in _units) {
    if (ingredientParts[0].toLowerCase().endsWith(unit.toLowerCase())) {
      final prefix = ingredientParts[0].substring(
        0,
        ingredientParts[0].length - unit.length,
      );
      final amount = double.tryParse(prefix.replaceAll(',', '.'));
      if (amount != null) {
        ingredientParts[0] = amount.toString();
        ingredientParts.insert(1, unit);
        break;
      }
    }
  }

  final amountMatch = RegExp(r'^\d+([.,]\d+)?')
      .stringMatch(ingredientParts.first);
  final amount = amountMatch != null
      ? double.tryParse(amountMatch.replaceAll(',', '.'))
      : null;

  if (amount == null) {
    return Ingredient(name: ingredientParts.join(' '), quantity: null);
  }

  final rest = ingredientParts.skip(1).join(' ');
  // "30 g 2 EL Butter": behind a unit, a number is a second amount, no range.
  final rangeEnd = _unitAfterAmount.hasMatch(rest)
      ? ''
      : _rangeEnd.stringMatch(rest) ?? '';
  final measured = rest.substring(rangeEnd.length);
  final match =
      _unitAfterAmount.firstMatch(measured) ??
      _unitBehindWordOrBracket.firstMatch(measured);
  if (match == null) {
    return Ingredient(name: rest, quantity: amount);
  }
  final between = match.namedGroup('between')!;
  final food = measured.substring(match.end).trim();
  return Ingredient(
    name: '$rangeEnd$between$food',
    quantity: amount,
    unit: match.namedGroup('unit'),
  );
}

// "- 150 " or "bis 300 ": the end of a range belongs to the amount before it. A
// word with a capital letter is a food or a pack ("1 Becher 200 g Schmand").
final _rangeEnd = RegExp(r'^(?:[-–—]|[a-zäöüß]+)\s+\d+(?:[.,/]\d+)?\s+');

// "g Mehl", "EL": the unit stands right after the amount.
final _unitAfterAmount = RegExp(
  '^(?<between>)(?<unit>$_unitsPattern)'
  r'\b(?=\s|$)',
  caseSensitive: false,
);

// "gehäufter EL Zucker", "(400 g) Dose Tomaten": one bracket, one word, or both
// stand before the unit, and a food follows it. A comma ends the search, so the
// size in "Eier, L" is no unit.
final _unitBehindWordOrBracket = RegExp(
  r'^(?<between>(?:\([^)]*\)\s+)?(?:[^\s,;()]+\s+)?)'
  '(?<unit>$_unitsPattern)'
  r'\b(?=\s+\S)',
  caseSensitive: false,
);

const _fractionSigns = {
  '½': 0.5,
  '¼': 0.25,
  '¾': 0.75,
  '⅓': 0.33,
  '⅔': 0.66,
  '⅛': 0.125,
  '⅜': 0.375,
  '⅝': 0.625,
  '⅞': 0.875,
};

// "½", "1½", "1 ½".
final _signFraction = RegExp(
  '(?:(?<whole>\\d+)\\s*)?(?<sign>[${_fractionSigns.keys.join()}])',
);

// "1/2", "1 1/2" at the start of the line; further back it is part of a name.
// One digit each: "250/300 g" names two amounts.
final _writtenFraction = RegExp(
  r'^(?:(?<whole>\d+)\s+)?(?<part>[1-9])/(?<parts>[2-9])(?!\d)',
);

String _replaceFractions(String ingredientString) {
  num whole(RegExpMatch match) => num.parse(match.namedGroup('whole') ?? '0');

  return ingredientString
      .replaceAllMapped(_signFraction, (match) {
        final fraction = match as RegExpMatch;
        final part = _fractionSigns[fraction.namedGroup('sign')]!;
        return '${whole(fraction) + part}';
      })
      .replaceFirstMapped(_writtenFraction, (match) {
        final fraction = match as RegExpMatch;
        final part = int.parse(fraction.namedGroup('part')!);
        final parts = int.parse(fraction.namedGroup('parts')!);
        if (part >= parts) return match[0]!;
        return '${whole(fraction) + part / parts}';
      });
}

/// Formats scraped recipe data into strings shown in the app.
class PreparedMealRecipeImportFormatter {
  /// The prepared meal recipe import formatter.
  const new();

  /// Format ingredient line.
  String formatIngredientLine(Ingredient ingredient, {String? localeName}) {
    final parts = <String>[];
    final rawQuantity = ingredient.quantity;
    final quantity = rawQuantity == null
        ? ''
        : formatQuantity(rawQuantity, localeName: localeName);
    if (quantity.isNotEmpty) {
      parts.add(quantity);
    }
    final unit = ingredient.unit?.trim();
    if (unit != null && unit.isNotEmpty) {
      parts.add(unit);
    }
    final name = ingredient.name.trim();
    if (name.isNotEmpty) {
      parts.add(name);
    }
    return parts.join(' ').trim();
  }

  /// Format quantity.
  String formatQuantity(num value, {String? localeName}) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }

    final formatter = NumberFormat.decimalPattern(
      localeName ?? Intl.getCurrentLocale(),
    )..turnOffGrouping();
    return formatter.format(value);
  }

  /// Normalize recipe image url.
  String? normalizeRecipeImageUrl(String? value) {
    if (value == null) {
      return null;
    }

    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return null;
    }
    if (trimmed.startsWith('//')) {
      return 'https:$trimmed';
    }
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    return null;
  }
}
