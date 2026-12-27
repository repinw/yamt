// Fixtures of the recipe plan rules (diary RP1 to RP12, cookbook_new P2): a
// recipe "Shakshuka" cooked for 4 portions with 351 kcal, F 22, KH 17, E 22
// per portion, planned with the estimate 324 kcal, F 21, KH 16, E 19.
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_entry_recipe_links.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/recipe_estimate.dart';
import 'package:yamt/features/inventory/domain/recipe_plan_links.dart';
import 'package:yamt/features/inventory/domain/recipe_plan_values.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

/// Today of the rules: Wednesday 2026-12-23, noon.
final DateTime planToday = DateTime(2026, 12, 23, 12);

/// Noon of the day [day] of December 2026, or at [hour].
DateTime dec(int day, [int hour = 12]) => DateTime(2026, 12, day, hour);

const List<String> shakshukaLines = ['1 Zwiebel', '4 Eier'];

/// The recipe [id] with the estimate 324 kcal (F 21, KH 16, E 19) for 4
/// portions; `estimate: false` gives none.
PreparedMeal recipeOf({
  String id = 'shakshuka',
  String name = 'Shakshuka',
  List<String> lines = shakshukaLines,
  int portions = 4,
  bool estimate = true,
}) => PreparedMeal(
  id: id,
  name: name,
  totalPortions: portions,
  remainingPortions: portions,
  totalKcal: 0,
  totalProtein: 0,
  totalCarbs: 0,
  totalFat: 0,
  createdAt: dec(1),
  updatedAt: dec(1),
  components: const [],
  recipeIngredients: lines,
  recipeEstimate: estimate
      ? RecipeEstimate(
          kcal: 324,
          protein: 19,
          carbs: 16,
          fat: 21,
          portions: portions,
          linesKey: recipeLinesKey(lines),
          createdAt: dec(1),
        )
      : null,
);

/// A Vorlage: a saved meal without recipe lines.
PreparedMeal vorlageOf(String id) => recipeOf(id: id, lines: const []);

/// A meal of the Vorrat that a cooking made, [left] portions of [portions]
/// left, [kcal] in total.
PreparedMeal mealOf(
  String id, {
  int portions = 4,
  num? left,
  double kcal = 1404,
  double? protein,
  double? carbs,
  double? fat,
  List<String> pending = const [],
}) => PreparedMeal(
  id: id,
  name: 'Shakshuka',
  totalPortions: portions,
  remainingPortions: left ?? portions,
  totalKcal: kcal,
  totalProtein: protein ?? kcal * 88 / 1404,
  totalCarbs: carbs ?? kcal * 68 / 1404,
  totalFat: fat ?? kcal * 88 / 1404,
  createdAt: dec(20),
  updatedAt: dec(20),
  components: const [],
  pendingRecipeIngredients: pending,
);

/// The last cooking of a recipe that made [meals] (portions of each given),
/// cooked for [runPortions], with [kcal] in total. Macros not given are those
/// of the Shakshuka: F 88, KH 68, E 88 per 1404 kcal.
RecipeLastCook cookOf({
  required DateTime cookedAt,
  String recipeId = 'shakshuka',
  String? versionId,
  String cookingId = 'c1',
  List<(String, int, bool)> meals = const [('m1', 4, false)],
  int? runPortions = 4,
  double? kcal = 1404,
  double? protein,
  double? carbs,
  double? fat,
}) => RecipeLastCook(
  recipeId: recipeId,
  versionId: versionId,
  cookedAt: cookedAt,
  cookingId: cookingId,
  runPortions: runPortions,
  meals: [
    for (final (id, portions, inPieces) in meals)
      RecipeLastCookMeal(mealId: id, portions: portions, inPieces: inPieces),
  ],
  total: NutritionFacts(
    kcal: kcal,
    protein: protein ?? (kcal ?? 0) * 88 / 1404,
    carbs: carbs ?? (kcal ?? 0) * 68 / 1404,
    fat: fat ?? (kcal ?? 0) * 88 / 1404,
  ),
  lines: const [],
);

/// An unticked plan of one portion of `recipeId`, made at [madeAt] with the
/// estimate, for the day [loggedAt].
CalorieEntry planOf(
  String id,
  DateTime loggedAt, {
  MealType mealType = MealType.dinner,
  String recipeId = 'shakshuka',
  String? versionId,
  DateTime? madeAt,
  double kcal = 324,
}) => newRecipePlan(
  id: id,
  recipe: recipeOf(id: recipeId),
  versionId: versionId,
  values: (
    facts: NutritionFacts(kcal: kcal, protein: 19, carbs: 16, fat: 21),
    estimated: true,
    atLeast: const {},
  ),
  mealType: mealType,
  loggedAt: loggedAt,
  now: madeAt ?? dec(15),
);

/// What [relinkRecipePlans] gives, merged into [plans] by id.
class Relinked {
  const new(this.changed, this.plans);

  /// The plans the run asked to write.
  final List<CalorieEntry> changed;

  /// All plans after the run.
  final List<CalorieEntry> plans;

  CalorieEntry operator [](String id) =>
      plans.singleWhere((plan) => plan.id == id);

  /// The ids of the plans that are linked to a meal or a cooking.
  Set<String> get linked => {
    for (final plan in plans)
      if (plan.isRecipePlanLinked) plan.id,
  };
}

/// Runs the rules on [plans] once.
Relinked relink(
  List<CalorieEntry> plans, {
  List<RecipeLastCook> cooks = const [],
  List<PreparedMeal> meals = const [],
  List<PreparedMeal>? templates,
  DateTime? today,
}) {
  final changed = relinkRecipePlans(
    plans: plans,
    lastCooks: cooks,
    meals: meals,
    templates: templates ?? [recipeOf()],
    versions: const [],
    today: today ?? planToday,
  );
  final byId = {for (final plan in changed) plan.id: plan};
  return Relinked(changed, [for (final plan in plans) byId[plan.id] ?? plan]);
}
