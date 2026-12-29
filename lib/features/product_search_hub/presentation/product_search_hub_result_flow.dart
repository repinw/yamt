import 'dart:developer' show log;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/application/'
    'manual_product_recent_items_service.dart';
import 'package:yamt/features/inventory/data/'
    'off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_receipt_manual_product_models.dart'
    as inventory_models;
import 'package:yamt/features/product_search_hub/domain/'
    'manual_product_eat_now_nutrition.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'manual_product_weight_input.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_barcode_direct_result.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_editor_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_entry_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_pick_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_recent_item_key.dart';
import 'package:yamt/l10n/app_localizations.dart';

const _resultFlowLogName = 'ProductSearchHubResultFlow';

/// Completes a product-search hub result selected by the user. Returns the
/// food with its edits when the user closes its page.
typedef ProductSearchHubResultCompleter =
    Future<inventory_models.InventoryReceiptManualProductResult?> Function({
      required String sourceKey,
      required inventory_models.InventoryReceiptManualProductResult result,
    });

/// Reports whether a source key is already blocked by current hub state.
typedef ProductSearchHubSourceBlocker = bool Function(String sourceKey);

/// Opens the right follow-up flow for a selected OFF product.
Future<void> editAndSaveProductSearchHubProduct({
  required BuildContext context,
  required ProductSearchHubRouteArgs args,
  required OffProductSearchResult product,
  required ProductSearchHubSourceBlocker isSourceBlocked,
  required ProductSearchHubResultCompleter completeResult,
}) async {
  final sourceKey = product.code;
  if (isSourceBlocked(sourceKey)) {
    return;
  }

  final directResult =
      _directDiaryProductResult(
        context: context,
        args: args,
        product: product,
      ) ??
      _directInventoryProductResult(
        context: context,
        args: args,
        product: product,
      );
  if (directResult != null) {
    await completeResult(sourceKey: sourceKey, result: directResult);
    return;
  }

  await _editAndSaveDraft(
    context: context,
    args: args,
    sourceKey: sourceKey,
    isSourceBlocked: isSourceBlocked,
    completeResult: completeResult,
    openEditor: (draftItem, photos) =>
        openProductSearchHubSelectedProductEditor(
          context: context,
          draftItem: draftItem,
          product: product,
          args: args,
          photos: photos,
        ),
  );
}

/// Opens the right follow-up flow for a recently selected inventory item.
Future<void> editAndSaveProductSearchHubRecentItem({
  required BuildContext context,
  required ProductSearchHubRouteArgs args,
  required InventoryItem item,
  required ProductSearchHubSourceBlocker isSourceBlocked,
  required ProductSearchHubResultCompleter completeResult,
}) async {
  final sourceKey = productSearchHubRecentItemSelectionKey(item);
  if (isSourceBlocked(sourceKey)) {
    log(
      'Ignoring recent item ${item.id}: $sourceKey is already selected or '
      'a save is running.',
      name: _resultFlowLogName,
    );
    return;
  }

  final directResult =
      _directDiaryRecentItemResult(args: args, item: item) ??
      _directInventoryRecentItemResult(args: args, item: item);
  if (directResult != null) {
    await completeResult(sourceKey: sourceKey, result: directResult);
    return;
  }

  await _editAndSaveDraft(
    context: context,
    args: args,
    sourceKey: sourceKey,
    isSourceBlocked: isSourceBlocked,
    completeResult: completeResult,
    openEditor: (draftItem, photos) => openProductSearchHubRecentItemEditor(
      context: context,
      // Without a package size the form still knows g or ml.
      draftItem: item.neverStocked
          ? draftItem.withWeightUnitWithoutPackage(item.amountUnit)
          : draftItem,
      recentItem: item.neverStocked
          ? _withoutPackage(item).copyWith(
              // A weight on the receipt line wins (K54).
              weight: args.isReceiptLine ? args.item?.weight : null,
            )
          : item,
      args: args,
      photos: photos,
    ),
  );
}

Future<void> _editAndSaveDraft({
  required BuildContext context,
  required ProductSearchHubRouteArgs args,
  required String sourceKey,
  required ProductSearchHubSourceBlocker isSourceBlocked,
  required ProductSearchHubResultCompleter completeResult,
  required Future<inventory_models.InventoryReceiptManualProductResult?>
  Function(InventoryItem draftItem, ProductSearchHubFormPhotos photos)
  openEditor,
}) async {
  if (isSourceBlocked(sourceKey)) {
    return;
  }

  final l10n = AppLocalizations.of(context)!;
  final draftItem = buildProductSearchHubDraftItem(
    l10n: l10n,
    sourceItem: args.item,
  );
  final photos = ProductSearchHubFormPhotos();
  final result = await openEditor(draftItem, photos);
  if (!context.mounted || result == null) {
    return;
  }
  // In the diary and the Vorrat a food completed in the form comes back to it
  // when its page is closed (K55). Elsewhere a row tap is as before (K29).
  if (!args.offersPlus) {
    await completeResult(sourceKey: sourceKey, result: result);
    return;
  }
  await completeProductSearchHubCreatedEntry(
    context: context,
    args: args,
    entry: ProductSearchHubEditedResult(
      sourceKey: sourceKey,
      result: result,
      photos: photos,
    ),
    complete: completeResult,
  );
}

