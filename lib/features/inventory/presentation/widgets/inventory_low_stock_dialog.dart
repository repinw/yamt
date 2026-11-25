import 'package:material_ui/material_ui.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Key of the button that puts the food on the shopping list.
const inventoryLowStockAddKey = Key('inventory_low_stock_add');

/// Asks whether the food that an eat has left running low goes on the
/// shopping list. Returns true for yes; "Nicht jetzt" and a dismissed dialog
/// leave the list as it is.
Future<bool> showInventoryLowStockDialog(BuildContext context) async {
  final l10n = AppLocalizations.of(context)!;
  final adds = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      content: Text(l10n.inventoryLowStockQuestion),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(l10n.inventoryLowStockSkipAction),
        ),
        FilledButton(
          key: inventoryLowStockAddKey,
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(l10n.inventoryLowStockAddAction),
        ),
      ],
    ),
  );
  return adds ?? false;
}
