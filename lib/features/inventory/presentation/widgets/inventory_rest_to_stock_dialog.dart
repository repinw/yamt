import 'dart:developer' show log;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_switch_list_tile.dart';
import 'package:yamt/features/inventory/presentation/controllers/'
    'rest_to_stock_question_controller.dart';
import 'package:yamt/l10n/app_localizations.dart';

const _logName = 'InventoryRestToStockDialog';

/// Key of the button that puts the rest into the Vorrat.
const inventoryRestToStockYesKey = Key('inventory_rest_to_stock_yes');

/// Asks whether the [rest] of a package that was not eaten goes into the
/// Vorrat. Returns true for yes; no and a dismissed dialog keep the old way,
/// in which only the eaten amount is saved.
///
/// The dialog has a switch "Nicht mehr anzeigen", off at first. Closing the
/// dialog with a button while it is on turns the question off for all foods
/// through the setting in [container].
Future<bool> showInventoryRestToStockDialog(
  BuildContext context, {
  required ProviderContainer container,
  required String rest,
}) async {
  final l10n = AppLocalizations.of(context)!;
  var stopAsking = false;
  final keepsRest = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.inventoryRestToStockQuestion(rest)),
            AppSwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.inventoryRestToStockDontShowAgain),
              subtitle: Text(l10n.inventoryRestToStockDontShowAgainAllFoods),
              value: stopAsking,
              onChanged: (value) => setState(() => stopAsking = value),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.inventoryRestToStockNo),
          ),
          FilledButton(
            key: inventoryRestToStockYesKey,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.inventoryRestToStockYes),
          ),
        ],
      ),
    ),
  );
  if (stopAsking && keepsRest != null) {
    try {
      await container
          .read(restToStockQuestionControllerProvider.notifier)
          .setEnabled(enabled: false);
    } on Object catch (error, stackTrace) {
      log(
        'Failed to turn off the rest question.',
        name: _logName,
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
  return keepsRest ?? false;
}
