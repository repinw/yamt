import 'dart:developer' show log;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/domain/inventory_eat_outcome.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_eat_request.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_manual_add_amount_service.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_receipt_manual_product_models.dart';
import 'package:yamt/features/inventory/presentation/controllers/'
    'inventory_item_eat_controller.dart';
import 'package:yamt/features/inventory/presentation/controllers/'
    'inventory_items_controller.dart';
import 'package:yamt/features/inventory/presentation/controllers/'
    'manual_product_save_controller.dart';
import 'package:yamt/features/inventory/presentation/'
    'inventory_manual_product_save_flow.dart';
import 'package:yamt/features/inventory/presentation/models/inventory_manual_product_save_outcome.dart';
import 'package:yamt/l10n/app_localizations.dart';

const _logName = 'InventoryManualProductEatSave';

/// Saves a found product that is eaten: it goes into the Vorrat as
/// [adjustItem] sizes it, [eat] takes it from there, and when that fails it is
/// taken out of the Vorrat again.
///
/// Asks nothing but a missing barcode, and that only with [asksForBarcode].
Future<InventoryManualProductSaveOutcome> storeAndEatManualProductResult({
  required BuildContext context,
  required ProviderContainer container,
  required AppLocalizations l10n,
  required InventoryReceiptManualProductResult result,
  required InventoryItem Function(InventoryItem item) adjustItem,
  required Future<bool> Function(InventoryItem saved) eat,
  bool asksForBarcode = true,
}) async {
  final inventorySubscription = container.listen(
    inventoryItemsControllerProvider,
    (_, _) {},
    fireImmediately: true,
  );
  try {
    final saveOutcome = await saveManualProductResultToInventory(
      context: context,
      container: container,
      l10n: l10n,
      result: result,
      adjustItem: adjustItem,
      asksForBarcode: asksForBarcode,
    );
    final savedItem = saveOutcome.item;
    if (saveOutcome.status != InventoryManualProductSaveStatus.saved ||
        savedItem == null) {
      log(
        'Manual product was not saved to inventory '
        '(status=${saveOutcome.status.name}).',
        name: _logName,
      );
      return saveOutcome;
    }

    if (!await eat(savedItem)) {
      log(
        'Eat flow for manual product ${savedItem.id} did not complete; '
        'deleting the saved inventory item.',
        name: _logName,
      );
      await container
          .read(manualProductSaveControllerProvider.notifier)
          .remove(savedItem.id);
      return const InventoryManualProductSaveOutcome.canceled();
    }
    return InventoryManualProductSaveOutcome.saved(savedItem);
  } finally {
    inventorySubscription.close();
  }
}

/// Plans [request] for the found product. A plan takes no stock, so the
/// product does not go into the Vorrat; the shared catalog still learns it.
/// Asks like [storeAndEatManualProductResult].
Future<InventoryManualProductSaveOutcome> planManualProductResult({
  required BuildContext context,
  required ProviderContainer container,
  required AppLocalizations l10n,
  required InventoryReceiptManualProductResult result,
  required InventoryItemEatRequest request,
  required InventoryItem Function(InventoryItem item) adjustItem,
  bool asksForBarcode = true,
}) async {
  final built = await saveManualProductResultToInventory(
    context: context,
    container: container,
    l10n: l10n,
    result: result,
    adjustItem: adjustItem,
    addToInventory: false,
    asksForBarcode: asksForBarcode,
  );
  final item = built.item;
  if (built.status != InventoryManualProductSaveStatus.saved || item == null) {
    return built;
  }
  final InventoryEatOutcome outcome;
  try {
    outcome = await container
        .read(inventoryItemEatControllerProvider.notifier)
        .planNew(item: item, request: request);
  } on Object catch (error, stackTrace) {
    log(
      'Failed to save the plan for ${item.name}.',
      name: _logName,
      error: error,
      stackTrace: stackTrace,
    );
    return const InventoryManualProductSaveOutcome.planFailed(
      InventoryEatFailure.notSaved,
    );
  }
  return switch (outcome) {
    InventoryEatPlanned(:final entries) =>
      InventoryManualProductSaveOutcome.planned(entries),
    InventoryEatFailed(:final failure) =>
      InventoryManualProductSaveOutcome.planFailed(failure),
    InventoryEatLogged() || InventoryEatNeedsEditor() => throw StateError(
      'A plan never logs or needs the editor.',
    ),
  };
}

/// [item] sized to the eaten amount of [request]. It is made only to be
/// eaten: no stock, so never a used-up food.
InventoryItem eatenManualProductItem(
  InventoryItem item,
  InventoryItemEatRequest request,
) => resizeInventoryManualAddItemToConsumedAmount(
  item: item,
  inventoryAmount: request.inventoryAmount,
).copyWith(neverStocked: true);