inventory_models.InventoryReceiptManualProductResult?
_directDiaryProductResult({
  required BuildContext context,
  required ProductSearchHubRouteArgs args,
  required OffProductSearchResult product,
}) {
  if (!args.isDiary) {
    return null;
  }
  final l10n = AppLocalizations.of(context)!;
  return productSearchHubDirectDiaryProductResult(
    container: ProviderScope.containerOf(context, listen: false),
    draftItem: buildProductSearchHubDraftItem(
      l10n: l10n,
      sourceItem: args.item,
    ),
    args: args,
    product: product,
  );
}

/// A product picked for the Vorrat or for a meal goes straight to the Vorrat
/// page or the eat page, which offer the editor. A receipt line takes a hit
/// with all four values as it is; one that lacks a value opens the editor
/// (K97).
inventory_models.InventoryReceiptManualProductResult?
_directInventoryProductResult({
  required BuildContext context,
  required ProductSearchHubRouteArgs args,
  required OffProductSearchResult product,
}) {
  final fillsLine =
      args.isReceiptLine && hasRequiredEatNowNutrition(product.nutrition);
  if (!args.opensItemPageFirst && !fillsLine) {
    return null;
  }
  final l10n = AppLocalizations.of(context)!;
  return productSearchHubDirectProductResult(
    container: ProviderScope.containerOf(context, listen: false),
    draftItem: buildProductSearchHubDraftItem(
      l10n: l10n,
      sourceItem: args.item,
    ),
    product: product,
    action: inventory_models.InventoryReceiptManualProductAction.addToInventory,
  );
}

inventory_models.InventoryReceiptManualProductResult?
_directInventoryRecentItemResult({
  required ProductSearchHubRouteArgs args,
  required InventoryItem item,
}) {
  if (!args.opensItemPageFirst || !hasRequiredEatNowNutrition(item.nutrition)) {
    return null;
  }
  return productSearchHubOnePackResult(args, item);
}

/// One new package of [item], a recent food or a food of the Vorrat, for the
/// way in of [args]. Outside the diary a food made only to be eaten has none:
/// its weight was the eaten amount, so the cook is asked (K54).
inventory_models.InventoryReceiptManualProductResult
productSearchHubOnePackResult(
  ProductSearchHubRouteArgs args,
  InventoryItem item,
) {
  final pack = item.neverStocked && !args.isDiary
      ? _withoutPackage(item)
      : _onePackage(item);
  return productSearchHubDirectInventoryItemResult(
    item: pack,
    action: inventory_models.InventoryReceiptManualProductAction.addToInventory,
    selectedGlobalFoodItemId: manualProductRecentItemGlobalFoodItemId(item),
    globalPackageWeight: pack.weight,
  );
}

inventory_models.InventoryReceiptManualProductResult?
_directDiaryRecentItemResult({
  required ProductSearchHubRouteArgs args,
  required InventoryItem item,
}) {
  if (!args.isDiary) {
    return null;
  }
  // A recent item is an old stock entry that is usually eaten up. Eating it
  // again starts from one full package.
  return productSearchHubDirectDiaryInventoryItemResult(
    args: args,
    item: _onePackage(item),
    selectedGlobalFoodItemId: manualProductRecentItemGlobalFoodItemId(item),
    globalPackageWeight: item.weight,
  );
}

/// One full package of the recent [item]. Its old stock entry may have held
/// more packages, so the package count starts over too.
InventoryItem _onePackage(InventoryItem item) => item
    .withDerivedAmount(quantity: 1, fallbackUnit: item.amountUnit)
    .copyWith(initialQuantity: 1);

// [item] without a package size; its unit still says g or ml.
InventoryItem _withoutPackage(InventoryItem item) => item.copyWith(
  quantity: 1,
  initialQuantity: 1,
  weight: null,
  initialAmount: 0,
  currentAmount: 0,
  amountScale: 1,
  amountUnit: item.amountUnit == InventoryAmountUnit.piece
      ? null
      : item.amountUnit,
);
