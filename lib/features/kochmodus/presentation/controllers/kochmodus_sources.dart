import 'dart:async';

import 'package:collection/collection.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/utils/log_failure.dart';
import 'package:yamt/features/cookbook_new/application/last_time_answers.dart';
import 'package:yamt/features/cookbook_new/application/recipe_assignment_service.dart';
import 'package:yamt/features/cookbook_new/domain/cooked_recipe.dart';
import 'package:yamt/features/cookbook_new/domain/last_time.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_ingredient_lines.dart';
import 'package:yamt/features/cookbook_new/domain/running_last_time.dart';
import 'package:yamt/features/cookbook_new/domain/step_text_portions.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/application/recipe_versions.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/recipe_estimate.dart';
import 'package:yamt/features/inventory/domain/recipe_version.dart';
import 'package:yamt/features/kitchen_utensils/application/kitchen_utensil_list_provider.dart';
import 'package:yamt/features/kitchen_utensils/domain/kitchen_utensil.dart';
import 'package:yamt/features/kochmodus/application/cook_recipe_source.dart';
import 'package:yamt/features/kochmodus/application/cook_run_finish_service.dart';
import 'package:yamt/features/kochmodus/application/cook_run_start_service.dart';
import 'package:yamt/features/kochmodus/application/cook_takes.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_run_edits.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_view_builder.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_view.dart';
import 'package:yamt/features/recipes/application/cook_run_providers.dart';
import 'package:yamt/features/recipes/application/recipe_last_cook_providers.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_holds.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

/// What the cooking page reads besides its own run: the household's runs, the
/// Vorrat, the utensils and the recipe or Fassung it cooks, and what follows
/// from them.
class KochmodusSources {
  /// The household's runs as last read.
  List<CookRun> runs = const [];
  List<InventoryItem> _items = const [];
  List<KitchenUtensil> _utensils = const [];
  late TemplateIngredientParser _parser;
  PreparedMeal? _original;
  PreparedMeal? _recipe;
  RecipeVersion? _version;
  LastTimeRecipe? _lastTime;
  // The run's Fassung is deleted: its steps get no tiles.
  bool _versionGone = false;
  // The Fassungen this page asked the step assignment for.
  final _asked = <String>{};

  /// Watches every source of [target] through the page's [ref]. [shown] is the
  /// run the page shows, `null` before there is one.
  void watch(Ref ref, KochmodusTarget target, CookRun? shown) {
    final runsValue = ref.watch(cookRunsProvider);
    final itemsValue = ref.watch(inventoryItemsProvider);
    final utensilsValue = ref.watch(kitchenUtensilListProvider);
    _parser = ref.watch(templateIngredientParserProvider);
    // requireValue waits for every source, so a write never shows loading.
    final read = runsValue.requireValue;
    _items = itemsValue.requireValue;
    _utensils = utensilsValue.requireValue;
    final stored = read.firstWhereOrNull((run) => run.id == target.cookRunId);
    _watchRecipe(ref, target, target.recipeIdIn(read), stored ?? shown);
    runs = read;
  }

  // The Fassung is that of [run], of [target] only before there is one. A
  // Fassung that is not the recipe's means the Original. "Wie letztes Mal" is
  // one of the recipe's from its last cooking.
  void _watchRecipe(
    Ref ref,
    KochmodusTarget target,
    String? recipeId,
    CookRun? run,
  ) {
    final original = recipeId == null
        ? null
        : ref.watch(cookRecipeTemplateProvider(recipeId)).requireValue;
    final versionId = run != null
        ? run.versionId
        : switch (target) {
            KochmodusRecipeTarget(:final versionId) => versionId,
            _ => null,
          };
    final lastTime = original != null && versionId == lastCookVersionId
        ? _watchLastTime(ref, target, original, run)
        : null;
    final version = switch (versionId) {
      lastCookVersionId when original != null => lastTime?.version,
      _ when recipeId == null || versionId == null => null,
      _ =>
        ref
            .watch(recipeVersionsProvider(recipeId))
            .requireValue
            .firstWhereOrNull((version) => version.id == versionId),
    };
    _original = original;
    _lastTime = lastTime;
    _version = version;
    _versionGone = run?.versionId != null && version == null;
    _recipe = original == null || version == null
        ? original
        : version.applyTo(original);
    // "Wie letztes Mal" never asks the AI.
    if (_recipe case final recipe?
        when version != null && version.id != lastCookVersionId) {
      _assignSteps(ref, recipe, version.id);
    }
  }

