import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/domain/generic_food.dart';
import 'package:yamt/features/inventory/domain/generic_food_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_eat_request.dart';
import 'package:yamt/features/inventory/domain/inventory_plan_pack.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_receipt_manual_product_models.dart';
import 'package:yamt/features/inventory/presentation/inventory_stock_amount_flow.dart';
import 'package:yamt/features/inventory/presentation/models/recipe_food_pick.dart';
import 'package:yamt/features/product_search_hub/domain/recipe_full_pack.dart';
import 'package:yamt/features/product_search_hub/domain/recipe_guess_item.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'recipe_food_guess_controller.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_editor_flow.dart';
import 'package:yamt/l10n/app_localizations.dart';

const _recipeFoodIds = Uuid();

/// The packs of the Vorrat that hold the product with [barcode] and have
/// something left for the line (not `ProductSearchHubRouteArgs.heldItemIds`),
/// opened ones first, when the recipe pick of [args] takes Vorrat foods; else
/// none.
List<InventoryItem> productSearchHubStockPacks(
  BuildContext context,
  ProductSearchHubRouteArgs args,
  String? barcode,
) {
  if (!args.takesFromStock) return const [];
  // The recipe page watches the Vorrat, so its items are here.
  final items = ProviderScope.containerOf(
    context,
    listen: false,
  ).read(inventoryItemsProvider).value;
  return [
    for (final pack in inventoryPacksWithBarcode(barcode, items ?? const []))
      if (!args.heldItemIds.contains(pack.id)) pack,
  ];
}

/// Completes a food picked for the recipe line of [args], the way the diary
/// takes a found product: a product that the Vorrat holds already (same
/// barcode) comes back as those Vorrat packs while they have something left
/// for the line ([productSearchHubStockPacks]). Any other product is a new
/// pack: with a package size one full pack without a page; only without one
/// the amount page asks how much is at home.
///
/// Returns the pick, null when the cook closed the page; `result` then holds
/// the last edit.
Future<({RecipeFoodPick? pick, InventoryReceiptManualProductResult result})>
pickProductSearchHubRecipeFood({
  required BuildContext context,
  required ProductSearchHubRouteArgs args,
  required InventoryReceiptManualProductResult result,
}) async {
  final packs = productSearchHubStockPacks(context, args, result.item.barcode);
  if (packs.isNotEmpty) return (pick: RecipeFoodInStock(packs), result: result);
  final full = recipeFullPackAmount(result.item, args.ingredientUnit);
  final counted = full != null
      ? (item: result.item, amount: full)
      : await countInventoryStockForRecipe(
          context,
          item: result.item,
          lineUnit: args.ingredientUnit,
          need: args.ingredientNeed,
          pieceWeight: args.pieceWeight,
        );
  if (counted == null) return (pick: null, result: result);
  // A recent item keeps the id of its stock item; the pack is a new one.
  final item = counted.item.copyWith(id: _recipeFoodIds.v4());
  final RecipeFoodPick pick = RecipeFoodNew((
    result: result.withItem(item),
    // A stock count has no day and meal; only the amount counts.
    request: InventoryItemEatRequest(
      inventoryAmount: counted.amount,
      loggedAt: DateTime.now(),
      mealType: MealType.snack,
    ),
  ));
  return (pick: pick, result: result);
}

/// The pick of the plain [food] that the cook tapped in the search for the
/// recipe line of [args], under [name], the name its row showed (K44): the
/// amount the line takes of it (GF14). When the app cannot know it, the cook
/// is asked as for a product without a package size, never the AI.
///
/// Returns null when the cook closes that question.
Future<RecipeFoodPick?> pickProductSearchHubRecipeGenericFood({
  required BuildContext context,
  required ProductSearchHubRouteArgs args,
  required GenericFood food,
  required String name,
}) async {
  final (unit, need) = (args.ingredientUnit, args.ingredientNeed);
  final amount = unit == null || need == null || need < 1
      ? null
      : ProviderScope.containerOf(context, listen: false)
            .read(recipeFoodGuessControllerProvider.notifier)
            .lineAmount(
              food: food,
              ingredient: args.ingredient ?? '',
              unit: unit,
              need: need,
              pieceWeight: args.pieceWeight,
              pieceWeightEstimated: args.pieceWeightEstimated,
            );
  final result = genericFoodResult(
    baseItem: buildProductSearchHubDraftItem(
      l10n: AppLocalizations.of(context)!,
      sourceItem: args.item,
    ),
    food: food,
    name: name,
    amount: amount ?? const GenericFoodMeasure(0),
    action: args.initialManualProductAction,
  );
  if (amount != null) return _newRecipeFood(result);
  // Without a size the food is one the app cannot count, so it asks.
  final picked = await pickProductSearchHubRecipeFood(
    context: context,
    args: args,
    result: result.withItem(result.item.withResolvedAmount(weight: '')),
  );
  return picked.pick;
}

