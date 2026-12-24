import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/kitchen_utensils/application/kitchen_utensil_list_provider.dart';
import 'package:yamt/features/kitchen_utensils/domain/kitchen_utensil.dart';
import 'package:yamt/features/kochmodus/application/cook_recipe_source.dart';
import 'package:yamt/features/kochmodus/application/cook_run_finish_service.dart';
import 'package:yamt/features/kochmodus/application/cook_takes.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_view_builder.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_view.dart';
import 'package:yamt/features/recipes/application/cook_run_providers.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';

/// What the cooking page reads besides its own run: the household's runs, the
/// Vorrat, the utensils and the recipe it cooks, and what follows from them.
class KochmodusSources {
  /// The household's runs as last read.
  List<CookRun> runs = const [];
  List<InventoryItem> _items = const [];
  List<KitchenUtensil> _utensils = const [];
  late TemplateIngredientParser _parser;
  PreparedMeal? _recipe;

  /// The Kochbuch recipe the page cooks, `null` without one.
  PreparedMeal? get recipe => _recipe;

  /// Watches every source of [target] through the page's [ref].
  void watch(Ref ref, KochmodusTarget target) {
    final runsValue = ref.watch(cookRunsProvider);
    final itemsValue = ref.watch(inventoryItemsProvider);
    final utensilsValue = ref.watch(kitchenUtensilListProvider);
    _parser = ref.watch(templateIngredientParserProvider);
    // requireValue waits for every source, so a write never shows loading.
    final read = runsValue.requireValue;
    _items = itemsValue.requireValue;
    _utensils = utensilsValue.requireValue;
    final recipeId = target.recipeIdIn(read);
    _recipe = recipeId == null
        ? null
        : ref.watch(cookRecipeTemplateProvider(recipeId)).requireValue;
    runs = read;
  }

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
    otherReservations: cookOtherReservations(runs, run.id),
    parser: _parser,
    found: found,
  );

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
    items: _items,
    otherReservations: cookOtherReservations(runs, run.id),
    holders: kochmodusItemHolders(runs, run.id),
    utensils: _utensils,
    parser: _parser,
    assignment: _recipe?.recipeAiAssignment,
    recipeWeights: _recipe?.recipeLineWeights ?? const {},
    recipeConversions: _recipe?.recipeIngredientAmountConversions ?? const {},
    recipeIcons: _recipe?.recipeLineIcons ?? const {},
  );
}
