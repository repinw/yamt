import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/widgets/app_switch_list_tile.dart';
import 'package:yamt/features/inventory/presentation/controllers/'
    'rest_to_stock_question_controller.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Key of the button that puts the rest into the Vorrat.
const inventoryRestToStockYesKey = Key('inventory_rest_to_stock_yes');

/// Flex of the "Nein" button next to the wider "In den Vorrat" button.
const _noFlex = 10;
const _yesFlex = 14;

/// Asks whether the [rest] of the package of [food] that was not eaten goes
/// into the Vorrat. Returns true for yes; no and a dismissed dialog keep the
/// old way, in which only the eaten amount is saved.
///
/// The dialog has the title "[rest] [food] übrig – in den Vorrat?", the two
/// buttons side by side, and below a divider the switch "Nicht mehr fragen",
/// off at first. Closing the dialog in any way, a tap outside and back
/// included, while it is on turns the question off for all foods through the
/// setting in [container].
Future<bool> showInventoryRestToStockDialog(
  BuildContext context, {
  required ProviderContainer container,
  required String rest,
  required String food,
}) async {
  final l10n = AppLocalizations.of(context)!;
  var stopAsking = false;
  final keepsRest = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        scrollable: true,
        title: Text(l10n.inventoryRestToStockTitle(rest, food)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  flex: _noFlex,
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(dialogContext).pop(false),
                    child: Text(l10n.inventoryRestToStockNo),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  flex: _yesFlex,
                  child: FilledButton(
                    key: inventoryRestToStockYesKey,
                    onPressed: () => Navigator.of(dialogContext).pop(true),
                    child: Text(l10n.inventoryRestToStockYes),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            const Divider(height: 1),
            AppSwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.inventoryRestToStockDontAskAgain),
              subtitle: Text(l10n.inventoryRestToStockDontAskAgainAllFoods),
              value: stopAsking,
              onChanged: (value) => setState(() => stopAsking = value),
            ),
          ],
        ),
      ),
    ),
  );
  if (stopAsking) {
    await container
        .read(restToStockQuestionControllerProvider.notifier)
        .setEnabled(enabled: false);
  }
  return keepsRest ?? false;
}
