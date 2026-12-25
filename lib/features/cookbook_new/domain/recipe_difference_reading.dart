import 'dart:math' show max;

import 'package:collection/collection.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_line_scaling.dart';
import 'package:yamt/features/inventory/domain/cook_line_food.dart';
import 'package:yamt/features/recipes/domain/cook_line_measure.dart';
import 'package:yamt/features/recipes/domain/cook_line_text.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_quantity.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_units.dart';

/// The food of [text] as it is compared: with its adjectives ("rote Linsen").
String recipeLineComparedFood(String text) {
  final food = cookLineShownFood(text);
  return food.isEmpty ? cookLineFoodName(text) : food;
}

/// Whether [a] and [b] are one word apart from the letter case.
bool recipeLineSameWords(String a, String b) =>
    a.toLowerCase() == b.toLowerCase();

/// The place in [originals] of each of [sources], the texts the compared lines
/// come from; `null` for an added line. A line is found by that text, else by
/// its food, each place once. A line that is left, such as one split off
/// another, shares a place.
List<int?> recipeOriginalPlaces(List<String?> sources, List<String> originals) {
  bool sameText(String a, String b) => a == b;
  bool sameFood(String a, String b) =>
      recipeLineSameWords(recipeLineComparedFood(a), recipeLineComparedFood(b));
  final places = List<int?>.filled(sources.length, null);
  final free = List.generate(originals.length, (index) => index);
  for (final same in [sameText, sameFood]) {
    for (final (at, source) in sources.indexed) {
      if (source == null || places[at] != null) continue;
      final found = free.firstWhereOrNull((i) => same(source, originals[i]));
      if (found == null) continue;
      places[at] = found;
      free.remove(found);
    }
  }
  for (final same in [sameText, sameFood]) {
    for (final (at, source) in sources.indexed) {
      if (source == null || places[at] != null) continue;
      final found = originals.indexWhere((text) => same(source, text));
      if (found >= 0) places[at] = found;
    }
  }
  return places;
}

/// The amount of a line as it reads: the `number`, its `unit`, both as
/// `full`, and what it counts in (`measure`). The `quantity` is `null` for a
/// pinch, which is only words.
typedef RecipeLineAmountRead = ({
  double? quantity,
  String measure,
  String number,
  String? unit,
  String full,
});

/// The amount of [text], or [own] in its place; `null` without one. Grams and
/// milliliters are whole and from 1000 on read as kg and l, as on the recipe
/// page. A count keeps the number and the spoon or piece word of the line.
RecipeLineAmountRead? readRecipeLineAmount(
  String text, [
  ({double quantity, TemplateIngredientUnit unit})? own,
]) {
  final read = normalizeCookLineText(text);
  if (own ?? recipeLineAmount(text) case (:final quantity, :final unit)) {
    if (unit == TemplateIngredientUnit.piece) {
      final counted = _counted.firstMatch(read);
      final word = counted?.group(2) ?? '';
      final known =
          templateIngredientUnitConversions[normalizeIngredientToken(word)];
      // The unit table has spoons and "Stück", the measure words "Zehen".
      final label = known?.unit == TemplateIngredientUnit.piece
          ? word
          : cookTextMeasure(read)?.measure.split(' ').last;
      final written = own == null ? counted?.group(1) : null;
      return _amount(
        _decimalComma(written ?? formatTemplateIngredientQuantity(quantity)),
        label,
        quantity,
        known?.measure ??
            label?.toLowerCase().replaceFirst(_pluralEnd, '') ??
            _pieces,
      );
    }
    final whole = max(1, quantity.round());
    if (whole < _perKilo) {
      return _amount('$whole', unit.code, whole.toDouble(), unit.code);
    }
    return _amount(
      _decimalComma(formatTemplateIngredientQuantity(whole / _perKilo)),
      unit == TemplateIngredientUnit.gram ? 'kg' : 'l',
      whole.toDouble(),
      unit.code,
    );
  }
  if (!cookTextIsPinch(text)) return null;
  final pinch = read.substring(0, read.length - cookTextForMatch(text).length);
  return _amount(pinch.trim(), null, null, _pinches);
}

/// Whether [amount] counts as another one than [before]: in the same measure
/// once it is [tolerance] of [before] off, with 0 as soon as it differs.
bool recipeLineAmountDiffers(
  RecipeLineAmountRead? amount,
  RecipeLineAmountRead? before,
  double tolerance,
) {
  if (amount == null || before == null) return amount != before;
  final now = amount.quantity;
  final then = before.quantity;
  if (now == null || then == null || amount.measure != before.measure) {
    return !recipeLineSameWords(amount.full, before.full);
  }
  final off = (now - then).abs();
  return off > _rounding && off >= then * tolerance - _rounding;
}

RecipeLineAmountRead _amount(
  String number,
  String? unit,
  double? quantity,
  String measure,
) => (
  quantity: quantity,
  measure: measure,
  number: number,
  unit: unit,
  full: unit == null ? number : '$number $unit',
);

String _decimalComma(String number) => number.replaceFirst('.', ',');

const _perKilo = 1000;
const _rounding = 0.01;
const _pieces = 'piece';
const _pinches = 'pinch';
// "Zehe" and "Zehen" count the same.
final _pluralEnd = RegExp(r'n$');
// The number a line starts with and the word behind it.
final _counted = RegExp(
  '^($cookTextQuantityPattern)'
  r'\s*([^\s\d]*)',
);
