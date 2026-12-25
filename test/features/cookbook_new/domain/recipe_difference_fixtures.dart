import 'package:yamt/features/cookbook_new/domain/recipe_difference.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';

// The Original of F4: 500 g Rinderhack, 800 g Spitzkohl, 1 TL Kümmel, for 4.
const originalLines = ['500 g Rinderhack', '800 g Spitzkohl', '1 TL Kümmel'];
const originalSteps = ['Hack anbraten.', 'Kohl dazugeben.'];

final _day = DateTime(2026, 12, 23);

PreparedMeal originalMeal({List<String> lines = originalLines}) => PreparedMeal(
  id: 'recipe-1',
  name: 'Kohlpfanne',
  totalPortions: 4,
  remainingPortions: 4,
  totalKcal: 0,
  totalProtein: 0,
  totalCarbs: 0,
  totalFat: 0,
  createdAt: _day,
  updatedAt: _day,
  components: const [],
  recipeIngredients: lines,
  recipeInstructions: originalSteps,
);

/// A line that stands as the Original wrote it.
RecipeDifferenceLine keep(String text) =>
    RecipeDifferenceLine(text: text, original: text);

/// A line of the Fassung that comes from the Original's [original].
RecipeDifferenceLine from(String original, String text) =>
    RecipeDifferenceLine(text: text, original: original);

/// A line that is new.
RecipeDifferenceLine added(String text) =>
    RecipeDifferenceLine(text: text, original: null);

/// The difference of a Fassung with [lines] against the Original.
RecipeDifference differenceOf(
  List<RecipeDifferenceLine> lines, {
  int portions = 4,
  List<String> steps = originalSteps,
  double tolerance = 0,
  List<String> originalIngredients = originalLines,
}) => recipeDifference(
  original: originalMeal(lines: originalIngredients),
  portions: portions,
  lines: lines,
  steps: steps,
  tolerance: tolerance,
);
