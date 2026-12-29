import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/utils/no_break_space.dart';
import 'package:yamt/core/widgets/app_confirm_question.dart';
import 'package:yamt/core/widgets/app_food_picture.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_consumption.dart';
import 'package:yamt/features/inventory/domain/inventory_item_stock_changes.dart';
import 'package:yamt/features/inventory/presentation/controllers/inventory_items_controller.dart';
import 'package:yamt/features/inventory/presentation/inventory_amount_unit_l10n.dart';
import 'package:yamt/features/inventory/presentation/widgets/inventory_list/inventory_item_row/inventory_item_amount_input_dialog.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Removes a stock item: asks how much goes and reduces the stock. When
/// everything goes, or nothing is left, it asks once and deletes the item.
/// What counts is the stock left when the user confirms, also after someone
/// else took from the item meanwhile.
///
/// The dialogs open on [run]'s context. The undo snackbar goes to
/// `messenger`, which outlives that context.
abstract final class InventoryItemRemoveFlow {
  /// Runs the remove dialogs for [item]. Returns whether the item changed;
  /// false when the user cancelled, saving failed, or the item is gone.
  static Future<bool> run({
    required BuildContext context,
    required WidgetRef ref,
    required InventoryItem item,
    required ScaffoldMessengerState messenger,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    var stored = _stored(ref, item);
    if (stored == null) {
      return _fail(
        ScaffoldMessenger.of(context),
        l10n.inventoryItemActionFailed,
      );
    }
    final maxAmount = consumableInventoryAmount(stored);
    if (maxAmount != null) {
      final amount = await _promptForAmount(context, stored, maxAmount);
      if (amount == null) {
        return false;
      }
      await _afterDialog();
      if (!context.mounted) {
        return false;
      }
      stored = _stored(ref, item);
      if (stored == null) {
        return _fail(
          ScaffoldMessenger.of(context),
          l10n.inventoryItemActionFailed,
        );
      }
      if (amount < (consumableInventoryAmount(stored) ?? 0)) {
        return await _removePart(context, ref, stored, amount, messenger);
      }
    }

    final confirmed = await askConfirmation(
      context,
      title: l10n.inventoryItemRemoveQuestion(stored.name),
      deed: l10n.inventoryItemRemoveAction,
      consequence: l10n.inventoryItemRemoveConsequence,
    );
    if (!confirmed || !context.mounted) {
      return false;
    }
    return await _delete(context, ref, stored, messenger);
  }

  /// [item] as the Vorrat holds it now, or null when it is gone.
  static InventoryItem? _stored(WidgetRef ref, InventoryItem item) {
    final items = ref.read(inventoryItemsProvider);
    return items.hasValue
        ? findInventoryItem(items.requireValue, item.id)
        : item;
  }

  static Future<bool> _delete(
    BuildContext context,
    WidgetRef ref,
    InventoryItem item,
    ScaffoldMessengerState messenger,
  ) async {
    // The question gave the number its keyboard back; a deed closes it.
    FocusScope.of(context).focusedChild?.unfocus();
    final l10n = AppLocalizations.of(context)!;
    final hubMessenger = ScaffoldMessenger.of(context);
    final controller = ref.read(inventoryItemsControllerProvider.notifier);
    final deleted = await _guard(() => controller.deleteItem(item.id));
    return _report(
      hubMessenger,
      messenger,
      item: item,
      failure: l10n.inventoryItemActionFailed,
      message: (deleted ?? false)
          ? l10n.inventoryItemRemovedMessage(item.name)
          : null,
      onUndo: controller.undoLastDeletedItem,
    );
  }

  static Future<bool> _removePart(
    BuildContext context,
    WidgetRef ref,
    InventoryItem item,
    int amount,
    ScaffoldMessengerState messenger,
  ) async {
    FocusScope.of(context).focusedChild?.unfocus();
    final l10n = AppLocalizations.of(context)!;
    final hubMessenger = ScaffoldMessenger.of(context);
    final controller = ref.read(inventoryItemsControllerProvider.notifier);
    final result = await _guard(
      () => controller.throwAwayItemDetailed(item.id, amount),
    );
    return _report(
      hubMessenger,
      messenger,
      item: item,
      failure: l10n.inventoryItemActionFailed,
      message: result == null
          ? null
          : l10n.inventoryPartRemovedMessage(
              _amountText(l10n, item, result.removedAmount),
              item.name,
            ),
      onUndo: () =>
          controller.restoreConsumedItems({item.id: result!.removedAmount}),
    );
  }

  /// Shows [message] with its undo on [messenger] after a change. Without a
  /// [message], nothing changed: shows [failure] on [hubMessenger], whose page
  /// stays open. Returns whether the item changed.
  static bool _report(
    ScaffoldMessengerState hubMessenger,
    ScaffoldMessengerState messenger, {
    required InventoryItem item,
    required String? message,
    required String failure,
    required Future<bool> Function() onUndo,
  }) {
    if (message == null) {
      return _fail(hubMessenger, failure);
    }
    if (messenger.mounted) {
      messenger.showAppSnackBar(
        message,
        picture: AppFoodPicture(
          name: item.name,
          icon: item.icon,
          imageUrl: item.imageUrl,
        ),
        onUndo: onUndo,
      );
    }
    return true;
  }

  /// Shows [failure] on [hubMessenger]. Returns false: nothing changed.
  static bool _fail(ScaffoldMessengerState hubMessenger, String failure) {
    if (hubMessenger.mounted) {
      hubMessenger.showAppSnackBar(failure, tone: AppSnackBarTone.error);
    }
    return false;
  }

  static Future<int?> _promptForAmount(
    BuildContext context,
    InventoryItem item,
    int maxAmount,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final unit = item.usesAmountProgress ? item.amountUnit : null;
    final aboveMaxMessage = l10n.inventoryAmountAboveStockMessage(
      _amountText(l10n, item, maxAmount),
    );
    final takesFractions =
        unit != null &&
        inventoryAmountAllowsFractionalInput(
          unit: unit,
          scale: item.amountScale,
        );
    return showDialog<int>(
      context: context,
      builder: (context) => InventoryItemAmountInputDialog(
        title: l10n.inventoryItemRemoveAction,
        confirmLabel: l10n.inventoryItemRemoveAction,
        cancelLabel: l10n.inventoryReceiptReviewCancelAction,
        fieldLabel: l10n.inventoryReceiptReviewFieldQuantity,
        invalidAmountMessage: takesFractions
            ? l10n.inventoryAmountInvalidMessage
            : l10n.inventoryAmountInvalidWholeMessage,
        aboveMaxMessage: aboveMaxMessage,
        maxAmount: maxAmount,
        quickFillLabel: l10n.inventoryAmountDialogAllRemainingAction,
        suffixText: unit?.localizedName(l10n),
        amountUnit: unit,
        amountScale: unit == null ? 1 : item.amountScale,
      ),
    );
  }

  /// [amount] of [item]'s stored unit with the unit, such as "12 g", on one
  /// line.
  static String _amountText(
    AppLocalizations l10n,
    InventoryItem item,
    int amount,
  ) {
    final unit = item.usesAmountProgress ? item.amountUnit : null;
    final number = unit == null
        ? '$amount'
        : formatInventoryAmountValue(
            amount: amount,
            unit: unit,
            scale: item.amountScale,
          ).replaceAll(
            '.',
            NumberFormat.decimalPattern(l10n.localeName).symbols.DECIMAL_SEP,
          );
    return keepTogether(
      l10n.inventoryEatSheetAmountWithUnit(
        number,
        unit?.localizedName(l10n) ?? l10n.inventoryUnitPiece,
      ),
    );
  }

  /// Waits until the closed dialog left the tree, so the next dialog opens
  /// on a settled route.
  static Future<void> _afterDialog() async {
    await Future<void>.delayed(Duration.zero);
    await WidgetsBinding.instance.endOfFrame;
  }

  static Future<T?> _guard<T>(Future<T?> Function() action) async {
    try {
      return await action();
    } on Object catch (error, stackTrace) {
      developer.log(
        'Removing the item failed.',
        name: 'InventoryItemRemoveFlow',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }
}
