import 'dart:async';
import 'dart:developer' show log;

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/utils/product_image_url.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/application/'
    'inventory_manual_add_product_factory.dart';
import 'package:yamt/features/inventory/application/'
    'manual_product_catalog_service.dart';
import 'package:yamt/features/inventory/domain/food_sharing.dart';
import 'package:yamt/features/inventory/domain/global_food_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_receipt_manual_product_models.dart';
import 'package:yamt/features/inventory/presentation/controllers/'
    'inventory_items_controller.dart';
import 'package:yamt/features/inventory/presentation/models/'
    'inventory_manual_product_save_outcome.dart';

part 'manual_product_save_controller.g.dart';

const _itemIds = Uuid();
const _globalFoodItemIds = Uuid();
const _controllerLogName = 'ManualProductSaveController';

/// Saves a product that the cook picked or made, with its barcode settled:
/// the Vorrat item, and the shared catalog product in the background.
@riverpod
class ManualProductSaveController extends _$ManualProductSaveController {
  @override
  FutureOr<void> build() {}

  /// Builds the item and the shared catalog product for [item] with
  /// [barcode], adds the item to the Vorrat, and writes the catalog product
  /// in the background; only once the catalog has it, the Vorrat item points
  /// at it (#806). A failed catalog write is logged, and the item keeps its
  /// pending id.
  ///
  /// [adjustItem] changes the built item before its only write, for example
  /// to size it to the eaten amount. Without [addToInventory], the item is
  /// only built and returned, for a plan: the shared catalog still learns the
  /// product, but the Vorrat does not get it. Returns `failed` when the Vorrat
  /// rejects the item; nothing is shared then.
  ///
  /// The Vorrat controller, and with it its write queue, and this controller
  /// stay alive until the item and its catalog link are written. When
  /// [isWanted] says no once the Vorrat has loaded, nothing is written and
  /// the save is `canceled`.
  Future<InventoryManualProductSaveOutcome> save({
    required InventoryReceiptManualProductResult result,
    required InventoryItem item,
    required String? barcode,
    required String storeName,
    InventoryItem Function(InventoryItem item)? adjustItem,
    bool addToInventory = true,
    bool Function()? isWanted,
  }) async {
    final link = ref.keepAlive();
    final now = ref.read(clockProvider)();
    final inventoryReady = Completer<void>();
    final inventory = addToInventory
        ? ref.listen(inventoryItemsProvider, (_, next) {
            if (next is! AsyncLoading && !inventoryReady.isCompleted) {
              inventoryReady.complete();
            }
          }, fireImmediately: true)
        : null;
    // Without a listener the writer is gone before the item is written.
    final writer = addToInventory
        ? ref.listen(inventoryItemsControllerProvider, (_, _) {})
        : null;
    try {
      if (inventory != null) {
        // An error state does not block the save.
        await inventoryReady.future;
        if (!ref.mounted) {
          return const InventoryManualProductSaveOutcome.canceled();
        }
        if (isWanted?.call() == false) {
          return const InventoryManualProductSaveOutcome.canceled();
        }
      }
      final sharing = _sharingOf(result, item, barcode);
      final globalProduct = _catalogProductOf(
        result: result,
        item: item,
        barcode: barcode,
        now: now,
        packageWeight: result.globalPackageWeight,
      );
      final builtItem = buildInventoryManualAddSavedItem(
        id: _itemIds.v4(),
        globalProduct: globalProduct,
        now: now,
        storeName: storeName,
        inventoryWeight: resolveInventoryManualAddInventoryWeight(item.weight),
        // A private food photo stays on the user's own item only.
        imageUrl: normalizeProductImageUrl(item.imageUrl),
        aiEstimated: item.aiEstimated,
        aiEstimate: item.productSnapshot.aiEstimate,
        icon: item.icon,
        genericFood: item.genericFood,
        inCatalog: sharing.catalogIdAtOnce,
      );
      final savedItem = adjustItem?.call(builtItem) ?? builtItem;
      final inventorySaved =
          inventory == null ||
          await ref
              .read(inventoryItemsControllerProvider.notifier)
              .addItem(savedItem);
      if (!ref.mounted) {
        return inventorySaved
            ? InventoryManualProductSaveOutcome.saved(savedItem)
            : const InventoryManualProductSaveOutcome.failed();
      }
      if (!inventorySaved) {
        log(
          'Inventory rejected manual product ${savedItem.id} '
          '(${savedItem.name}).',
          name: _controllerLogName,
        );
        return const InventoryManualProductSaveOutcome.failed();
      }
      if (sharing.sharesAnything) {
        unawaited(
          _share(
            product: globalProduct,
            append: sharing.catalogProduct,
            barcode: barcode,
            selectedAt: now,
            pendingItem: !sharing.catalogIdAtOnce && inventory != null
                ? savedItem
                : null,
          ),
        );
      }
      return InventoryManualProductSaveOutcome.saved(savedItem);
    } finally {
      writer?.close();
      inventory?.close();
      link.close();
    }
  }

