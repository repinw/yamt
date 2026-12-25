import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_difference_reading.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_line_scaling.dart';
import 'package:yamt/features/inventory/domain/cook_line_food.dart';
import 'package:yamt/features/inventory/domain/recipe_estimate.dart';
import 'package:yamt/features/recipes/domain/cook_weight.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';

/// An amount this far off counts as another one than what the line says: the
/// pot is not weighed to the gram.
const lastTimeTolerance = 0.1;

/// The text of [line] as it went into the pot, for [factor] times the portions
/// its record was written for: at the amount the cook took where it is another
/// one than the line's own, and with the food that took its place. A line that
/// the cook added reads as written. A weight on a line in pieces or spoons
/// changes nothing ([cookWeightIsAmount]).
String lastTimeLineText(RecipeLastCookLine line, double factor) {
  var text = line.index == null
      ? line.text
      : scaleRecipeLine(line.text, factor);
  if ((line.amount, line.unit) case (final amount?, final unit?)
      when unit == TemplateIngredientUnit.piece ||
          cookWeightIsAmount(recipeLineAmount(text)?.unit)) {
    final own = (quantity: amount.toDouble(), unit: unit);
    final taken = readRecipeLineAmount(text, own);
    final written = readRecipeLineAmount(text);
    if (recipeLineAmountDiffers(taken, written, lastTimeTolerance)) {
      text = _atAmount(text, own);
    }
  }
  final swap = line.swappedTo;
  return swap == null ? text : cookLineWithFood(text, swap);
}

/// [original], the Original's line at its portions, with the food of [cooked]
/// where the cooking took another one.
String lastTimeOriginalLine(String original, String cooked) {
  final food = recipeLineComparedFood(cooked);
  return recipeLineSameWords(food, recipeLineComparedFood(original))
      ? original
      : cookLineWithFood(original, food);
}

/// Whether [text] takes another amount than [original], both for the same
/// portions.
bool lastTimeDiffers(String text, String original) => recipeLineAmountDiffers(
  readRecipeLineAmount(text),
  readRecipeLineAmount(original),
  lastTimeTolerance,
);

/// The place in [originals] of each of [lines]: by the Original's line the
/// record names, and for a line that the record names no origin of by its own
/// words, else by its food, where that place is still free.
List<int?> lastTimePlaces(
  List<String> originals,
  List<RecipeLastCookLine> lines,
) {
  final places = recipeOriginalPlaces([
    for (final line in lines) line.original,
  ], originals);
  final free = {for (var i = 0; i < originals.length; i++) i}
    ..removeAll(places.nonNulls);
  for (final (index, line) in lines.indexed) {
    if (places[index] != null || line.original != null) continue;
    final found = recipeOriginalPlaces([line.text], originals).single;
    if (found != null && free.remove(found)) places[index] = found;
  }
  return places;
}

/// How much [text] grew against the Original's line at [place] of
/// [originals]; `null` for an added line, another food, and a count against a
/// weight, which no factor relates.
double? lastTimeFactor(List<String> originals, int? place, String text) {
  if (place == null) return null;
  final original = originals[place];
  if (!recipeLineSameWords(
    recipeLineComparedFood(original),
    recipeLineComparedFood(text),
  )) {
    return null;
  }
  final before = recipeLineAmount(original);
  final after = recipeLineAmount(text);
  if (before == null || after == null || before.quantity == 0) return 1;
  // Grams and ml count 1:1.
  if ((before.unit == TemplateIngredientUnit.piece) !=
      (after.unit == TemplateIngredientUnit.piece)) {
    return null;
  }
  return after.quantity / before.quantity;
}

/// The values of a portion of the last cooking as the estimate of the Fassung
/// with [lines] for [portions], so nothing asks the AI for one; `null` while
/// one of the four is unknown.
RecipeEstimate? lastTimeEstimate(
  RecipeLastCook last,
  List<String> lines,
  int portions,
) {
  final NutritionFacts(:kcal, :protein, :carbs, :fat) = last.perPortion;
  if (kcal == null || protein == null || carbs == null || fat == null) {
    return null;
  }
  return RecipeEstimate(
    kcal: kcal,
    protein: protein,
    carbs: carbs,
    fat: fat,
    portions: portions,
    linesKey: recipeLinesKey(lines),
    createdAt: last.cookedAt,
  );
}

// [text] taking [own]: grown in its own words, else written anew.
String _atAmount(
  String text,
  ({double quantity, TemplateIngredientUnit unit}) own,
) {
  final read = recipeLineAmount(text);
  if (read != null && read.unit == own.unit && read.quantity > 0) {
    final grown = scaleRecipeLine(text, own.quantity / read.quantity);
    if (recipeLineAmount(grown)?.quantity == own.quantity) return grown;
  }
  return [
    '${own.quantity.round()}',
    if (own.unit != TemplateIngredientUnit.piece) own.unit.code,
    recipeLineComparedFood(text),
  ].join(' ');
}
