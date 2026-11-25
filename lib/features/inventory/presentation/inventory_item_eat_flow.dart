import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/presentation/calorie_entry_editor_flow.dart';
import 'package:yamt/features/inventory/domain/inventory_eat_outcome.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_consumption.dart';
import 'package:yamt/features/inventory/domain/inventory_item_eat_policy.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_item_eat_request.dart';
import 'package:yamt/features/inventory/presentation/controllers/inventory_item_eat_controller.dart';
import 'package:yamt/features/inventory/presentation/controllers/inventory_items_controller.dart';
import 'package:yamt/features/inventory/presentation/inventory_low_stock_flow.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_sheet.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_sheet_l10n.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Eats an inventory item: reserves the stock and logs the calorie entry.
class InventoryItemEatFlow {
  const new _();

  /// Should await completion.
  static bool shouldAwaitCompletion(
    InventoryItem item,
    InventoryItemEatRequest request,
  ) {
    return canDirectlySaveInventoryItemEatRequest(item, request);
  }

  /// Opens the eat sheet for [item] and logs the entered amount.
  ///
  /// Reserves the stock from [item] itself. Returns the saved entry, or null
  /// when the user cancels or saving fails.
  static Future<CalorieEntry?> eat({
    required BuildContext context,
    required InventoryItem item,
    DateTime? initialLoggedAt,
    MealType? initialMealType,
  }) async {
    final request = await showInventoryItemEatSheet(
      context: context,
      item: item,
      initialLoggedAt: initialLoggedAt,
      initialMealType: initialMealType,
    );
    if (request == null || !context.mounted) {
      return null;
    }
    return await logRequest(context: context, item: item, request: request);
  }

  /// Logs [request], an amount picked before, for [item].
  ///
  /// Reserves the stock from [item] itself. Returns the saved entry, or null
  /// when saving fails.
  static Future<CalorieEntry?> logRequest({
    required BuildContext context,
    required InventoryItem item,
    required InventoryItemEatRequest request,
  }) async {
    final container = ProviderScope.containerOf(context, listen: false);
    final pending = container
        .read(inventoryItemEatControllerProvider.notifier)
        .stage(item, request.inventoryAmount);
    if (pending == null) {
      ScaffoldMessenger.of(context).showAppSnackBar(
        AppLocalizations.of(context)!.inventoryItemActionFailed,
        tone: AppSnackBarTone.error,
      );
      return null;
    }
    return await complete(
      context: context,
      container: container,
      item: item,
      request: request,
      pending: pending,
    );
  }

  /// Reserves the stock from the inventory list and completes the eat flow.
  static Future<bool> stageAndComplete({
    required BuildContext context,
    required ProviderContainer container,
    required InventoryItem item,
    required InventoryItemEatRequest request,
  }) async {
    // Read before the await: the page's container may be gone after it.
    final eating = container.read(inventoryItemEatControllerProvider.notifier);
    final pending = await container
        .read(inventoryItemsControllerProvider.notifier)
        .stagePendingConsumption(item.id, request.inventoryAmount);
    if (pending == null) {
      return false;
    }

    if (!context.mounted) {
      await eating.discard(pending.id);
      return false;
    }

    final completion = complete(
      context: context,
      container: container,
      item: item,
      request: request,
      pending: pending,
    );

    if (shouldAwaitCompletion(item, request)) {
      await completion;
    } else {
      unawaited(completion);
    }
    return true;
  }

