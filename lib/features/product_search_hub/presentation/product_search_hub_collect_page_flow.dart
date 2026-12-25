import 'dart:developer' show log;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_eat_request.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_receipt_manual_product_models.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_sheet.dart';
import 'package:yamt/features/product_search_hub/domain/collected_amount.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'collected_food_builders.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'collected_generic_food.dart';
import 'package:yamt/features/product_search_hub/domain/collected_stock.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'product_search_rules.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'product_search_collection_controller.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_meal_food_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_stock_review_flow.dart';

/// The day and meal the collected foods go to: those the cook chose, else
/// those of the way in.
({DateTime loggedAt, MealType mealType}) productSearchCollectionWhen(
  ProductSearchCollection collection,
  ProductSearchHubRouteArgs args,
  DateTime now,
) {
  final loggedAt = collection.loggedAt ?? args.preselectedLoggedAt ?? now;
  return (
    loggedAt: loggedAt,
    mealType:
        collection.mealType ??
        args.preselectedMealType ??
        MealType.defaultForDateTime(loggedAt),
  );
}

/// Collects a food that was picked or made on its own page (K29), with the
/// amount chosen there: the eat page in the diary, the Vorrat page in the
/// Vorrat. Their button says "Hinzufügen" (K52). A result that is confirmed
/// already, as from the AI page, joins at once. An AI estimate and an own
/// entry pass a [newKey] of their own, so they never replace a collected food
/// of the same name (S76). The page starts with the [typed] amount (K62).
///
/// Returns the food with the edits made there when the cook closes the page,
/// else null.
Future<InventoryReceiptManualProductResult?> collectProductSearchResult({
  required BuildContext context,
  required ProductSearchHubRouteArgs args,
  required InventoryReceiptManualProductResult result,
  String? newKey,
  String? rowName,
  CollectedMeasure? typed,
}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final collection = container.read(
    productSearchCollectionControllerProvider.notifier,
  );
  final key = newKey ?? productSearchItemKey(result.item);
  var current = result;

  if (!args.isDiary) {
    if (!current.confirmed) {
      final reviewed = await reviewProductSearchHubStockResult(
        context: context,
        args: args,
        result: current,
        collects: true,
        typed: typed,
      );
      if (reviewed == null || !context.mounted) return current;
      current = reviewed.result;
    }
    final size =
        parseProductSearchPackageSize(current.item.weight) ??
        parseProductSearchPackageSize(current.globalPackageWeight);
    // Only the AI page hands over an estimate that is confirmed already.
    final amount = collectedPageAmount(
      current.item,
      size,
      fromAiPage:
          result.confirmed && current.item.productSnapshot.aiEstimate != null,
    );
    collection.collect(
      collectedNewFood(key, current, amount),
      rowName: rowName,
    );
    return null;
  }

  if (current.eatRequest == null && current.eatSelection == null) {
    final when = _whenOf(container, args);
    final eaten = await eatProductSearchHubDiaryFood(
      context: context,
      args: args,
      result: current,
      loggedAt: when.loggedAt,
      mealType: when.mealType,
      canStore: false,
      collects: true,
      typed: typed,
    );
    if (eaten.closed || !context.mounted) return eaten.result;
    current = eaten.result;
  }
  final selection = current.eatSelection;
  final request =
      current.eatRequest ??
      InventoryItemEatRequest(
        inventoryAmount: selection!.inventoryAmount,
        loggedAt: selection.loggedAt,
        mealType: selection.mealType,
      );
  collection
    ..changeWhen(loggedAt: request.loggedAt, mealType: request.mealType)
    ..collect(
      collectedNewFood(
        key,
        current,
        collectedRequestedMeasure(request, current.item),
        request: request,
      ),
      rowName: rowName,
    );
  return null;
}

/// Opens the eat page of the first of [packs], a food of the Vorrat, and
/// collects what the cook enters there. Closing it changes nothing. With a
/// [typed] amount (K62) the page is that of the pack that holds it, and starts
/// with it.
Future<void> collectProductSearchStockPage({
  required BuildContext context,
  required ProductSearchHubRouteArgs args,
  required List<InventoryItem> packs,
  required String rowName,
  CollectedMeasure? typed,
}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final pack = typed == null
      ? packs.first
      : collectedStockPack(packs, typed.value);
  final when = _whenOf(container, args);
  final request = await showInventoryItemEatSheet(
    context: context,
    item: pack,
    initialInventoryAmount: collectedStartAmount(pack, typed),
    initialLoggedAt: when.loggedAt,
    initialMealType: when.mealType,
    collects: true,
  );
  if (request == null || !context.mounted) {
    log(
      'No amount for the pack ${pack.id}.',
      name: 'ProductSearchHubCollectFlow',
    );
    return;
  }
  container.read(productSearchCollectionControllerProvider.notifier)
    ..changeWhen(loggedAt: request.loggedAt, mealType: request.mealType)
    ..collect(
      collectedStockFood(
        productSearchItemKey(pack),
        // The save takes from the first: the pack of the page.
        [
          pack,
          for (final other in packs)
            if (other.id != pack.id) other,
        ],
        collectedRequestedMeasure(request, pack),
        request: request,
      ),
      rowName: rowName,
    );
}

({DateTime loggedAt, MealType mealType}) _whenOf(
  ProviderContainer container,
  ProductSearchHubRouteArgs args,
) => productSearchCollectionWhen(
  container.read(productSearchCollectionControllerProvider),
  args,
  container.read(clockProvider)(),
);