/// "Egal, irgendeins" for a picker outside the hub: the plain food of [food],
/// else an AI estimate of [description], with exactly what the line of [args]
/// needs, [need] in [unit] (`RecipeFoodGuessController.guess`). `pick` is
/// null with the `error` when the estimate failed.
Future<({RecipeFoodPick? pick, Object? error})> guessProductSearchHubRecipeFood(
  BuildContext context, {
  required ProductSearchHubRouteArgs args,
  required String food,
  required String description,
  required InventoryAmountUnit unit,
  required int need,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final container = ProviderScope.containerOf(context, listen: false);
  // Without a listener the controller is gone before the guess is done.
  final alive = container.listen(recipeFoodGuessControllerProvider, (_, _) {});
  try {
    final guess = await container
        .read(recipeFoodGuessControllerProvider.notifier)
        .guess(
          food: food,
          description: description,
          ingredient: args.ingredient ?? '',
          unit: unit,
          need: need,
          pieceWeight: args.pieceWeight,
          pieceWeightEstimated: args.pieceWeightEstimated,
        );
    return (
      pick: guess == null
          ? null
          : productSearchHubRecipeGuessPick(
              l10n: l10n,
              args: args,
              guess: guess,
              description: description,
              unit: unit,
              need: need,
            ),
      error: alive.read().error,
    );
  } finally {
    alive.close();
  }
}

/// [guessProductSearchHubRecipeFood] for an estimate that runs behind the
/// page, next to others and without their loading state
/// (`RecipeFoodGuessController.find`). A line without an amount in [args] takes
/// the whole estimated portion.
Future<({RecipeFoodPick? pick, Object? error})>
estimateProductSearchHubRecipeFood(
  BuildContext context, {
  required ProductSearchHubRouteArgs args,
  required String food,
  required String description,
  required String ingredient,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final container = ProviderScope.containerOf(context, listen: false);
  final (unit, need) = (args.ingredientUnit, args.ingredientNeed);
  // Without a listener the controller is gone before the guess is done.
  final alive = container.listen(recipeFoodGuessControllerProvider, (_, _) {});
  try {
    final found = await container
        .read(recipeFoodGuessControllerProvider.notifier)
        .find(
          food: food,
          description: description,
          ingredient: ingredient,
          unit: unit,
          need: need,
          pieceWeight: args.pieceWeight,
          pieceWeightEstimated: args.pieceWeightEstimated,
        );
    final guess = found.value;
    final portion = switch (guess) {
      RecipeEstimatedFoodGuess(:final estimate)
          when unit == null || need == null || need < 1 =>
        estimate.portionGrams.round(),
      _ => null,
    };
    return (
      pick: guess == null
          ? null
          : productSearchHubRecipeGuessPick(
              l10n: l10n,
              args: args,
              guess: guess,
              description: description,
              unit: portion == null ? unit! : InventoryAmountUnit.gram,
              need: portion ?? need!,
            ),
      error: found.error,
    );
  } finally {
    alive.close();
  }
}

/// The pick of the food [guess] for the recipe line of [args], which needs
/// [need] in [unit]: exactly that amount, as the cook's own food that never
/// goes into the shared catalog. A plain food keeps the name of the list; an
/// estimate keeps the [description] it was asked for.
RecipeFoodPick productSearchHubRecipeGuessPick({
  required AppLocalizations l10n,
  required ProductSearchHubRouteArgs args,
  required RecipeFoodGuess guess,
  required String description,
  required InventoryAmountUnit unit,
  required int need,
}) {
  final baseItem = buildProductSearchHubDraftItem(
    l10n: l10n,
    sourceItem: args.item,
  );
  final result = switch (guess) {
    RecipePlainFoodGuess(:final food, :final amount) => genericFoodResult(
      baseItem: baseItem,
      food: food,
      name: food.name,
      amount: amount,
      action: args.initialManualProductAction,
    ),
    RecipeEstimatedFoodGuess(:final estimate) =>
      InventoryReceiptManualProductResult(
        item: recipeGuessItem(
          baseItem: baseItem,
          estimate: estimate,
          description: description,
          unit: unit,
          need: need,
          pieceWeight: args.pieceWeight,
        ),
        action: args.initialManualProductAction,
        // An estimate is the cook's own food, not a product to buy (#655).
        requiresGlobalPersistence: false,
        skipMissingBarcodePrompt: true,
        confirmed: true,
      ),
  };
  return _newRecipeFood(result);
}

// The pick of the new food of [result], which the line takes whole.
RecipeFoodPick _newRecipeFood(InventoryReceiptManualProductResult result) =>
    RecipeFoodNew((
      result: result,
      // A stock count has no day and meal; only the amount counts.
      request: InventoryItemEatRequest(
        inventoryAmount: result.item.initialAmount,
        loggedAt: DateTime.now(),
        mealType: MealType.snack,
      ),
    ));