  /// "Erstellen" in the product editor (#940): writes a product with a barcode
  /// to the shared catalog at once and records the barcode, before anything is
  /// entered. It does not wait for the writes. [save] then uses this entry,
  /// and writes it again when this write failed.
  void shareCreated(InventoryReceiptManualProductResult result) {
    final item = result.item;
    final barcode = item.normalizedBarcode;
    if (barcode == null || !_sharingOf(result, item, barcode).catalogProduct) {
      return;
    }
    final now = ref.read(clockProvider)();
    final product = _catalogProductOf(
      result: result,
      item: item,
      barcode: barcode,
      now: now,
      // The size typed in the form, also where the food is eaten at once.
      packageWeight: result.globalPackageWeight ?? item.weight,
    );
    final written = _share(
      product: product,
      append: true,
      barcode: barcode,
      selectedAt: now,
      pendingItem: null,
    );
    ref.read(createdCatalogProductsProvider).remember(product, written);
  }

  FoodSharing _sharingOf(
    InventoryReceiptManualProductResult result,
    InventoryItem item,
    String? barcode,
  ) => FoodSharing.forNewItem(
    staysPrivate: item.staysPrivate,
    requiresGlobalPersistence: result.requiresGlobalPersistence,
    picksCatalogProduct: result.selectedGlobalFoodItemId != null,
    picksExternalProduct: result.selectedProduct != null,
    hasBarcode: barcode != null,
  );

  /// The catalog product of [result]. A typed food keeps the entry that
  /// "Erstellen" wrote for it, also when its form came back without the hit
  /// it started from.
  GlobalFoodItem _catalogProductOf({
    required InventoryReceiptManualProductResult result,
    required InventoryItem item,
    required String? barcode,
    required DateTime now,
    required String? packageWeight,
  }) {
    final product = buildInventoryManualAddGlobalFoodItem(
      item: item,
      barcode: barcode,
      now: now,
      selectedProduct: result.selectedProduct,
      selectedGlobalFoodItemId: result.selectedGlobalFoodItemId,
      packageWeight: packageWeight,
      manualGlobalFoodItemId: _globalFoodItemIds.v4(),
    );
    final isTyped =
        result.selectedProduct == null &&
        result.selectedGlobalFoodItemId == null;
    final createdId = isTyped
        ? ref.read(createdCatalogProductsProvider).idOf(product)
        : null;
    return createdId == null ? product : product.copyWith(id: createdId);
  }

  /// Takes the item [itemId], which [save] just added, out of the Vorrat
  /// again, for a caller that does not use it after all. Returns whether the
  /// Vorrat deleted it.
  Future<bool> remove(String itemId) async {
    final link = ref.keepAlive();
    // Without a listener the Vorrat controller is gone before the delete is
    // written.
    final inventory = ref.listen(inventoryItemsControllerProvider, (_, _) {});
    try {
      final removed = await ref
          .read(inventoryItemsControllerProvider.notifier)
          .deleteItem(itemId);
      if (!removed) {
        log('The item $itemId stayed in the Vorrat.', name: _controllerLogName);
      }
      return removed;
    } finally {
      inventory.close();
      link.close();
    }
  }

  /// Writes [product] to the shared catalog, see
  /// [ManualProductCatalogService.share], and returns whether that worked. A
  /// product that "Erstellen" wrote already is not appended again, nor is its
  /// barcode recorded again: one made product is one vote.
  ///
  /// Only once the catalog has the product, the Vorrat item [pendingItem]
  /// points at it through [InventoryItemsController.linkToCatalog]. The
  /// diary entry or plan of the same save keeps its pending id.
  Future<bool> _share({
    required GlobalFoodItem product,
    required bool append,
    required String? barcode,
    required DateTime selectedAt,
    required InventoryItem? pendingItem,
  }) async {
    final link = ref.keepAlive();
    final inventory = pendingItem == null
        ? null
        : ref.listen(inventoryItemsControllerProvider, (_, _) {});
    try {
      // Asked before the first gap, so "Erstellen" sees the write before it.
      final isWritten = await ref
          .read(createdCatalogProductsProvider)
          .holds(product);
      if (!ref.mounted) return false;
      await ref
          .read(manualProductCatalogServiceProvider)
          .share(
            product: product,
            append: append && !isWritten,
            barcode: isWritten ? null : barcode,
            selectedAt: selectedAt,
          );
      if (pendingItem != null && ref.mounted) {
        await ref
            .read(inventoryItemsControllerProvider.notifier)
            .linkToCatalog(pendingItem, product.id);
      }
      return true;
    } on Object catch (error, stackTrace) {
      log(
        'Failed to share global product ${product.id}.',
        name: _controllerLogName,
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    } finally {
      inventory?.close();
      link.close();
    }
  }
}
