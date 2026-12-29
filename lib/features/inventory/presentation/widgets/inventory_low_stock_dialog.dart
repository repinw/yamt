import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/widgets/app_food_picture.dart';
import 'package:yamt/core/widgets/app_picture_title.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_replenishment.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Key of the button that puts the food on the shopping list.
const inventoryLowStockAddKey = Key('inventory_low_stock_add');

/// A food of the question and how little of it is left.
typedef InventoryLowStockFood = ({
  InventoryItem item,
  InventoryShortage shortage,
});

/// Asks whether [foods], which an eat has left running low, go on the
/// shopping list, and shows each with its picture. Returns true for yes;
/// "Nicht jetzt" and a dismissed dialog leave the list as it is.
Future<bool> showInventoryLowStockDialog(
  BuildContext context,
  List<InventoryLowStockFood> foods,
) async {
  final adds = await showDialog<bool>(
    context: context,
    builder: (_) => _LowStockDialog(foods: foods),
  );
  return adds ?? false;
}

class _LowStockDialog extends StatelessWidget {
  const new({required this.foods});

  final List<InventoryLowStockFood> foods;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.md,
        children: [
          // Only the foods scroll, so the question always shows.
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.md,
                children: [
                  for (final (:item, :shortage) in foods)
                    AppPictureTitle(
                      picture: ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        child: SizedBox.square(
                          dimension: AppSizes.lowStockPicture,
                          child: AppFoodPicture(
                            name: item.name,
                            icon: item.icon,
                            imageUrl: item.imageUrl,
                          ),
                        ),
                      ),
                      title: Text(
                        item.name,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      subtitle: Text(switch (shortage) {
                        InventoryShortage.runningLow =>
                          l10n.inventoryLowStockRunningLow,
                        InventoryShortage.empty => l10n.inventoryLowStockEmpty,
                      }),
                    ),
                ],
              ),
            ),
          ),
          Text(l10n.inventoryLowStockQuestion),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.inventoryLowStockSkipAction),
        ),
        FilledButton(
          key: inventoryLowStockAddKey,
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.inventoryLowStockAddAction),
        ),
      ],
    );
  }
}