  // "Wie letztes Mal" of [original]: as [run] started with it, and before
  // there is a run for the portions of [target] with what the cook answered on
  // the recipe page; `null` before the first cooking.
  LastTimeRecipe? _watchLastTime(
    Ref ref,
    KochmodusTarget target,
    PreparedMeal original,
    CookRun? run,
  ) {
    final last = ref
        .watch(newestRecipeLastCooksProvider)
        .requireValue[original.id];
    if (last == null) return null;
    if (run != null) return runningLastTime(original, run, last);
    return lastTimeRecipe(
      original,
      last,
      portions: switch (target) {
        KochmodusRecipeTarget(:final portions) => portions,
        _ => null,
      },
      answers: ref.watch(lastTimeAnswersStateProvider(last.cookingId)),
    );
  }

  // The portions the amounts in the step texts of [run] are written for;
  // `null` without its recipe or Fassung.
  int? _textPortions(CookRun run) {
    final original = _original;
    return original == null || _versionGone
        ? null
        : stepTextPortions(
            original: original,
            steps: run.steps,
            version: _version,
            lastTime: _lastTime,
            run: run,
          );
  }

  // Asks once for the step assignment of a Fassung that has none that fits it;
  // the answer lands on the Fassung. A failure only logs.
  void _assignSteps(Ref ref, PreparedMeal recipe, String versionId) {
    if (!recipe.needsRecipeAssignment) return;
    void failed(Object error, StackTrace stackTrace) => logFailure(
      'Failed to assign the steps of a Fassung.',
      'KochmodusSources',
      error,
      stackTrace,
    );
    ref.listen(
      recipeAssignmentServiceProvider,
      (_, service) {
        if (!_asked.add('$versionId|${recipe.recipeAssignmentRunKey}')) return;
        unawaited(
          service
              .assignRecipe(recipe, versionId: versionId)
              .then<void>((_) {}, onError: failed),
        );
      },
      onError: failed,
      fireImmediately: true,
    );
  }

  // The household's runs but [run].
  Iterable<CookRun> _others(CookRun run) =>
      runs.where((other) => other.id != run.id);

  /// The run a page of [target] starts from ([kochmodusDraft]): the recipe as
  /// its Fassung has it, without the lines that "Wie letztes Mal" leaves out.
  CookRun? draft(KochmodusTarget target, CookRunStartService start) =>
      kochmodusDraft(
        target,
        _recipe,
        _version,
        start,
        omitted: _lastTime?.omitted ?? const {},
      );

  /// [run] with [lineId] taking from [itemIds] (`refillKochmodusTakes`).
  CookRun refillTakes(
    CookRun run,
    String lineId,
    List<String> itemIds, {
    InventoryItem? found,
  }) => refillKochmodusTakes(
    run,
    lineId,
    itemIds,
    items: _items,
    otherReservations: run.isNotWeighed(lineId)
        ? reservationsOf(_others(run))
        : cookFirmTakes(_others(run)),
    parser: _parser,
    recipeWeights: _recipeWeights,
    found: found,
  );

  // The recipe's rough weights, while the run's version of it is still there.
  Map<String, RecipeLineWeight> get _recipeWeights =>
      _versionGone ? const {} : _recipe?.recipeLineWeights ?? const {};

  /// The cooking page of [run]; see [buildKochmodusView].
  KochmodusView view(
    CookRun run, {
    required bool saved,
    required bool ended,
    required int rejected,
    required bool busy,
    required bool reopened,
    required CookFinishSummary? finished,
    required KochmodusStep? tab,
    required int? guide,
  }) => buildKochmodusView(
    run: run,
    saved: saved,
    ended: ended,
    rejected: rejected,
    busy: busy,
    reopened: reopened,
    finished: finished,
    tab: tab,
    guide: guide,
    textPortions: _textPortions(run),
    items: _items,
    otherReservations: cookFirmTakes(_others(run)),
    allReservations: reservationsOf(_others(run)),
    holders: kochmodusItemHolders(runs, run.id),
    utensils: _utensils,
    parser: _parser,
    assignment: _versionGone ? null : _recipe?.recipeAiAssignment,
    recipeWeights: _recipeWeights,
    recipeConversions: _versionGone
        ? const {}
        : _recipe?.recipeIngredientAmountConversions ?? const {},
    recipeIcons: _recipe?.recipeLineIcons ?? const {},
    // Read by the place of the run's lines, so it has to fit these, not those
    // the Fassung has now.
    estimate: switch (_original) {
      final original? => cookedRecipe(
        original,
        run,
        _version,
      ).fittingRecipeEstimate,
      null => null,
    },
  );
}
