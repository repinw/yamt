import 'dart:developer' show log;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/eat_selection.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_consumption.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_item_eat_request.dart';
import 'package:yamt/features/inventory/presentation/controllers/inventory_item_eat_controller.dart';
import 'package:yamt/features/inventory/presentation/controllers/inventory_items_controller.dart';
import 'package:yamt/features/inventory/presentation/'
    'inventory_item_eat_flow.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Complete inventory manual-add eat flow.
Future<bool> completeInventoryManualAddEatFlow({
  required BuildContext context,
  required InventoryItem item,
  required InventoryItemEatRequest request,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final maxAmount = consumableInventoryAmount(item);
  if (maxAmount == null ||
      request.inventoryAmount < 1 ||
      request.inventoryAmount > maxAmount) {
    log(
      'Manual-add eat amount ${request.inventoryAmount} is outside the '
      'consumable amount $maxAmount of item ${item.id}.',
      name: 'InventoryManualAddEatFlow',
    );
    showInventoryManualAddSnackBar(
      context: context,
      message: l10n.inventoryItemActionFailed,
    );
    return false;
  }

  final container = ProviderScope.containerOf(context, listen: false);
  final inventorySubscription = container.listen(
    inventoryItemsProvider.future,
    (previous, next) {},
    fireImmediately: true,
  );
  // The writer stays until the eat is saved.
  final writerSubscription = container.listen(
    inventoryItemsControllerProvider,
    (_, _) {},
  );
  try {
    final inventoryReady = inventorySubscription.read();
    final inventoryController = container.read(
      inventoryItemsControllerProvider.notifier,
    );
    final eating = container.read(inventoryItemEatControllerProvider.notifier);
    await inventoryReady;
    if (!context.mounted) {
      return false;
    }

    final pendingConsumption = await inventoryController
        .stagePendingConsumption(item.id, request.inventoryAmount);
    if (pendingConsumption == null) {
      log(
        'Could not stage consumption of ${request.inventoryAmount} for item '
        '${item.id}.',
        name: 'InventoryManualAddEatFlow',
      );
      if (context.mounted) {
        showInventoryManualAddSnackBar(
          context: context,
          message: l10n.inventoryItemActionFailed,
        );
      }
      return false;
    }
    if (!context.mounted) {
      await eating.discard(pendingConsumption.id);
      return false;
    }

    final entry = await InventoryItemEatFlow.complete(
      context: context,
      container: container,
      item: item,
      request: request,
      pending: pendingConsumption,
    );
    return entry != null;
  } on Object catch (error, stackTrace) {
    log(
      'Manual-add eat flow failed while preparing inventory controller.',
      name: 'InventoryManualAddEatFlow',
      error: error,
      stackTrace: stackTrace,
    );
    if (context.mounted) {
      showInventoryManualAddSnackBar(
        context: context,
        message: l10n.inventoryItemActionFailed,
      );
    }
    return false;
  } finally {
    writerSubscription.close();
    inventorySubscription.close();
  }
}

/// Builds eat request from generic AI/manual selection.
InventoryItemEatRequest? inventoryManualAddEatRequestFromSelection(
  EatSelection? selection,
) {
  if (selection == null) {
    return null;
  }
  return InventoryItemEatRequest(
    inventoryAmount: selection.inventoryAmount,
    loggedAt: selection.loggedAt,
    mealType: selection.mealType,
  );
}

/// Shows manual add snackbar.
void showInventoryManualAddSnackBar({
  required BuildContext context,
  required String message,
}) {
  ScaffoldMessenger.of(context)
      .showAppSnackBar(message, tone: AppSnackBarTone.error);
}
