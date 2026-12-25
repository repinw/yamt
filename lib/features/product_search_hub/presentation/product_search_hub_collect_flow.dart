import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_receipt_manual_product_models.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_row.dart';
import 'package:yamt/features/product_search_hub/domain/collected_eat.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'collected_food_builders.dart';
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
    'product_search_hub_collect_page_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_editor_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_entry_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_generic_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_pick_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_result_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_row_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_amount_sheet.dart';
import 'package:yamt/l10n/app_localizations.dart';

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
  await _collectProductSearchRow(context: context, args: args, row: row);
}

/// Collects the food of [row] with the amount the plus takes (K23, K33). The
/// plus asks in the Vorrat for a food without pack or piece (K36); the diary
/// never asks, except where the Vorrat counts a food it cannot weigh.
Future<void> _collectProductSearchRow({
  required BuildContext context,
  required ProductSearchHubRouteArgs args,
  required ProductSearchRow row,
}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final collection = container.read(
    productSearchCollectionControllerProvider.notifier,
  );
  final rowName = productSearchRowName(context, row);
  final packs = args.isDiary
      ? await collection.stockPacks(row)
      : const <InventoryItem>[];
  if (!context.mounted) return;
  // What the plus takes of an amount typed with the food (K62).
  final typed = row.typedTake;
  if (packs.isNotEmpty) {
    final amount = typed ?? collectedStockPlus(packs);
    if (amount == null) {
      return await collectProductSearchStockPage(
        context: context,
        args: args,
        packs: packs,
        rowName: rowName,
      );
    }
    final key = productSearchItemKey(packs.first);
    return collection.collect(
      collectedStockFood(key, packs, amount),
      rowName: rowName,
    );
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
      rowName: rowName,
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
    ProductSearchRecentSource(item: final pack) ||
    ProductSearchOwnPackSource(
      newPack: final pack,
    ) => productSearchHubOnePackResult(args, pack),
    // Collected above: a generic row always has its plain food.
    ProductSearchGenericSource() => throw StateError('No food: ${row.id}'),
  };
  // A hit without a barcode goes through the editor, as a tap on it does.
  if (result == null) {
    final product = (row.source as ProductSearchHitSource).hit;
    final photos = ProductSearchHubFormPhotos();
    final edited = await openProductSearchHubSelectedProductEditor(
      context: context,
      draftItem: draftItem,
      product: product,
      args: args,
      photos: photos,
    );
    if (edited == null || !context.mounted) return;
    await completeProductSearchHubCreatedEntry(
      context: context,
      args: args,
      entry: ProductSearchHubEditedResult(
        sourceKey: productSearchHubSourceKeyForResult(edited),
        result: edited,
        photos: photos,
      ),
      complete: ({required sourceKey, required result}) =>
          collectProductSearchResult(
            context: context,
            args: args,
            result: result,
            newKey: row.ownProductKey,
            rowName: rowName,
            typed: typed,
          ),
    );
    return;
  }

  final unit = row.per100Ml
      ? InventoryAmountUnit.milliliter
      : InventoryAmountUnit.gram;
  final amount =
      typed ??
      collectedPlusAmount(
        result.item,
        isDiary: args.isDiary,
        unit: unit,
        size: row.size,
      ) ??
      await showProductSearchAskSheet(
        context,
        food: result.item.name,
        unit: unit,
      );
  if (amount == null || !context.mounted) return;
  collection.collect(
    collectedNewFood(row.foodKey, result, amount),
    rowName: rowName,
  );
}
