import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/widgets/app_responsive_viewport.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/widgets/inventory_list/'
    'inventory_receipt_group.dart';
import 'package:yamt/features/inventory/presentation/widgets/inventory_list/'
    'receipt_group_tile.dart';

/// Defines inventory receipt groups sliver.
class InventoryReceiptGroupsSliver extends StatelessWidget {
  /// The inventory receipt groups sliver.
  const new({
    required this.groups,
    required this.dateFormat,
    required this.selection,
    required this.onOpenItem,
    super.key,
  });

  /// The groups.
  final List<InventoryReceiptGroup> groups;

  /// The date format.
  final DateFormat dateFormat;

  /// Inventory item selection options.
  final ReceiptGroupSelectionOptions selection;

  /// Opens the item hub of a food.
  final ValueChanged<InventoryItem> onOpenItem;

  @override
  Widget build(BuildContext context) {
    final horizontalPadding = responsivePageHorizontalPadding(context);
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        0,
        horizontalPadding,
        homeShellPageBottomPadding(context),
      ),
      sliver: SliverList.builder(
        itemCount: groups.length,
        itemBuilder: (_, index) {
          final group = groups[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xxxl),
            child: ReceiptGroupTile(
              group: group,
              dateFormat: dateFormat,
              selection: selection,
              onOpenItem: onOpenItem,
            ),
          );
        },
      ),
    );
  }
}
