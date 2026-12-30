import 'dart:async';
import 'dart:developer' show log;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_entry_edits.dart';
import 'package:yamt/features/calories/presentation/widgets/logged_entry_snack_bar.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_entry_change_controller.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_plan_controller.dart';
import 'package:yamt/features/inventory/application/inventory_entry_amount_service.dart';
import 'package:yamt/features/inventory/application/inventory_same_food_service.dart';
import 'package:yamt/features/inventory/domain/inventory_plan_pack.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_sheet_l10n.dart';
import 'package:yamt/features/inventory/presentation/widgets/inventory_pack_choice_sheet.dart';
import 'package:yamt/l10n/app_localizations.dart';

const _logName = 'DiaryEntryDetailsFlow';

/// Changes of a logged entry from its details page. Each one saves at once
/// and offers an undo in a snack bar.
///
/// Undo callbacks may run after the page closed, so they read the
/// controller from the page's container, never through the page's `ref` or
/// `context`. Entries logged from the Vorrat move their stock with a
/// changed amount.
abstract final class DiaryEntryDetailsFlow {
  /// Saves [updated] in place of [previous] and says [message], or "Eintrag
  /// aktualisiert" without one. Returns whether it saved.
  ///
  /// [onUndone] runs after the undo restored [previous].
  static Future<bool> saveChange(
    BuildContext context, {
    required CalorieEntry previous,
    required CalorieEntry updated,
    required VoidCallback onUndone,
    String? message,
  }) async {
    final container = ProviderScope.containerOf(context, listen: false);
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final saved = await _controller(container)
        .save(updated, previousDay: previous.loggedAt);
    if (!context.mounted) {
      return saved;
    }
    _showResult(
      messenger,
      entry: updated,
      succeeded: saved,
      successMessage: message ?? l10n.caloriesEntryUpdatedMessage,
      // A given message names the food itself.
      detail: message == null ? updated.name : null,
      failureMessage: l10n.caloriesSaveFailed,
      onUndo: () async {
        final restored = await _controller(container)
            .save(previous, previousDay: updated.loggedAt);
        if (restored) {
          onUndone();
        }
        return restored;
      },
    );
    return saved;
  }

  /// Changes the consumed amount of [entry] to [amount], counted in the
  /// portion of [counted]. Returns whether it saved.
  ///
  /// The snackbar reports how far the Vorrat stock could follow, and the
  /// undo puts both the entry and the stock back.
  static Future<bool> changeAmount(
    BuildContext context, {
    required CalorieEntry entry,
    required CalorieEntry counted,
    required double amount,
    required VoidCallback onUndone,
  }) async {
    final container = ProviderScope.containerOf(context, listen: false);
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final result = await _controller(container).changeAmount(counted, amount);
    if (!context.mounted) {
      return result.saved;
    }
    _showResult(
      messenger,
      entry: result.entry,
      succeeded: result.saved,
      successMessage: _amountChangeMessage(l10n, result.stock),
      detail: result.entry.name,
      failureMessage: l10n.caloriesSaveFailed,
      onUndo: () async {
        final undo = await _controller(container).changeAmount(
          result.entry.copyWith(
            portionAmount: entry.portionAmount,
            portionLabel: entry.portionLabel,
          ),
          entry.consumedAmount,
        );
        if (undo.saved) {
          onUndone();
        }
        return undo.saved;
      },
    );
    return result.saved;
  }

