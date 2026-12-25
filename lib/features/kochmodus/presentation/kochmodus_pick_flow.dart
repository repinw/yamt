import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/application/template_ingredient_unit_mapper.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/cook_line_food.dart';
import 'package:yamt/features/inventory/domain/generic_food.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/models/recipe_food_pick.dart';
import 'package:yamt/features/inventory/presentation/'
    'prepared_meal_pending_food_flow.dart';
import 'package:yamt/features/kochmodus/application/cook_pick_need.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_picker_offers.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_line_view.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_picker_row.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_view.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'product_search_hub_exceptions.dart';
import 'package:yamt/features/product_search_hub/domain/product_search_hub_mode.dart';
import 'package:yamt/features/product_search_hub/domain/recipe_guess_item.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_ai_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_editor_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_entry_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_pick_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_recipe_food_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_result_flow.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// What one way of picking gave: the `picked` food, or the `message` why not;
/// neither when the cook backed out.
typedef KochmodusPickStep = ({KochmodusPicked? picked, String? message});

const KochmodusPickStep _backedOut = (picked: null, message: null);

/// The ways of "Welches nimmst du?" that bring a food: a plain food, a brand
/// hit, a scan, an own entry, and the AI. A food new to the Vorrat goes in at
/// once; the sheet then stores it on the line.
abstract final class KochmodusPickFlow {
  const new _();

  /// What the search functions need to know of [line] of [view], which needs
  /// [need]: a line in spoons asks by weight (`cookPickNeed`). The items
  /// [kept] by the line are not offered again.
  static ProductSearchHubRouteArgs args(
    KochmodusView view,
    KochmodusLineView line, {
    required TemplateIngredientRequirement? need,
    Iterable<String> kept = const [],
  }) {
    final pick = cookPickNeed(need, line.line.conversion);
    return ProductSearchHubRouteArgs(
      mode: ProductSearchHubMode.mealFood,
      mealFoodOrder: GenericFoodOrder.raw,
      initialQuery: cookLineFoodName(line.namedText),
      ingredient: line.text,
      pieceWeight: pick.pieceWeight,
      pieceWeightEstimated: line.pieceWeightEstimated,
      ingredientUnit: pick.need?.unit.toInventoryAmountUnit(),
      ingredientNeed: pick.need?.amount,
      takesFromStock: true,
      heldItemIds: {...kochmodusHeldItemIds(view, line.id), ...kept},
    );
  }

  /// The plain food [food] tapped under [name], in the amount the line takes.
  static Future<KochmodusPickStep> plain(
    BuildContext context,
    ProductSearchHubRouteArgs args, {
    required GenericFood food,
    required String name,
  }) async {
    final pick = await pickProductSearchHubRecipeGenericFood(
      context: context,
      args: args,
      food: food,
      name: name,
    );
    if (!context.mounted) return _backedOut;
    return await _take(context, pick, name: name);
  }

  /// The brand hit [hit] tapped under [name], as the recipe search takes it.
  static Future<KochmodusPickStep> brand(
    BuildContext context,
    ProductSearchHubRouteArgs args, {
    required OffProductSearchResult hit,
    required String? name,
  }) async {
    RecipeFoodPick? pick;
    await editAndSaveProductSearchHubProduct(
      context: context,
      args: args,
      product: hit,
      isSourceBlocked: (_) => false,
      completeResult: _counting(context, args, (picked) => pick = picked),
    );
    if (!context.mounted) return _backedOut;
    return await _take(context, pick, name: name);
  }

  /// The pencil of the Vorrat food [item], which lacks a value: the editor of
  /// the search fills it in, and the filled food is the pick.
  static Future<KochmodusPickStep> fillIn(
    BuildContext context,
    ProductSearchHubRouteArgs args,
    InventoryItem item,
  ) async {
    RecipeFoodPick? pick;
    await editAndSaveProductSearchHubRecentItem(
      context: context,
      args: args,
      item: item,
      isSourceBlocked: (_) => false,
      completeResult: _counting(context, args, (picked) => pick = picked),
    );
    if (!context.mounted) return _backedOut;
    return await _take(context, pick);
  }

  // What an editor of the search does with the food it saved: asks its amount
  // and hands the pick to [onPick]. A closed amount page gives the last edit
  // back to the editor.
  static ProductSearchHubResultCompleter _counting(
    BuildContext context,
    ProductSearchHubRouteArgs args,
    ValueChanged<RecipeFoodPick?> onPick,
  ) => ({required sourceKey, required result}) async {
    final counted = await pickProductSearchHubRecipeFood(
      context: context,
      args: args,
      result: result,
    );
    onPick(counted.pick);
    return counted.pick == null ? counted.result : null;
  };

