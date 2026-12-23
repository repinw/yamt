import 'dart:math' show max;

import 'package:collection/collection.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/utils/log_failure.dart';
import 'package:yamt/features/inventory/application/template_ingredient_unit_mapper.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_component.dart';
import 'package:yamt/features/recipes/application/ingredient_exact_quantity.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';
import 'package:yamt/features/recipes/data/recipe_last_cook_repository.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_line_text.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';

part 'recipe_last_cook_service.g.dart';

const _logName = 'RecipeLastCookService';

typedef _Amount = ({int amount, TemplateIngredientUnit unit});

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
        // A run carries no version yet, so this is the original.
        versionId: null,
        cookingId: run.cookingId,
        runPortions: run.kind == CookRunKind.recipe ? run.portions : null,
        meals: meals,
        lines: _linesOf(run, meals),
      ),
    );
  }

  /// Records [meal] as the last cooking of the recipe [recipeId] that was
  /// saved from it without a cook run ("Gekocht" with "Ins Kochbuch").
  Future<void> recordSavedMeal({
    required String recipeId,
    required PreparedMeal meal,
  }) => _guarded(
    () => _save(
      recipeId: recipeId,
      versionId: null,
      cookingId: meal.id,
      runPortions: null,
      meals: [meal],
      lines: const [],
    ),
  );

  /// Takes over that the meal [mealId] is shared anew into [portions]. Does
  /// nothing unless it is the only meal of a last cooking. Call it only while
  /// nothing of the meal was eaten: the rest shared anew keeps the values.
  Future<void> changePortions({
    required String mealId,
    required int portions,
  }) => _guarded(() async {
    final last = await _repository.loadOfMeal(mealId);
    final changed = last?.sharedInto(mealId: mealId, portions: portions);
    if (changed != null) await _repository.save(changed);
  });

  Future<void> _save({
    required String recipeId,
    required String? versionId,
    required String cookingId,
    required int? runPortions,
    required List<PreparedMeal> meals,
    required List<RecipeLastCookLine> lines,
  }) => _repository.save(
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
      total: _totalOf(meals),
      lines: lines,
    ),
  );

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

// The sum of the foods of [meals]. A nutrient that no food gives is unknown.
NutritionFacts _totalOf(List<PreparedMeal> meals) {
  final foods = [
    for (final meal in meals)
      for (final component in meal.components) _givenFacts(component),
  ];
  double? sum(Nutrient nutrient) {
    final given = [for (final food in foods) ?nutrient.of(food)];
    return given.isEmpty ? null : given.sum;
  }

  return NutritionFacts(
    kcal: sum(Nutrient.kcal),
    fat: sum(Nutrient.fat),
    saturatedFat: sum(Nutrient.saturatedFat),
    polyunsaturatedFat: sum(Nutrient.polyunsaturatedFat),
    carbs: sum(Nutrient.carbs),
    sugar: sum(Nutrient.sugar),
    fiber: sum(Nutrient.fiber),
    protein: sum(Nutrient.protein),
    salt: sum(Nutrient.salt),
  );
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

// The lines of [run]: the recipe's lines with what became of them, and what
// the cook added to them.
List<RecipeLastCookLine> _linesOf(CookRun run, List<PreparedMeal> meals) {
  final foods = {
    for (final meal in meals)
      for (final component in meal.components)
        component.inventoryItemId: component,
  };
  // The rest of a recipe line that waited for the shopping is no new line.
  final restIds = {for (final line in run.lines) cookRestLineId(line.id)};
  final lines = <RecipeLastCookLine>[];
  // A recipe line never leaves a run, so its place among them is its place
  // in the recipe.
  var index = 0;
  for (final line in run.lines) {
    if (line.origin == CookLineOrigin.recipe) {
      lines.add(_recipeLine(run, line, ++index, foods));
    } else if (!restIds.contains(line.id) &&
        (line.settlement is LineAssigned || line.settlement is LineOpen)) {
      lines.add(RecipeLastCookLine(text: line.text));
    }
  }
  return lines;
}

RecipeLastCookLine _recipeLine(
  CookRun run,
  CookRunLine line,
  int index,
  Map<String, PreparedMealComponent> foods,
) {
  final taken = [
    if (line.settlement case LineAssigned(:final takes))
      for (final take in takes) ?foods[take.itemId],
  ];
  final changed = line.settlement is LineIgnored
      ? null
      : _changedAmount(run, line, taken);
  return RecipeLastCookLine(
    text: line.text,
    index: index,
    amount: changed?.amount,
    unit: changed?.unit,
    food: taken.isEmpty
        ? null
        : {for (final food in taken) food.name}.join(', '),
    state: switch (line.settlement) {
      LineAssigned() when line.weighed != null => RecipeLastCookLineState.taken,
      LineAssigned() => RecipeLastCookLineState.notWeighed,
      LineIgnored() => RecipeLastCookLineState.omitted,
      LineOpen() || LineShopping() => null,
    },
  );
}

// What the cook weighed or set for [line] where it differs from what its text
// says for the run's portions. Grams and ml count 1:1.
_Amount? _changedAmount(
  CookRun run,
  CookRunLine line,
  List<PreparedMealComponent> taken,
) {
  final written = cookTextIsPinch(line.text)
      ? null
      : parseIngredientExactly(
          const TemplateIngredientParser(),
          line.text,
          selectedPortions: run.portions,
          basePortions: run.basePortions,
        );
  final used = _weighedAmount(line, taken) ?? _setAmount(run, line, written);
  if (used == null) return null;
  final asWritten =
      written != null &&
      used.amount == written.amount &&
      (used.unit == TemplateIngredientUnit.piece) ==
          (written.unit == TemplateIngredientUnit.piece);
  return asWritten ? null : used;
}

// The weight, when every food taken is kept in grams or ml, so the take
// followed it; a weight of pieces is only a record.
_Amount? _weighedAmount(CookRunLine line, List<PreparedMealComponent> taken) {
  final weighed = line.weighed;
  if (weighed == null || weighed < 1 || taken.isEmpty) return null;
  final units = [
    for (final food in taken)
      if (food.sourceItemSnapshot.usesAmountProgress)
        food.sourceItemSnapshot.amountUnit?.toTemplateIngredientUnit(),
  ];
  final first = units.firstOrNull;
  if (first == null ||
      units.length < taken.length ||
      units.contains(TemplateIngredientUnit.piece)) {
    return null;
  }
  return (amount: weighed, unit: first);
}

// The amount the cook set, scaled to the run's portions.
_Amount? _setAmount(
  CookRun run,
  CookRunLine line,
  TemplateIngredientRequirement? written,
) {
  final (amount, portions) = (line.amount, line.amountPortions);
  if (amount == null || portions == null) return null;
  return (
    amount: amount > 0 ? max(1, (amount * run.portions / portions).round()) : 0,
    unit: written?.unit ?? line.amountUnit ?? TemplateIngredientUnit.gram,
  );
}