  /// Logs the food of [entry] again as a new entry at the current time and
  /// closes the page.
  ///
  /// When the Vorrat holds the food, the user picks the pack its stock comes
  /// from, or eats it without stock (#326).
  static Future<void> eatAgain(
    BuildContext context, {
    required CalorieEntry entry,
  }) async {
    final container = ProviderScope.containerOf(context, listen: false);
    final repeated = repeatCalorieEntry(
      entry,
      id: const Uuid().v4(),
      now: container.read(clockProvider)(),
    );
    final packs = await _packsToRepeat(container, entry);
    if (!context.mounted) {
      return;
    }
    final choice = packs.isEmpty
        ? const InventoryPackSkipped()
        : await showInventoryPackChoiceSheet(
            context,
            packs: [for (final pack in packs) pack.item],
          );
    if (choice == null || !context.mounted) {
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final eaten = await switch (choice) {
      InventoryPackChosen(:final item) => _eatAgainFromPack(
        container,
        repeated,
        packs.firstWhere((pack) => pack.item.id == item.id),
      ),
      InventoryPackSkipped() =>
        _controller(container)
            .eatAgainWithoutStock(repeated)
            .then(
              (saved) => saved ? (entry: repeated, missedStock: false) : null,
            ),
    };
    if (!context.mounted) {
      return;
    }
    if (eaten == null) {
      messenger.showAppSnackBar(
        l10n.caloriesSaveFailed,
        tone: AppSnackBarTone.error,
      );
      return;
    }
    context.pop();
    final logged = eaten.entry;
    messenger.showLoggedEntry(
      logged,
      message: eaten.missedStock
          ? l10n.caloriesEatAgainMissedStockMessage
          : null,
      onUndo: () async {
        final result = await _controller(container).delete(
          logged,
          restoreToInventory: logged.sourceInventoryItemId != null,
        );
        return result.isSuccess;
      },
    );
  }

  /// The Vorrat packs [entry] can be eaten again from. A Vorrat that cannot
  /// be read offers none, so the food is eaten without stock.
  static Future<List<InventoryPack>> _packsToRepeat(
    ProviderContainer container,
    CalorieEntry entry,
  ) async {
    try {
      return await _controller(container).loadPacksToRepeat(entry);
    } on Object catch (error, stackTrace) {
      log(
        'Failed to read the Vorrat packs of ${entry.name}.',
        name: _logName,
        error: error,
        stackTrace: stackTrace,
      );
      return const [];
    }
  }

  static Future<InventoryEatAgainResult?> _eatAgainFromPack(
    ProviderContainer container,
    CalorieEntry repeated,
    InventoryPack pack,
  ) async {
    try {
      return await _controller(container).eatAgain(repeated, pack);
    } on Object catch (error, stackTrace) {
      log(
        'Failed to eat ${repeated.name} again from ${pack.item.id}.',
        name: _logName,
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  /// Plans the food of [entry] again for [day] (see [planCalorieEntryAgain])
  /// and closes the page.
  static Future<void> planAgain(
    BuildContext context, {
    required CalorieEntry entry,
    required DateTime day,
  }) async {
    final container = ProviderScope.containerOf(context, listen: false);
    final plan = planCalorieEntryAgain(
      entry,
      id: const Uuid().v4(),
      day: day,
      now: container.read(clockProvider)(),
    );
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final plans = container.read(diaryPlanControllerProvider.notifier);
    final saved = await plans.plan(plan);
    if (!context.mounted) {
      return;
    }
    if (saved) {
      context.pop();
    }
    _showResult(
      messenger,
      entry: plan,
      succeeded: saved,
      successMessage: plansSavedMessage(
        l10n,
        name: plan.name,
        days: [day],
        today: container.read(clockProvider)(),
      ),
      failureMessage: l10n.caloriesSaveFailed,
      onUndo: () => plans.delete(plan),
    );
  }

  static DiaryEntryChangeController _controller(ProviderContainer container) =>
      container.read(diaryEntryChangeControllerProvider.notifier);

  static String _amountChangeMessage(
    AppLocalizations l10n,
    InventoryEntryStockChange stock,
  ) {
    return switch (stock) {
      InventoryEntryStockChange.stockExhausted =>
        l10n.caloriesEntryAmountStockExhaustedMessage,
      InventoryEntryStockChange.sourceMissing =>
        l10n.caloriesEntryAmountSourceMissingMessage,
      InventoryEntryStockChange.applied ||
      InventoryEntryStockChange.stockUnchanged =>
        l10n.caloriesEntryUpdatedMessage,
    };
  }

  static void _showResult(
    ScaffoldMessengerState messenger, {
    required CalorieEntry entry,
    required bool succeeded,
    required String successMessage,
    required String failureMessage,
    required Future<bool> Function() onUndo,
    String? detail,
  }) {
    if (!succeeded) {
      messenger.showAppSnackBar(failureMessage, tone: AppSnackBarTone.error);
      return;
    }
    messenger.showAppSnackBar(
      successMessage,
      detail: detail,
      picture: calorieEntryPicture(entry),
      onUndo: onUndo,
    );
  }
}
