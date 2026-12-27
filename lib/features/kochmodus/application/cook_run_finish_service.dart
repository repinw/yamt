import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/inventory/application/prepared_meal_from_items.dart';
import 'package:yamt/features/inventory/application/prepared_meal_mutation_models.dart';
import 'package:yamt/features/inventory/application/recipe_last_cook_service.dart';
import 'package:yamt/features/inventory/application/template_ingredient_unit_mapper.dart';
import 'package:yamt/features/inventory/data/cooked_meal_repository.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_template_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_template_copy.dart';
import 'package:yamt/features/kitchen_utensils/data/kitchen_utensil_repository.dart';
import 'package:yamt/features/kitchen_utensils/data/'
    'kitchen_utensil_repository_contract.dart';
import 'package:yamt/features/kochmodus/application/cook_estimate_take.dart';
import 'package:yamt/features/kochmodus/application/cook_finish_check.dart';
import 'package:yamt/features/kochmodus/application/cook_pot_use.dart';
import 'package:yamt/features/kochmodus/application/cook_recipe_line.dart';
import 'package:yamt/features/kochmodus/application/cook_run_discard_service.dart';
import 'package:yamt/features/kochmodus/application/cook_run_meal.dart';
import 'package:yamt/features/kochmodus/domain/cook_pot_split.dart';
import 'package:yamt/features/recipes/data/cook_run_repository.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_holds.dart';
import 'package:yamt/features/recipes/domain/recipes_exceptions.dart';

part 'cook_run_finish_service.g.dart';

/// What "In den Vorrat legen" put into the Vorrat ("Guten Appetit!").
typedef CookFinishSummary = ({
  /// The meals, one per pot in the pots' order, with their count and whether
  /// they are served in pieces.
  List<PreparedMeal> meals,

  /// Whether free cooking also became a Kochbuch recipe.
  bool inCookbook,

  /// The recipe that was cooked, the new one of free cooking with "Ins
  /// Kochbuch"; `null` for any other free cooking.
  String? recipeId,
});

/// The end of the household's cook runs.
@riverpod
CookRunFinishService cookRunFinishService(Ref ref) => CookRunFinishService(
  runs: ref.watch(cookRunRepositoryProvider),
  inventory: ref.watch(inventoryItemRepositoryProvider),
  meals: ref.watch(cookedMealRepositoryProvider),
  templates: ref.watch(preparedMealTemplateRepositoryProvider),
  clock: ref.watch(clockProvider),
  lastCook: ref.watch(recipeLastCookServiceProvider),
  utensils: ref.watch(kitchenUtensilRepositoryProvider),
);

/// Ends a cook run with "In Vorrat": one meal per pot, the stock its lines
/// take, and the run deleted, in one batch.
class CookRunFinishService {
  /// Creates the service.
  const new({
    required this._runs,
    required this._inventory,
    required this._meals,
    required this._templates,
    required this._clock,
    required this._lastCook,
    required this._utensils,
  });

  final CookRunRepository _runs;
  final InventoryItemRepository _inventory;
  final CookedMealRepository _meals;
  final PreparedMealTemplateRepository _templates;
  final DateTime Function() _clock;
  final RecipeLastCookService _lastCook;
  final KitchenUtensilRepository _utensils;

