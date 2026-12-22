import 'dart:developer' show log;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/domain/inventory_amount_parser.dart';
import 'package:yamt/features/inventory/domain/inventory_eat_outcome.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_eat_request.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_receipt_manual_product_models.dart';
import 'package:yamt/features/inventory/presentation/controllers/'
    'inventory_item_eat_controller.dart';
import 'package:yamt/features/inventory/presentation/'
    'inventory_manual_product_eat_save_flow.dart';
import 'package:yamt/features/inventory/presentation/models/inventory_manual_product_save_outcome.dart';
import 'package:yamt/l10n/app_localizations.dart';

const _logName = 'InventoryCollectedEatFlow';

/// Eats or plans one of several foods collected in the product search (#940):
/// a found product, saved as a single pick of it is, without any question and
/// without a message. [request] takes the item's amount in [unit], g or ml.
/// Returns whether it was saved.
Future<bool> eatCollectedProduct({
  required BuildContext context,
  required ProviderContainer container,
  required AppLocalizations l10n,
  required InventoryReceiptManualProductResult result,
  required InventoryItemEatRequest request,
  required InventoryAmountUnit unit,
}) async {
  // A product without a package size in this unit counts the eaten amount.
  InventoryItem sized(InventoryItem item) => eatenManualProductItem(
    item.amountUnit == unit
        ? item
        : item.withResolvedAmount(
            weight: '${request.inventoryAmount} ${unit.code}',
            parsedAmount: InventoryAmountParseResult(
              amount: request.inventoryAmount,
              unit: unit,
            ),
          ),
    request,
  );

  final eating = container.read(inventoryItemEatControllerProvider.notifier);
  if (eating.isPlan(request)) {
    final outcome = await planManualProductResult(
      context: context,
      container: container,
      l10n: l10n,
      result: result,
      request: request,
      adjustItem: sized,
      asksForBarcode: false,
    );
    return outcome.status == InventoryManualProductSaveStatus.planned;
  }
  final outcome = await storeAndEatManualProductResult(
    context: context,
    container: container,
    l10n: l10n,
    result: result,
    adjustItem: sized,
    eat: (saved) =>
        _eatQuietly(container: container, item: saved, request: request),
    asksForBarcode: false,
  );
  return outcome.status == InventoryManualProductSaveStatus.saved;
}

/// Eats or plans a collected food from the Vorrat item [pack], as eating it
/// from the Vorrat does, but without asking and without a message. Returns
/// whether it was saved.
Future<bool> eatCollectedStock({
  required ProviderContainer container,
  required InventoryItem pack,
  required InventoryItemEatRequest request,
}) async {
  final stock = await container
      .read(inventoryItemEatControllerProvider.notifier)
      .shownStock(pack.id);
  if (stock == null) {
    log('The pack ${pack.id} is gone.', name: _logName);
    return false;
  }
  return await _eatQuietly(container: container, item: stock, request: request);
}

Future<bool> _eatQuietly({
  required ProviderContainer container,
  required InventoryItem item,
  required InventoryItemEatRequest request,
}) async {
  try {
    final outcome = await container
        .read(inventoryItemEatControllerProvider.notifier)
        .eat(item: item, request: request);
    switch (outcome) {
      case InventoryEatLogged() || InventoryEatPlanned():
        return true;
      case InventoryEatNeedsEditor(:final cancel):
        await cancel();
        log('The eat of ${item.id} needs the editor.', name: _logName);
        return false;
      case InventoryEatFailed(:final failure):
        log('The eat of ${item.id} failed: ${failure.name}.', name: _logName);
        return false;
    }
  } on Object catch (error, stackTrace) {
    log(
      'Failed to eat ${item.id}.',
      name: _logName,
      error: error,
      stackTrace: stackTrace,
    );
    return false;
  }
}
