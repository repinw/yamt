import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_replenishment.dart';
import 'package:yamt/features/inventory/presentation/controllers/inventory_item_eat_controller.dart';
import 'package:yamt/features/inventory/presentation/widgets/inventory_low_stock_dialog.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The question that follows a saved eat from the Vorrat which leaves the
/// food running low.
abstract final class InventoryLowStockFlow {
  /// After a saved eat that took [amount] from [item]: asks whether the food
  /// goes on the shopping list, if that is worth asking, and puts it there
  /// on yes. The question stays on the app's navigator, so it still comes
  /// when the page of the eat has closed meanwhile.
  static Future<void> ask(
    BuildContext context,
    ProviderContainer container,
    InventoryItem item,
    int amount,
  ) => askAll(context, container, [(item, amount)]);

  /// After a saved eat that took an amount from each food of [eaten]: one
  /// question for all of them. It comes when any of them is worth asking
  /// about ([InventoryItemEatController.shortageToAsk] decides, also for a
  /// food that never was stock), and on yes puts each food that is, by
  /// itself, worth asking about on the shopping list.
  static Future<void> askAll(
    BuildContext context,
    ProviderContainer container,
    List<(InventoryItem, int)> eaten,
  ) async {
    // Taken before the first wait: the page of [context] may be gone after.
    final navigator = Navigator.of(context, rootNavigator: true);
    final messenger = ScaffoldMessenger.of(context);
    final failure = AppLocalizations.of(context)!.shoppingListAddFailedError;
    final asking = <InventoryLowStockFood>[];
    try {
      for (final (item, amount) in eaten) {
        final shortage = await container
            .read(inventoryItemEatControllerProvider.notifier)
            .shortageToAsk(item, amount, alsoEaten: eaten);
        // One entry for the food, however many of its packs the meal used.
        if (shortage != null &&
            !asking.any((other) => isSameInventoryFood(other.item, item))) {
          asking.add((item: item, shortage: shortage));
        }
      }
    } on Object catch (error, stackTrace) {
      // The eat is saved; a failed look at the stock is no news to the user.
      developer.log(
        'Could not tell whether the Vorrat is low.',
        name: 'InventoryLowStockFlow',
        error: error,
        stackTrace: stackTrace,
      );
      return;
    }
    if (asking.isEmpty || !navigator.mounted) return;
    if (!await showInventoryLowStockDialog(navigator.context, asking)) return;
    try {
      for (final (:item, shortage: _) in asking) {
        // Read again: the controller may be gone while the question was open.
        await container
            .read(inventoryItemEatControllerProvider.notifier)
            .addToShoppingList(item);
      }
    } on Object catch (error, stackTrace) {
      developer.log(
        'Could not put the food on the shopping list.',
        name: 'InventoryLowStockFlow',
        error: error,
        stackTrace: stackTrace,
      );
      messenger.showAppSnackBar(failure, tone: AppSnackBarTone.error);
    }
  }
}