  /// Puts the meals of the run [runId] into the Vorrat as the run and the
  /// Vorrat are now, after every change written so far.
  ///
  /// Each pot becomes the meal `<cookingId>-<potId>` ([CookRun.cookingId])
  /// with the name, count and weight the cook typed in, built from the items
  /// as they are before cooking. Its picture is [cookedMealPicture]. Each item
  /// takes what all pots take from
  /// it, once. Takes of 0 write nothing. An item the run added holds what the
  /// cook has at home, so it stays while a line holds it, also with a take of
  /// 0, and its rest stays in the Vorrat; one that no line and no other run
  /// holds any more is deleted again, as is one that never was stock
  /// (`InventoryItem.neverStocked`), made by "Nicht wiegen". Free cooking with
  /// "Ins
  /// Kochbuch" first saves the recipe `cookbook-<cookingId>` and deletes it
  /// again when the meals do not go in and the run is still there. Once the
  /// meals are in, they are the recipe's last cooking
  /// ([RecipeLastCookService.record]) and its pots are the ones used last
  /// ([rememberCookedPots]); nothing waits for either.
  ///
  /// Throws a [CookRunGoneException] when the run is gone, a [StateError]
  /// when the run has no pots chosen, "In Vorrat" has to wait
  /// ([cookFinishBlocks]) or a meal has no name, and a
  /// [PreparedMealBuildException] when an item holds too little. Nothing is
  /// written then.
  Future<CookFinishSummary> finish(String runId) async {
    await _runs.pending;
    final run = await _runs.load(runId);
    if (run == null) {
      throw CookRunGoneException(runId);
    }
    if (run.pots == null) {
      throw StateError('Cook run $runId has no pots chosen.');
    }
    final items = await _inventory.readAllForChange();
    final byId = {for (final item in items) item.id: item};
    final blocks = cookFinishBlocks(run, byId);
    if (blocks.isNotEmpty) {
      throw StateError('Cook run $runId cannot finish yet: $blocks');
    }
    final now = _clock();
    final picture = await cookedMealPicture(run, _templates);
    final filled = cookItemsWithEstimates(run, items);
    final totals = <String, int>{};
    final meals = <PreparedMeal>[];
    for (final MapEntry(key: potId, value: lines) in cookLinesByPot(
      run,
    ).entries) {
      final amounts = cookTakenAmounts(lines);
      meals.add(cookRunMeal(run, potId, amounts, filled, picture, now));
      for (final MapEntry(:key, :value) in amounts.entries) {
        totals[key] = (totals[key] ?? 0) + value;
      }
    }
    final runs = await _runs.watchAll().first;
    // "Nicht wiegen" made a food only for this cooking
    // (`InventoryItem.neverStocked`): taken from or not, it goes with it.
    final gone = untouchedAddedItemIds(
      run,
      items,
      used: {
        for (final line in run.lines)
          if (line.settlement case LineAssigned(:final takes))
            for (final take in takes)
              if (!(byId[take.itemId]?.neverStocked ?? false)) take.itemId,
      },
      runs: runs,
    );
    final given = cookStockTaken(
      run,
      byId,
      totals,
      cookFirmTakes(runs.where((other) => other.id != run.id)),
    );
    final changes = [
      for (final MapEntry(:key, :value) in given.entries)
        if (!gone.contains(key)) cookStockChange(byId[key], value),
    ];
    final inCookbook = run.kind == CookRunKind.free && run.toCookbook;
    if (inCookbook) {
      await _saveRecipe(run, meals, totals, filled, now);
    }
    try {
      await _meals.addCookedMeals(
        meals: meals,
        changes: changes,
        deleteItemIds: gone,
        happenedAt: now,
        endedRun: run,
      );
    } on Object {
      // A finish that went through meanwhile ended the run; its recipe stays.
      if (inCookbook && await _runs.load(run.id) != null) {
        await _templates.delete(_recipeId(run));
      }
      rethrow;
    }
    final recipeId = run.recipeId ?? (inCookbook ? _recipeId(run) : null);
    // Free cooking without "Ins Kochbuch" records nothing.
    unawaited(
      _lastCook.record(
        recipeId: recipeId ?? _recipeId(run),
        run: run,
        meals: meals,
      ),
    );
    unawaited(rememberCookedPots(_utensils, run, now));
    return (meals: meals, inCookbook: inCookbook, recipeId: recipeId);
  }

  // Free cooking as a Kochbuch recipe: its lines as this cooking used them
  // (cookRecipeLineText), with what all pots together took.
  Future<void> _saveRecipe(
    CookRun run,
    List<PreparedMeal> meals,
    Map<String, int> totals,
    List<InventoryItem> items,
    DateTime now,
  ) async {
    final id = _recipeId(run);
    final cooked = buildPreparedMealCreationResult(
      currentItems: items,
      preparedMealId: id,
      now: now,
      name: meals.first.name,
      imageAssetId: null,
      totalPortions: meals.fold(0, (sum, meal) => sum + meal.totalPortions),
      inputs: cookMealInputs(totals),
    ).preparedMeal;
    final byId = {for (final item in items) item.id: item};
    final texts = {
      for (final line in run.lines)
        line.id: cookRecipeLineText(run, line, byId),
    };
    final template = cooked
        .copyWith(
          recipeIngredients: [for (final line in run.lines) texts[line.id]!],
          ignoredRecipeIngredients: [
            // "Nicht wiegen" goes into the pot: it is not left out.
            for (final line in run.lines)
              if (line.settlement is LineIgnored && !run.isNotWeighed(line.id))
                texts[line.id]!,
          ],
          recipeIngredientAmountConversions: {
            for (final line in run.lines)
              if (line.conversion case final conversion?)
                texts[line.id]!: RecipeIngredientAmountConversion(
                  amountPerPiece: conversion.amountPerPiece,
                  unit: conversion.unit.toInventoryAmountUnit(),
                ),
          },
        )
        .asTemplate(id: id, now: now);
    if (!await _templates.save(template)) {
      throw StateError('The Kochbuch recipe $id was not saved.');
    }
  }
}

// The Kochbuch recipe that free cooking with "Ins Kochbuch" saves.
String _recipeId(CookRun run) => 'cookbook-${run.cookingId}';
