import 'dart:developer' show log;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_receipt_manual_product_models.dart';
import 'package:yamt/features/inventory/presentation/controllers/'
    'manual_product_save_controller.dart';
import 'package:yamt/features/inventory/presentation/models/'
    'inventory_manual_product_save_outcome.dart';
import 'package:yamt/features/inventory/presentation/widgets/'
    'inventory_manual_missing_barcode_dialog.dart';
import 'package:yamt/l10n/app_localizations.dart';

const _inventoryManualProductSaveLogName = 'InventoryManualProductSaveFlow';

/// Saves edited manual product result using inventory persistence rules: asks
/// for a missing barcode, then lets [ManualProductSaveController.save] write
/// the item and the shared catalog product.
///
/// [adjustItem] changes the built item before its only write, for example to
/// size it to the eaten amount. Without [addToInventory], the item is only
/// built and returned, for a plan: the shared catalog still learns the
/// product, but the Vorrat does not get it. Without [asksForBarcode], a
/// product without a barcode is saved without one, such as one of several
/// collected foods (#940).
Future<InventoryManualProductSaveOutcome> saveManualProductResultToInventory({
  required BuildContext context,
  required ProviderContainer container,
  required AppLocalizations l10n,
  required InventoryReceiptManualProductResult result,
  InventoryItem Function(InventoryItem item)? adjustItem,
  bool addToInventory = true,
  bool asksForBarcode = true,
}) async {
  try {
    // A meal the AI estimated has no package barcode to ask for (#701).
    final promptResult =
        !asksForBarcode ||
            result.skipMissingBarcodePrompt ||
            result.item.staysPrivate
        ? _ManualBarcodePromptResult(
            item: result.item,
            barcode: result.item.normalizedBarcode,
          )
        : await _resolveMissingBarcode(context, result.item);
    if (!context.mounted || promptResult == null) {
      return const InventoryManualProductSaveOutcome.canceled();
    }
    return await container
        .read(manualProductSaveControllerProvider.notifier)
        .save(
          result: result,
          item: promptResult.item,
          barcode: promptResult.barcode,
          storeName: l10n.inventoryManualAddStoreName,
          adjustItem: adjustItem,
          addToInventory: addToInventory,
          isWanted: () => context.mounted,
        );
  } on Object catch (error, stackTrace) {
    log(
      'Failed to save manual product result.',
      name: _inventoryManualProductSaveLogName,
      error: error,
      stackTrace: stackTrace,
    );
    return const InventoryManualProductSaveOutcome.failed();
  }
}

/// "Erstellen" in the product editor: the shared catalog learns a product with
/// a barcode at once, see [ManualProductSaveController.shareCreated].
void shareCreatedManualProduct({
  required ProviderContainer container,
  required InventoryReceiptManualProductResult result,
}) => container
    .read(manualProductSaveControllerProvider.notifier)
    .shareCreated(result);

Future<_ManualBarcodePromptResult?> _resolveMissingBarcode(
  BuildContext context,
  InventoryItem item,
) async {
  final currentBarcode = item.normalizedBarcode;
  if (currentBarcode != null) {
    return _ManualBarcodePromptResult(item: item, barcode: currentBarcode);
  }

  final enteredBarcode = await showInventoryManualAddMissingBarcodeDialog(
    context: context,
  );
  if (!context.mounted || enteredBarcode == null) {
    return null;
  }
  if (enteredBarcode.isEmpty) {
    return _ManualBarcodePromptResult(item: item, barcode: null);
  }

  final updatedItem = item.copyWith(barcode: enteredBarcode);
  return _ManualBarcodePromptResult(
    item: updatedItem,
    barcode: updatedItem.normalizedBarcode,
  );
}

class _ManualBarcodePromptResult {
  const new({required this.item, required this.barcode});

  final InventoryItem item;
  final String? barcode;
}
