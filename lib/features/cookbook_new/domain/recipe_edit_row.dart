import 'package:meta/meta.dart';
import 'package:yamt/core/utils/flexible_decimal_parser.dart';
import 'package:yamt/features/cookbook_new/domain/ingredient_input_split.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_difference_reading.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_line_scaling.dart';
import 'package:yamt/features/inventory/domain/cook_line_food.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_quantity.dart';

/// The parts a line shows: its `amount` ("500 g"), the `number` and `unit` of
/// it, and the `food`. A line without an amount is all food.
typedef RecipeEditLineParts = ({
  String? amount,
  String number,
  String? unit,
  String food,
});

/// One ingredient line on "Bearbeiten".
@immutable
class RecipeEditRow {
  /// Creates the line [text], written for [portions].
  const new({
    required this.text,
    required this.portions,
    this.baseIndex,
    this.factor,
    this.original,
    this.food,
  });

  /// The line as written for [portions].
  final String text;

  /// The portions [text] was written for.
  final int portions;

  /// The place of the line it was where the edit started; `null` for an added
  /// line.
  final int? baseIndex;

  /// The amount of [text] divided by that of the line it was, both for the
  /// same portions; `null` for another food and for an amount that is no
  /// multiple of the old one.
  final double? factor;

  /// The Original's line it comes from; `null` for an added line.
  final String? original;

  /// The typed food that took the place of the line's; `null` without one.
  final String? food;

  /// The line for [shown] portions.
  String textFor(int shown) => scaleRecipeLine(text, shown / portions);

  /// The parts of the line for [shown] portions.
  RecipeEditLineParts partsFor(int shown) {
    final line = textFor(shown);
    // "Als eine Zeile": an added line that would split shows as typed, so
    // that no part of it is hidden.
    if (baseIndex == null && splitIngredientInput(line).length > 1) {
      return (amount: null, number: '', unit: null, food: line);
    }
    if (recipeLineRange(line) case final range?) {
      final amount = line.substring(0, range.end);
      return (
        amount: amount,
        number: amount,
        unit: null,
        food: line.substring(range.end).trim(),
      );
    }
    final read = readRecipeLineAmount(line);
    if (read == null) {
      return (amount: null, number: '', unit: null, food: food ?? line);
    }
    final named = cookLineShownFood(line);
    return (
      amount: read.full,
      number: read.number,
      unit: read.unit,
      food: food ?? (named.isEmpty ? cookLineFoodName(line) : named),
    );
  }

  /// The line with the amount [typed] for [shown] portions, in the unit it
  /// reads in.
  RecipeEditRow withAmount(double typed, int shown) {
    final line = textFor(shown);
    final number = partsFor(shown).number;
    final old = parseTemplateIngredientQuantity(number.replaceAll(',', '.'));
    if (old == typed) return this;
    if (old != null && old > 0 && recipeLineRange(line) == null) {
      final ratio = typed / old;
      final next = scaleRecipeLine(line, ratio);
      if (next != line) {
        return _rewritten(next, shown, switch (factor) {
          final factor? => factor * ratio,
          null => null,
        });
      }
    }
    // A range, a pinch, or a line that cannot grow: the number is replaced,
    // and the values are asked anew.
    final written = formatTemplateIngredientQuantity(typed)
        .replaceFirst('.', ',');
    final end = recipeLineRange(line)?.end;
    final next = end != null
        ? line.replaceRange(0, end, written)
        : _firstNumber.matchAsPrefix(line) != null
        ? line.replaceFirst(_firstNumber, written)
        // A line without an amount gets one.
        : '$written $line';
    return next == line ? this : _rewritten(next, shown, null);
  }

  /// The line with [typed] in place of its food, and also of its amount when
  /// [typed] names one.
  RecipeEditRow swapped(String typed, int shown) {
    final line = textFor(shown);
    final hasAmount =
        parseFlexibleDecimal(typed.split(' ').first) != null ||
        recipeLineAmount(typed) != null;
    final next = hasAmount ? typed : cookLineWithFood(line, typed);
    if (next == line) return this;
    return RecipeEditRow(
      text: next,
      portions: shown,
      baseIndex: baseIndex,
      original: original,
      food: hasAmount ? null : typed,
    );
  }

  RecipeEditRow _rewritten(String text, int shown, double? factor) =>
      RecipeEditRow(
        text: text,
        portions: shown,
        baseIndex: baseIndex,
        factor: factor,
        original: original,
        food: food,
      );
}

final _firstNumber = RegExp(r'\d+(?:[.,/]\d+)?');