  /// Logs the calorie entry for [request] with its reserved [pending] stock.
  ///
  /// Saves directly when the item has enough nutrition data, and opens the
  /// calorie editor otherwise. A day after today saves a plan without stock.
  /// Returns the saved entry or plan, or null.
  static Future<CalorieEntry?> complete({
    required BuildContext context,
    required ProviderContainer container,
    required InventoryItem item,
    required InventoryItemEatRequest request,
    required PendingInventoryConsumption pending,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final eating = container.read(inventoryItemEatControllerProvider.notifier);
    try {
      final outcome = await eating.log(
        item: item,
        request: request,
        pending: pending,
      );
      switch (outcome) {
        case InventoryEatLogged(:final entry):
          if (context.mounted) {
            _showEatenSnackBar(
              context: context,
              container: container,
              entry: entry,
            );
            unawaited(
              InventoryLowStockFlow.ask(
                context,
                container,
                item,
                pending.amount,
              ),
            );
          }
          return entry;
        case InventoryEatPlanned(:final entry):
          if (context.mounted) {
            ScaffoldMessenger.of(context).showAppSnackBar(
              planSavedMessage(
                l10n,
                day: entry.loggedAt,
                today: container.read(clockProvider)(),
              ),
              onUndo: () => undoPlan(container: container, plan: entry),
            );
          }
          return entry;
        case InventoryEatFailed(:final failure):
          if (context.mounted) {
            _showError(context, failureMessage(l10n, failure));
          }
          return null;
        case InventoryEatNeedsEditor(
          :final profile,
          :final scannedSourceRef,
          :final inventoryContext,
        ):
          if (!context.mounted) {
            await eating.discard(pending.id);
            return null;
          }
          final messenger = ScaffoldMessenger.of(context);
          final edited = await showCalorieEntryEditor(
            context,
            prefilledProfile: profile,
            prefilledAmount: inventoryContext.consumedAmount,
            prefilledUnit: inventoryContext.consumedUnit,
            preselectedMealType: request.mealType,
            preselectedLoggedAt: request.loggedAt,
          );
          if (edited == null) {
            await eating.discard(pending.id);
            return null;
          }
          // Read again: the controller may be gone while the editor was open.
          final saved = await container
              .read(inventoryItemEatControllerProvider.notifier)
              .logEdited(
                entry: edited,
                pending: pending,
                inventoryContext: inventoryContext,
                scannedSourceRef: scannedSourceRef,
              );
          if (saved is! InventoryEatLogged) {
            messenger.showAppSnackBar(
              l10n.caloriesSaveFailed,
              tone: AppSnackBarTone.error,
            );
            return null;
          }
          if (context.mounted) {
            _showEatenSnackBar(
              context: context,
              container: container,
              entry: saved.entry,
            );
            unawaited(
              InventoryLowStockFlow.ask(
                context,
                container,
                item,
                pending.amount,
              ),
            );
          }
          return saved.entry;
      }
    } on Object catch (error, stackTrace) {
      developer.log(
        'Eat flow failed unexpectedly.',
        name: 'InventoryItemEatFlow',
        error: error,
        stackTrace: stackTrace,
      );
      // The service releases the stock itself; this covers a service that
      // could not even start.
      await eating.discard(pending.id);
      if (context.mounted) {
        _showError(context, l10n.inventoryItemActionFailed);
      }
      return null;
    }
  }

  /// Undoes an eat: deletes [entry] and returns its amount to the inventory.
  static Future<bool> undoEat({
    required ProviderContainer container,
    required CalorieEntry entry,
  }) => container.read(inventoryItemEatControllerProvider.notifier).undo(entry);

  /// Undoes a plan: deletes [plan].
  static Future<bool> undoPlan({
    required ProviderContainer container,
    required CalorieEntry plan,
  }) =>
      container.read(inventoryItemEatControllerProvider.notifier).unplan(plan);

  /// The message that names what failed for [failure].
  static String failureMessage(
    AppLocalizations l10n,
    InventoryEatFailure failure,
  ) => switch (failure) {
    InventoryEatFailure.noNutrition => l10n.inventoryItemActionFailed,
    InventoryEatFailure.notSaved => l10n.caloriesSaveFailed,
    InventoryEatFailure.cannotPlan => l10n.inventoryItemCannotPlan,
  };

  static void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
        .showAppSnackBar(message, tone: AppSnackBarTone.error);
  }

  static void _showEatenSnackBar({
    required BuildContext context,
    required ProviderContainer container,
    required CalorieEntry entry,
  }) {
    ScaffoldMessenger.of(context).showAppSnackBar(
      AppLocalizations.of(context)!.inventoryManualAddEatSucceeded,
      onUndo: () => undoEat(container: container, entry: entry),
    );
  }
}