  /// "Selbst eintragen", with a barcode in [query] carried into the form.
  static Future<KochmodusPickStep> ownEntry(
    BuildContext context,
    ProductSearchHubRouteArgs args, {
    required String query,
  }) async {
    final entry = await openProductSearchHubCustomEntry(
      context: context,
      l10n: AppLocalizations.of(context)!,
      args: args,
      searchQuery: query,
    );
    if (entry == null || !context.mounted) return _backedOut;
    RecipeFoodPick? pick;
    await completeProductSearchHubCreatedEntry(
      context: context,
      args: args,
      entry: entry,
      complete: _counting(context, args, (picked) => pick = picked),
    );
    if (!context.mounted) return _backedOut;
    return await _take(context, pick);
  }

  /// The page "Mit KI schätzen" over the sheet, under [pageKey].
  static Future<KochmodusPickStep> aiPage(
    BuildContext context,
    ProductSearchHubRouteArgs args, {
    required Key pageKey,
  }) async {
    final result = await pushProductSearchHubAiPage(
      context: context,
      draftItem: buildProductSearchHubDraftItem(
        l10n: AppLocalizations.of(context)!,
        sourceItem: args.item,
      ),
      args: args,
      pageKey: pageKey,
    );
    if (result == null || !context.mounted) return _backedOut;
    final counted = await pickProductSearchHubRecipeFood(
      context: context,
      args: args,
      result: result,
    );
    if (!context.mounted) return _backedOut;
    return await _take(context, counted.pick);
  }

  /// What "Egal, irgendeins" did: the plain food of [word], else of the
  /// line's food, or an AI estimate of it, with exactly what the line needs;
  /// [word] then names the pick. A line without an amount has nothing to
  /// estimate, so it opens the page instead.
  static Future<KochmodusPickStep> guess(
    BuildContext context,
    ProductSearchHubRouteArgs args, {
    required String? word,
    required Key pageKey,
  }) async {
    final (unit, need) = (args.ingredientUnit, args.ingredientNeed);
    final food = word ?? args.initialQuery?.trim() ?? '';
    if (food.isEmpty || unit == null || need == null || need < 1) {
      return await aiPage(context, args, pageKey: pageKey);
    }
    final l10n = AppLocalizations.of(context)!;
    final line = args.ingredient ?? '';
    final ingredient = word == null ? line : cookLineWithFood(line, word);
    final found = await guessProductSearchHubRecipeFood(
      context,
      args: ProductSearchHubRouteArgs(
        mode: args.mode,
        ingredient: ingredient,
        pieceWeight: args.pieceWeight,
        pieceWeightEstimated: args.pieceWeightEstimated,
      ),
      food: food,
      description: recipeGuessDescription(food, ingredient),
      unit: unit,
      need: need,
    );
    final pick = found.pick;
    if (pick == null) {
      return (
        picked: null,
        message: switch (found.error) {
          FoodEstimateNotFoodException() => l10n.foodEstimateNotFood,
          FoodEstimateUnclearException() => l10n.foodEstimateUnclear,
          _ => l10n.foodEstimateFailed,
        },
      );
    }
    if (!context.mounted) return _backedOut;
    // Made for exactly this line: it is used up by the cooking (P19).
    return await _take(context, pick, name: word, neverStocked: true);
  }

  // The Vorrat packs of [pick], or its new food, which goes into the Vorrat
  // now, marked [neverStocked] when it is only for this cooking; the pick is
  // then called [name], else like its item.
  static Future<KochmodusPickStep> _take(
    BuildContext context,
    RecipeFoodPick? pick, {
    String? name,
    bool neverStocked = false,
  }) async {
    switch (pick) {
      case null:
        return _backedOut;
      case RecipeFoodInStock(:final items):
        return (
          picked: (
            items: items,
            name: name ?? items.first.name,
            fromStock: true,
          ),
          message: null,
        );
      case RecipeFoodNew(:final food):
        final failed = AppLocalizations.of(context)!.kochmodusFoodAddFailed;
        final container = ProviderScope.containerOf(context, listen: false);
        final added = await PreparedMealPendingFoodFlow.add(
          context,
          food,
          neverStocked: neverStocked,
        );
        if (added.canceled) return _backedOut;
        final item = added.item;
        if (item == null) return (picked: null, message: failed);
        // Nobody can take a food of a sheet that is closed or closing.
        if (!context.mounted || !(ModalRoute.of(context)?.isCurrent ?? false)) {
          await PreparedMealPendingFoodFlow.remove(container, item.id);
          return _backedOut;
        }
        return (
          picked: (items: [item], name: name ?? item.name, fromStock: false),
          message: null,
        );
    }
  }
}
