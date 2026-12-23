import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/features/kitchen_utensils/domain/kitchen_utensil.dart';
import 'package:yamt/features/kitchen_utensils/domain/'
    'kitchen_utensil_save_result.dart';
import 'package:yamt/features/kitchen_utensils/presentation/controllers/'
    'kitchen_utensils_controller.dart';
import 'package:yamt/features/kitchen_utensils/presentation/widgets/'
    'kitchen_utensil_sheet.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Adds, edits, and deletes utensils, each with an undo in its snack bar.
///
/// The undo reads the controller through the root container, so it still
/// works after the page closed.
abstract final class KitchenUtensilEditFlow {
  /// Asks for a new utensil under [title] ("Utensil hinzufügen" without one)
  /// and saves it. Returns the new utensil's id, or `null` when the cook
  /// closed the sheet or saving failed.
  static Future<String?> add(
    BuildContext context,
    WidgetRef ref, {
    String? title,
  }) async {
    final draft = await showKitchenUtensilSheet(context: context, title: title);
    if (!context.mounted || draft is! KitchenUtensilSheetSave) {
      return null;
    }

    final result = await ref
        .read(kitchenUtensilsControllerProvider.notifier)
        .addUtensil(
          name: draft.name,
          imageBytes: draft.imageBytes,
          weightGrams: draft.weightGrams,
        );
    final utensilId = result.isSuccess ? result.utensilId : null;
    if (!context.mounted) {
      return utensilId;
    }
    final l10n = AppLocalizations.of(context)!;
    if (utensilId == null) {
      _showSaveFailure(context, result);
      return null;
    }

    final container = ProviderScope.containerOf(context, listen: false);
    _messenger(context).showAppSnackBar(
      l10n.kitchenUtensilSavedMessage,
      onUndo: () async {
        final controller = container.read(
          kitchenUtensilsControllerProvider.notifier,
        );
        final removed = await controller.deleteUtensil(utensilId);
        if (removed?.imageStoragePath case final imagePath?) {
          unawaited(controller.discardImage(imagePath));
        }
        return removed != null;
      },
    );
    return utensilId;
  }

  /// Opens [utensil] to edit or delete it.
  static Future<void> edit(
    BuildContext context,
    WidgetRef ref,
    KitchenUtensil utensil,
  ) async {
    final result = await showKitchenUtensilSheet(
      context: context,
      initialUtensil: utensil,
    );
    if (!context.mounted) {
      return;
    }
    switch (result) {
      case final KitchenUtensilSheetSave draft:
        await _update(context, ref, utensil, draft);
      case KitchenUtensilSheetDelete():
        await _delete(context, ref, utensil);
      case null:
        break;
    }
  }

  static Future<void> _update(
    BuildContext context,
    WidgetRef ref,
    KitchenUtensil utensil,
    KitchenUtensilSheetSave draft,
  ) async {
    final result = await ref
        .read(kitchenUtensilsControllerProvider.notifier)
        .updateUtensil(
          utensilId: utensil.id,
          name: draft.name,
          imageBytes: draft.imageBytes,
          imageChanged: draft.imageChanged,
          weightGrams: draft.weightGrams,
        );
    if (!context.mounted) {
      return;
    }
    if (!result.isSuccess) {
      _showSaveFailure(context, result);
      return;
    }

    _showWithRestore(
      context,
      message: AppLocalizations.of(context)!.kitchenUtensilUpdatedMessage,
      previous: utensil,
      staleImagePath: draft.imageChanged ? utensil.imageStoragePath : null,
    );
  }

  static Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    KitchenUtensil utensil,
  ) async {
    final deleted = await ref
        .read(kitchenUtensilsControllerProvider.notifier)
        .deleteUtensil(utensil.id);
    if (!context.mounted) {
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    if (deleted == null) {
      _messenger(context).showAppSnackBar(
        l10n.kitchenUtensilDeleteFailed,
        tone: AppSnackBarTone.error,
      );
      return;
    }

    _showWithRestore(
      context,
      message: l10n.kitchenUtensilDeletedMessage,
      previous: deleted,
      staleImagePath: deleted.imageStoragePath,
    );
  }

  /// Shows [message] with an undo that restores [previous]. Without an undo,
  /// the image at [staleImagePath] is deleted once the snack bar closes.
  static void _showWithRestore(
    BuildContext context, {
    required String message,
    required KitchenUtensil previous,
    required String? staleImagePath,
  }) {
    final container = ProviderScope.containerOf(context, listen: false);
    KitchenUtensilsController controller() =>
        container.read(kitchenUtensilsControllerProvider.notifier);
    final snackBar = _messenger(context).showAppSnackBar(
      message,
      onUndo: () => controller().restoreUtensil(previous),
    );
    if (staleImagePath == null) {
      return;
    }
    unawaited(
      snackBar.closed.then((undone) {
        if (!undone) {
          unawaited(controller().discardImage(staleImagePath));
        }
      }),
    );
  }

  static void _showSaveFailure(
    BuildContext context,
    KitchenUtensilSaveResult result,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final message = switch (result.failureReason) {
      KitchenUtensilSaveFailureReason.invalidInput =>
        l10n.kitchenUtensilIdentityRequired,
      KitchenUtensilSaveFailureReason.imageUploadFailed =>
        l10n.kitchenUtensilImageUploadFailed,
      KitchenUtensilSaveFailureReason.saveFailed ||
      null => l10n.kitchenUtensilSaveFailed,
    };
    _messenger(context).showAppSnackBar(message, tone: AppSnackBarTone.error);
  }

  static ScaffoldMessengerState _messenger(BuildContext context) =>
      ScaffoldMessenger.of(context);
}
