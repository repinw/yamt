import 'dart:developer' show log;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_eat_request.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_receipt_manual_product_models.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_sheet.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_rows.dart';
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
    'product_search_hub_barcode_direct_result.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_editor_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_generic_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_meal_food_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_result_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_stock_review_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_amount_sheet.dart';
import 'package:yamt/l10n/app_localizations.dart';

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

/// The plus of [row]: collects its food, or takes it out again when it is
/// collected already (S10).
Future<void> toggleProductSearchRow({
  required BuildContext context,
  required ProductSearchHubRouteArgs args,
  required ProductSearchRow row,
}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final collected = container
      .read(productSearchCollectionControllerProvider)
      .keyOf(row);
  if (collected != null) {
    return container
        .read(productSearchCollectionControllerProvider.notifier)
        .remove(collected);
  }
  await collectProductSearchRow(context: context, args: args, row: row);
}

/// Collects the food of [row] with the amount the plus takes (K23, K33). The
/// plus asks in the Vorrat for a food without pack or piece (K36); the diary
/// never asks, except where the Vorrat counts a food it cannot weigh.
Future<void> collectProductSearchRow({
  required BuildContext context,
  required ProductSearchHubRouteArgs args,
  required ProductSearchRow row,
}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final collection = container.read(
    productSearchCollectionControllerProvider.notifier,
  );
  final packs = args.isDiary
      ? await collection.stockPacks(row)
      : const <InventoryItem>[];
  if (!context.mounted) return;
  if (packs.isNotEmpty) {
    final amount = collectedStockPlus(packs);
    if (amount == null) {
      return await collectProductSearchStockPage(
        context: context,
        args: args,
        packs: packs,
      );
    }
    final key = productSearchItemKey(packs.first);
    return collection.collect(collectedStockFood(key, packs, amount));
  }

  final draftItem = buildProductSearchHubDraftItem(
    l10n: AppLocalizations.of(context)!,
    sourceItem: args.item,
  );
  if (row.genericFood case final food?) {
    return await collectProductSearchGenericRow(
      context: context,
      args: args,
      row: row,
      food: food,
    );
  }
  InventoryReceiptManualProductResult? hitResult(
    OffProductSearchResult hit,
    InventoryReceiptManualProductAction action,
  ) => productSearchHubDirectProductResult(
    container: container,
    draftItem: draftItem,
    product: hit,
    action: action,
  );
  final result = switch (row.source) {
    // The diary saves the product a single pick saves there; without the
    // whole label the plus still takes what the hit has.
    ProductSearchHitSource(:final hit) =>
      (args.isDiary
              ? hitResult(hit, InventoryReceiptManualProductAction.eatNow)
              : null) ??
          hitResult(hit, InventoryReceiptManualProductAction.addToInventory),
    ProductSearchRecentSource(:final item) => productSearchHubOnePackResult(
      item,
    ),
    ProductSearchOwnPackSource(:final packs) => productSearchHubOnePackResult(
      packs.first,
    ),
    // Collected above: a generic row always has its plain food.
    ProductSearchGenericSource() => throw StateError('No food: ${row.id}'),
  };
  // A hit without a barcode goes through the editor, as a tap on it does.
  if (result == null) {
    final product = (row.source as ProductSearchHitSource).hit;
    final edited = await openProductSearchHubSelectedProductEditor(
      context: context,
      draftItem: draftItem,
      product: product,
      args: args,
    );
    if (edited == null || !context.mounted) return;
    await collectProductSearchResult(
      context: context,
      args: args,
      result: edited,
    );
    return;
  }

  final unit = row.per100Ml
      ? InventoryAmountUnit.milliliter
      : InventoryAmountUnit.gram;
  final amount = args.isDiary
      ? CollectedMeasure(
          collectedPlusPortion(collectedPortions(result.item)),
          unit,
        )
      : collectedVorratPlus(
              result.item,
              row.size ?? parseProductSearchPackageSize(result.item.weight),
            ) ??
            await showProductSearchAskSheet(
              context,
              food: result.item.name,
              unit: unit,
            );
  if (amount == null || !context.mounted) return;
  collection.collect(collectedNewFood(row.foodKey, result, amount));
}

/// Collects a food that was picked or made on its own page (K29), with the
/// amount chosen there: the eat page in the diary, the Vorrat page in the
/// Vorrat. A result that is confirmed already, as from the AI page, joins at
/// once.
///
/// Returns the food with the edits made there when the cook closes the page,
/// else null.
Future<InventoryReceiptManualProductResult?> collectProductSearchResult({
  required BuildContext context,
  required ProductSearchHubRouteArgs args,
  required InventoryReceiptManualProductResult result,
}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final collection = container.read(
    productSearchCollectionControllerProvider.notifier,
  );
  final key = productSearchItemKey(result.item);
  var current = result;

  if (!args.isDiary) {
    if (!current.confirmed) {
      final reviewed = await reviewProductSearchHubStockResult(
        context: context,
        args: args,
        result: current,
      );
      if (reviewed == null || !context.mounted) return current;
      current = reviewed.result;
    }
    final size =
        parseProductSearchPackageSize(current.item.weight) ??
        parseProductSearchPackageSize(current.globalPackageWeight);
    collection.collect(
      collectedNewFood(key, current, collectedPageAmount(current.item, size)),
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
    );
  return null;
}

/// Opens the eat page of the first of [packs], a food of the Vorrat, and
/// collects what the cook enters there. Closing it changes nothing.
Future<void> collectProductSearchStockPage({
  required BuildContext context,
  required ProductSearchHubRouteArgs args,
  required List<InventoryItem> packs,
}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final pack = packs.first;
  final when = _whenOf(container, args);
  final request = await showInventoryItemEatSheet(
    context: context,
    item: pack,
    initialLoggedAt: when.loggedAt,
    initialMealType: when.mealType,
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
        packs,
        collectedRequestedMeasure(request, pack),
        request: request,
      ),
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
