import 'package:yamt/features/cookbook_new/domain/cooking_difference.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_difference.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_difference_reading.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_line_scaling.dart';
import 'package:yamt/features/inventory/domain/cook_line_food.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/cook_weight.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';

/// How far an amount in the pot has to be off what the cooking started with to
/// count as a change.
const _tolerance = 0.1;

/// One line of a finished cooking against what the cooking started with, both
/// written for the portions it ends with.
typedef CookingLine = ({
  CookRunLine line,
  String? started,
  String? ended,
  String? swap,
  String? original,
});

/// The lines of [run]. `started` is `null` for a line that was added or left
/// out at the start, `ended` for a line that is out ([cookingLineIsOut]); an
/// amount less than 10 % off reads as it started. [leftOut] holds the ids of
/// the recipe lines the cooking started without, [ignoredByRecipe] those of
/// them that the recipe itself ignores ([cookingIgnoredByRecipe]).
List<CookingLine> cookingLines(
  CookRun run, {
  Set<String> leftOut = const {},
  Set<String> ignoredByRecipe = const {},
}) {
  final rests = {for (final line in run.lines) cookRestLineId(line.id)};
  return [
    for (final line in run.lines)
      if (!rests.contains(line.id)) _line(run, line, leftOut, ignoredByRecipe),
  ];
}

/// What [lines] change against what their cooking started with, in their
/// order, added ones last.
List<RecipeDifferencePart> cookingParts(List<CookingLine> lines) => [
  for (final (line: _, :started, :ended, :swap, original: _) in lines)
    ?switch ((started, ended)) {
      (null, null) => null,
      (null, final ended?) => RecipeFoodAdded(swap ?? cookLineFoodName(ended)),
      (final started?, null) => RecipeFoodRemoved(cookLineFoodName(started)),
      (final started?, final ended?) => recipeLineDifference(
        RecipeDifferenceLine(text: ended, original: started, food: swap),
        started,
        _tolerance,
      ),
    },
];

/// The recipe line [line] of [run] at the portions the cooking ends with.
String cookingLineAtPortions(CookRun run, CookRunLine line) =>
    scaleRecipeLine(line.text, run.portions / run.basePortions);

CookingLine _line(
  CookRun run,
  CookRunLine line,
  Set<String> leftOut,
  Set<String> ignoredByRecipe,
) {
  final isRecipeLine = line.origin == CookLineOrigin.recipe;
  final written = isRecipeLine ? cookingLineAtPortions(run, line) : line.text;
  final started = !isRecipeLine || leftOut.contains(line.id) ? null : written;
  final swap = run.swapOf(line.id);
  final isLeftOut = cookingLineIsOut(
    run,
    line,
    startedWithout: leftOut.contains(line.id),
    ignoredByRecipe: ignoredByRecipe.contains(line.id),
  );
  return (
    line: line,
    started: started,
    ended: isLeftOut ? null : _ended(run, line, written, started),
    swap: swap,
    original: run.originalOf(line.id),
  );
}

// What went into the pot: the line at its amount and food, or as it started
// when that is all but the same. A line "nicht gewogen" was not weighed, so
// it keeps the amount it started with.
String _ended(CookRun run, CookRunLine line, String written, String? started) {
  final isNotWeighed = run.isNotWeighed(line.id);
  final amounted = isNotWeighed
      ? started ?? written
      : _atPotAmount(run, line, written);
  final swap = run.swapOf(line.id);
  final ended = swap == null ? amounted : cookLineWithFood(amounted, swap);
  if (started == null ||
      recipeLineAmountDiffers(
        readRecipeLineAmount(ended),
        readRecipeLineAmount(started),
        _tolerance,
      )) {
    return ended;
  }
  final isSameFood = recipeLineSameWords(
    recipeLineComparedFood(started),
    recipeLineComparedFood(ended),
  );
  return isSameFood
      ? started
      : cookLineWithFood(started, swap ?? cookLineFoodName(ended));
}

// [written] at what the cook weighed, for a weight or volume, or set. A recipe
// line without an amount stays as it is: its amount is never a change.
String _atPotAmount(CookRun run, CookRunLine line, String written) {
  final read = recipeLineAmount(written);
  if (read == null) {
    return line.origin == CookLineOrigin.recipe
        ? written
        : _withOwnAmount(run, line);
  }
  final weighed = cookWeightIsAmount(read.unit)
      ? line.weighed?.toDouble()
      : null;
  final quantity = weighed ?? line.amountAt(run.portions);
  return quantity == null || read.quantity == 0
      ? written
      : scaleRecipeLine(written, quantity / read.quantity);
}

// An added line whose text names no amount, with the one the cook gave it.
String _withOwnAmount(CookRun run, CookRunLine line) {
  final weighed = line.weighed;
  final quantity = weighed?.toDouble() ?? line.amountAt(run.portions);
  if (quantity == null || quantity <= 0) return line.text;
  final unit = weighed != null
      ? TemplateIngredientUnit.gram
      : line.amountUnit ?? TemplateIngredientUnit.gram;
  return [
    '${quantity.round()}',
    if (unit != TemplateIngredientUnit.piece) unit.code,
    line.text,
  ].join(' ');
}
