import 'package:collection/collection.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/utils/log_failure.dart';
import 'package:yamt/features/inventory/application/recipe_last_cook_lines.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_component.dart';
import 'package:yamt/features/recipes/data/recipe_last_cook_repository.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

part 'recipe_last_cook_service.g.dart';

const _logName = 'RecipeLastCookService';

/// Records the last cooking of a recipe.
@riverpod
RecipeLastCookService recipeLastCookService(Ref ref) => RecipeLastCookService(
  repository: ref.watch(recipeLastCookRepositoryProvider),
  clock: ref.watch(clockProvider),
);

/// Keeps what the last cooking of a recipe gave. A failure never reaches the
/// caller and nothing waits for the server: it costs only these values, never
/// the meal or the stock.
class RecipeLastCookService {
  /// Creates the service.
  const new({required this._repository, required this._clock});

  final RecipeLastCookRepository _repository;
  final DateTime Function() _clock;

  /// Records [run], which ended with [meals], as the last cooking of the
  /// recipe [recipeId]. Free cooking without "Ins Kochbuch" records nothing.
  Future<void> record({
    required String recipeId,
    required CookRun run,
    required List<PreparedMeal> meals,
  }) async {
    if (run.kind == CookRunKind.free && !run.toCookbook) return;
    await _guarded(
      () => _save(
        recipeId: recipeId,
        versionId: run.versionId,
        cookingId: run.cookingId,
        runPortions: run.kind == CookRunKind.recipe ? run.portions : null,
        meals: meals,
        lines: recipeLastCookLines(run, meals),
        steps: run.steps,
        // Free cooking is written for what it made, like the recipe saved
        // from it.
        basePortions: run.kind == CookRunKind.recipe
            ? run.basePortions
            : meals.map((meal) => meal.totalPortions).sum,
      ),
    );
  }

  /// Gives the version [versionId], kept from the cooking [cookingId] of the
  /// version [cookedVersionId] of the recipe [recipeId], that cooking's record
  /// as its own: with the same meals, values, and time. Does nothing when
  /// that version's record is of another cooking by now.
  Future<void> keepAs({
    required String recipeId,
    required String? cookedVersionId,
    required String cookingId,
    required String versionId,
  }) => _guarded(() async {
    final last = await _repository.own(
      recipeId: recipeId,
      versionId: cookedVersionId,
    );
    if (last?.cookingId != cookingId) return;
    await _repository.save(last!.keptAs(versionId));
  });

  /// Records [meal] as the last cooking of the [recipe] that was saved from
  /// it without a cook run ("Gekocht" with "Ins Kochbuch").
  Future<void> recordSavedMeal({
    required PreparedMeal recipe,
    required PreparedMeal meal,
  }) => _guarded(
    () => _save(
      recipeId: recipe.id,
      versionId: null,
      cookingId: meal.id,
      runPortions: null,
      meals: [meal],
      lines: const [],
      steps: recipe.recipeInstructions,
      basePortions: recipe.totalPortions,
    ),
  );

  /// Takes over that the meal [mealId] is shared anew into [portions], in
  /// every record of the cooking that made it. Does nothing unless it is the
  /// only meal of that cooking. Call it only while
  /// nothing of the meal was eaten: the rest shared anew keeps the values.
  Future<void> changePortions({
    required String mealId,
    required int portions,
  }) => _guarded(() async {
    final changed = [
      for (final last in await _repository.loadOfMeal(mealId))
        ?last.sharedInto(mealId: mealId, portions: portions),
    ];
    await _repository.restore(changed);
  });

  Future<void> _save({
    required String recipeId,
    required String? versionId,
    required String cookingId,
    required int? runPortions,
    required List<PreparedMeal> meals,
    required List<RecipeLastCookLine> lines,
    required List<String> steps,
    required int basePortions,
  }) {
    final foods = [
      for (final meal in meals)
        for (final component in meal.components) _givenFacts(component),
    ];
    return _repository.save(
      RecipeLastCook(
        recipeId: recipeId,
        versionId: versionId,
        cookedAt: _clock().toUtc(),
        cookingId: cookingId,
        runPortions: runPortions,
        meals: [
          for (final meal in meals)
            RecipeLastCookMeal(
              mealId: meal.id,
              portions: meal.totalPortions,
              inPieces: meal.isServedInPieces,
            ),
        ],
        total: _totalOf(foods),
        atLeast: _minimumsOf(foods),
        lines: lines,
        steps: steps,
        basePortions: basePortions,
      ),
    );
  }

  Future<void> _guarded(Future<void> Function() write) async {
    try {
      await write();
    } on Object catch (error, stackTrace) {
      logFailure(
        'Failed to record the last cooking.',
        _logName,
        error,
        stackTrace,
      );
    }
  }
}

// The sum of [foods]. A nutrient that no food gives is unknown.
NutritionFacts _totalOf(List<NutritionFacts> foods) =>
    NutritionFacts.fromNutrients((nutrient) {
      final given = [for (final food in foods) ?nutrient.of(food)];
      return given.isEmpty ? null : given.sum;
    });

// The nutrients that only some of [foods] give, so their sum is a minimum;
// `null` without any. Energy and the macros count as they are.
Set<Nutrient>? _minimumsOf(List<NutritionFacts> foods) {
  final minimums = {
    for (final nutrient in const [
      Nutrient.saturatedFat,
      Nutrient.polyunsaturatedFat,
      Nutrient.sugar,
      Nutrient.fiber,
      Nutrient.salt,
    ])
      if (foods.any((food) => nutrient.of(food) != null) &&
          foods.any((food) => nutrient.of(food) == null))
        nutrient,
  };
  return minimums.isEmpty ? null : minimums;
}

// The meal counts kcal and the macros as 0 where the food's label lacks them.
NutritionFacts _givenFacts(PreparedMealComponent component) {
  final label = component.sourceItemSnapshot.nutrition;
  final facts = component.nutritionFacts;
  double? given(double? per100, double? total) =>
      per100 == null && total == 0 ? null : total;
  return NutritionFacts(
    kcal: given(label?.per100Kcal, facts.kcal),
    fat: given(label?.per100Fat, facts.fat),
    saturatedFat: facts.saturatedFat,
    polyunsaturatedFat: facts.polyunsaturatedFat,
    carbs: given(label?.per100Carbs, facts.carbs),
    sugar: facts.sugar,
    fiber: facts.fiber,
    protein: given(label?.per100Protein, facts.protein),
    salt: facts.salt,
  );
}
