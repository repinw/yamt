import 'package:yamt/features/recipes/domain/cook_line_text.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_embedded_amount.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_quantity.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';

/// The ingredient [line] with its amount [factor] times, in the words of the
/// line: "500 g Hack" at 1.5 reads "750 g Hack", "zwei Zwiebeln" at 2 reads
/// "4 Zwiebeln". A count of packs with a weight keeps both in step ("1,5
/// Dose Tomaten (600 g)"). Both ends of a range grow: "2-3 Eier" at 1.5 reads
/// "3-4,5 Eier". A line whose amount cannot be changed this way, such as "Salz"
/// or "1 Prise Salz", stays as it is.
String scaleRecipeLine(String line, double factor) {
  final text = line.trim();
  final before = recipeLineAmount(text);
  if (factor == 1 || before == null) return line;
  if (recipeLineRange(text) case final range?) {
    final from = _written(range.from * factor);
    final to = _written(range.to * factor);
    return from == '0' ? line : text.replaceRange(0, range.end, '$from-$to');
  }
  // A range further in the line has no one amount to grow.
  if (_range.hasMatch(text)) return line;
  final wanted = before.quantity * factor;
  bool fits(String scaled) {
    final after = recipeLineAmount(scaled);
    return after != null &&
        after.unit == before.unit &&
        after.quantity != before.quantity &&
        (after.quantity - wanted).abs() <= wanted * _tolerance + _rounding;
  }

  var base = text;
  if (_leadingAmount(text) case final leading?) {
    final scaled = _replaced(text, leading, factor);
    if (scaled != null) {
      if (fits(scaled)) return scaled;
      // The count of packs ahead of their total weight.
      if (recipeLineAmount(scaled) == before) base = scaled;
    }
  }
  for (final match in _number.allMatches(base)) {
    for (final value in _readings(match[0]!)) {
      final number = (start: match.start, end: match.end, value: value);
      final scaled = _replaced(base, number, factor);
      if (scaled != null && fits(scaled)) return scaled;
    }
  }
  return line;
}

// What [written] can mean: "1,250" is 1250 in "1.250 g" and 1.25 in
// "1,250 kg". The reading of the whole line decides.
Iterable<double> _readings(String written) => [
  ?parseTemplateIngredientQuantity(written),
  if (_threeDecimals.hasMatch(written))
    double.parse(written.replaceFirst(',', '.')),
];

typedef _Span = ({int start, int end, double value});

/// What [line] takes: the weight or volume written in it, else the number it
/// starts with, in pieces or spoons. `null` without one and for a pinch.
({double quantity, TemplateIngredientUnit unit})? recipeLineAmount(
  String line,
) {
  if (cookTextIsPinch(line)) return null;
  final read = normalizeCookLineText(line);
  final count = switch (_numberAhead.matchAsPrefix(read)) {
    final match? => parseTemplateIngredientQuantity(match[0]!),
    null => null,
  };
  // Scaled by a thousand, since the reading rounds to whole units.
  final weight = parseEmbeddedAmountRequirement(
    ingredient: read,
    selectedPortions: _thousand,
    basePortions: 1,
    packageCount: count ?? 1,
  );
  if (weight != null) {
    return (quantity: weight.amount / _thousand, unit: weight.unit);
  }
  return count == null
      ? null
      : (quantity: count, unit: TemplateIngredientUnit.piece);
}

/// The amount at the start of [text], also said as a word or a fraction
/// ("zwei", "½"): what stands ahead of the rest that
/// [normalizeCookLineText] keeps.
_Span? _leadingAmount(String text) {
  final read = normalizeCookLineText(text);
  final match = _numberAhead.matchAsPrefix(read);
  if (match == null) return null;
  final value = parseTemplateIngredientQuantity(match[0]!);
  final rest = read.substring(match.end);
  return value != null && text.length > rest.length && text.endsWith(rest)
      ? (start: 0, end: text.length - rest.length, value: value)
      : null;
}

/// The range a line starts with, such as "2-3" of "2-3 Eier": its two numbers
/// and where it ends in [text]; `null` without one.
({double from, double to, int end})? recipeLineRange(String text) {
  final match = _leadingRange.firstMatch(text);
  if (match == null) return null;
  final from = parseTemplateIngredientQuantity(match[1]!);
  final to = parseTemplateIngredientQuantity(match[2]!);
  return from == null || to == null
      ? null
      : (from: from, to: to, end: match.end);
}

String _written(double value) => value >= _whole
    ? '${value.round()}'
    : formatTemplateIngredientQuantity(value).replaceFirst('.', ',');

/// [text] with [number] [factor] times; `null` when nothing is left of it.
String? _replaced(String text, _Span number, double factor) {
  final written = _written(number.value * factor);
  return written == '0'
      ? null
      : text.replaceRange(number.start, number.end, written);
}

const _thousand = 1000;
const _whole = 100;
const _tolerance = 0.02;
const _rounding = 0.01;
const _quantity = '(?:$cookTextQuantityPattern)';
final _numberAhead = RegExp(_quantity);
final _number = RegExp(
  r'(?<![\d.,/])'
  '$_quantity'
  r'(?![\d/]|[.,]\d)',
);
final _threeDecimals = RegExp(r'^\d+[.,]\d{3}$');
final _range = RegExp(r'\d\s*[-–]\s*\d');
final _leadingRange = RegExp(
  '^($_quantity)'
  r'\s*[-–]\s*'
  '($_quantity)',
);
