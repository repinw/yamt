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
import 'package:yamt/features/inventory/domain/inventory_item_eat_policy.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_item_eat_request.dart';
import 'package:yamt/features/inventory/presentation/controllers/inventory_item_eat_controller.dart';
import 'package:yamt/features/inventory/presentation/inventory_low_stock_flow.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_sheet.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_sheet_l10n.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Eats an inventory item: logs the calorie entry with the stock it takes.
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
  /// Returns the saved entry, or null when the user cancels or saving fails.
  /// [asPlan] plans the amount, on [planDays] when given, else on the days
  /// picked on the sheet.
  static Future<CalorieEntry?> eat({
    required BuildContext context,
    required InventoryItem item,
    DateTime? initialLoggedAt,
    MealType? initialMealType,
    bool asPlan = false,
    List<DateTime> planDays = const [],
  }) async {
    final request = await showInventoryItemEatSheet(
      context: context,
      item: item,
      initialLoggedAt: initialLoggedAt,
      initialMealType: initialMealType,
      plansOnly: asPlan,
    );
    if (request == null || !context.mounted) {
      return null;
    }
    final days = planDays.isEmpty ? request.planDays : planDays;
    return await logRequest(
      context: context,
      item: item,
      request: request.copyWith(planDays: days),
    );
  }

  /// Logs [request], an amount picked before, for [item].
  ///
  /// Reserves the stock from [item] itself. Returns the saved entry, or null
  /// when saving fails.
  static Future<CalorieEntry?> logRequest({
    required BuildContext context,
    required InventoryItem item,
    required InventoryItemEatRequest request,
  }) => complete(
    context: context,
    container: ProviderScope.containerOf(context, listen: false),
    item: item,
    request: request,
  );

  /// Starts the eat of [request] for [item] from the item hub, its stock
  /// capped at the item as the Vorrat list shows it. Returns false when that
  /// has no stock to take, so the hub shows its failure. Waits for the eat
  /// when it saves directly, and lets the editor run alone.
  static Future<bool> startEat({
    required BuildContext context,
    required ProviderContainer container,
    required InventoryItem item,
    required InventoryItemEatRequest request,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final stock = await container
        .read(inventoryItemEatControllerProvider.notifier)
        .shownStock(item.id);
    if (stock == null || !context.mounted) {
      return false;
    }
    // Read again: the controller may be gone after the stock was read.
    final eating = container.read(inventoryItemEatControllerProvider.notifier);
    final InventoryEatOutcome outcome;
    try {
      outcome = await eating.eat(item: item, request: request, stock: stock);
    } on Object catch (error, stackTrace) {
      _logUnexpected(error, stackTrace);
      if (context.mounted) {
        _showError(context, l10n.inventoryItemActionFailed);
      }
      return true;
    }
    if (outcome case InventoryEatFailed(failure: InventoryEatFailure.noStock)) {
      return false;
    }
    if (!context.mounted) {
      await _withoutPage(outcome);
      return true;
    }
    final completion = _finish(
      context: context,
      container: container,
      item: item,
      request: request,
      outcome: outcome,
    );

    if (shouldAwaitCompletion(item, request)) {
      await completion;
    } else {
      unawaited(completion);
    }
    return true;
  }

  /// Eats [request] for [item] and reports on [context]'s page. The stock
  /// that caps the eat is [stock], or [item] itself.
  ///
  /// Saves directly when the item has enough nutrition data, and opens the
  /// calorie editor otherwise. A day after today saves a plan without stock.
  /// Returns the saved entry or plan, or null.
  static Future<CalorieEntry?> complete({
    required BuildContext context,
    required ProviderContainer container,
    required InventoryItem item,
    required InventoryItemEatRequest request,
    InventoryItem? stock,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final eating = container.read(inventoryItemEatControllerProvider.notifier);
    final InventoryEatOutcome outcome;
    try {
      outcome = await eating.eat(item: item, request: request, stock: stock);
    } on Object catch (error, stackTrace) {
      _logUnexpected(error, stackTrace);
      if (context.mounted) {
        _showError(context, l10n.inventoryItemActionFailed);
      }
      return null;
    }
    if (!context.mounted) {
      return await _withoutPage(outcome);
    }
    return await _finish(
      context: context,
      container: container,
      item: item,
      request: request,
      outcome: outcome,
    );
  }

  static Future<CalorieEntry?> _finish({
    required BuildContext context,
    required ProviderContainer container,
    required InventoryItem item,
    required InventoryItemEatRequest request,
    required InventoryEatOutcome outcome,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      switch (outcome) {
        case InventoryEatLogged(:final entry, :final takenAmount):
          _showEaten(context, container, item, entry, takenAmount);
          return entry;
        case InventoryEatPlanned(:final entries):
          ScaffoldMessenger.of(context).showAppSnackBar(
            plansSavedMessage(
              l10n,
              name: item.name,
              days: [for (final entry in entries) entry.loggedAt],
              today: container.read(clockProvider)(),
            ),
            onUndo: () => undoPlans(container: container, plans: entries),
          );
          return entries.first;
        case InventoryEatFailed(:final failure):
          _showError(context, failureMessage(l10n, failure));
          return null;
        case InventoryEatNeedsEditor(
          :final profile,
          :final inventoryContext,
          :final confirm,
          :final cancel,
        ):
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
            await cancel();
            return null;
          }
          final saved = await confirm(edited);
          if (saved is! InventoryEatLogged) {
            messenger.showAppSnackBar(
              l10n.caloriesSaveFailed,
              tone: AppSnackBarTone.error,
            );
            return null;
          }
          if (context.mounted) {
            _showEaten(
              context,
              container,
              item,
              saved.entry,
              saved.takenAmount,
            );
          }
          return saved.entry;
      }
    } on Object catch (error, stackTrace) {
      _logUnexpected(error, stackTrace);
      if (outcome case InventoryEatNeedsEditor(:final cancel)) {
        // Covers an editor that threw; a failed save released it already.
        await cancel();
      }
      if (context.mounted) {
        _showError(context, l10n.inventoryItemActionFailed);
      }
      return null;
    }
  }

  /// The result of an eat whose page is gone: the saved entry or plan. An
  /// editor that cannot open gives its stock back.
  static Future<CalorieEntry?> _withoutPage(
    InventoryEatOutcome outcome,
  ) async => switch (outcome) {
    InventoryEatLogged(:final entry) => entry,
    InventoryEatPlanned(:final entries) => entries.first,
    InventoryEatFailed() => null,
    InventoryEatNeedsEditor(:final cancel) =>
      await cancel().then<CalorieEntry?>((_) => null),
  };

  static void _logUnexpected(Object error, StackTrace stackTrace) {
    developer.log(
      'Eat flow failed unexpectedly.',
      name: 'InventoryItemEatFlow',
      error: error,
      stackTrace: stackTrace,
    );
  }

  /// Undoes an eat: deletes [entry] and returns its amount to the inventory.
  static Future<bool> undoEat({
    required ProviderContainer container,
    required CalorieEntry entry,
  }) => container.read(inventoryItemEatControllerProvider.notifier).undo(entry);

  /// Undoes a plan: deletes [plans].
  static Future<bool> undoPlans({
    required ProviderContainer container,
    required List<CalorieEntry> plans,
  }) =>
      container.read(inventoryItemEatControllerProvider.notifier).unplan(plans);

  /// The message that names what failed for [failure].
  static String failureMessage(
    AppLocalizations l10n,
    InventoryEatFailure failure,
  ) => switch (failure) {
    InventoryEatFailure.noNutrition ||
    InventoryEatFailure.noStock => l10n.inventoryItemActionFailed,
    InventoryEatFailure.notSaved => l10n.caloriesSaveFailed,
    InventoryEatFailure.cannotPlan => l10n.inventoryItemCannotPlan,
  };

  static void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
        .showAppSnackBar(message, tone: AppSnackBarTone.error);
  }

  static void _showEaten(
    BuildContext context,
    ProviderContainer container,
    InventoryItem item,
    CalorieEntry entry,
    int takenAmount,
  ) {
    ScaffoldMessenger.of(context).showAppSnackBar(
      AppLocalizations.of(context)!.inventoryManualAddEatSucceeded,
      onUndo: () => undoEat(container: container, entry: entry),
    );
    unawaited(InventoryLowStockFlow.ask(context, container, item, takenAmount));
  }
}
