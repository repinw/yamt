import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/provider/item_icons.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/core/widgets/app_section_header.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_icon.dart';
import 'package:yamt/features/inventory/presentation/models/'
    'inventory_list_entry.dart';
import 'package:yamt/features/inventory/presentation/widgets/'
    'inventory_expand_indicator.dart';
import 'package:yamt/features/inventory/presentation/widgets/inventory_kcal_comparison.dart';
import 'package:yamt/features/inventory/presentation/widgets/inventory_list/'
    'inventory_entry_row.dart';
import 'package:yamt/features/inventory/presentation/widgets/inventory_list/'
    'inventory_receipt_group.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Selection options used by [ReceiptGroupTile] rows.
class ReceiptGroupSelectionOptions {
  /// Creates receipt group selection options.
  const new({
    this.isSelectionMode = false,
    this.selectedItemIds = const <String>{},
    this.onItemLongPress = _noopItemSelection,
    this.onSelectionToggle = _noopItemSelection,
  });

  /// Whether selection mode.
  final bool isSelectionMode;

  /// The selected item ids.
  final Set<String> selectedItemIds;

  /// The on item long press.
  final ValueChanged<String> onItemLongPress;

  /// The on selection toggle.
  final ValueChanged<String> onSelectionToggle;
}

/// Defines receipt group tile.
class ReceiptGroupTile extends ConsumerStatefulWidget {
  /// The receipt group tile.
  const new({
    required this.group,
    required this.dateFormat,
    required this.onOpenItem,
    super.key,
    this.selection = const ReceiptGroupSelectionOptions(),
  });

  /// The group.
  final InventoryReceiptGroup group;

  /// The date format.
  final DateFormat dateFormat;

  /// Inventory item selection options.
  final ReceiptGroupSelectionOptions selection;

  /// Opens the hub of a tapped item.
  final ValueChanged<InventoryItem> onOpenItem;

  @override
  ConsumerState<ReceiptGroupTile> createState() => _ReceiptGroupTileState();
}

class _ReceiptGroupTileState extends ConsumerState<ReceiptGroupTile> {
  var _isExpanded = true;
  var _didRestoreExpansionState = false;

  String get _storageKey => 'receipt_group_${widget.group.key}';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didRestoreExpansionState) {
      return;
    }
    _didRestoreExpansionState = true;

    final restoredState = PageStorage.maybeOf(context)
        ?.readState(context, identifier: _storageKey);
    if (restoredState is bool) {
      _isExpanded = restoredState;
    }
  }

  @override
  Widget build(BuildContext context) {
    final known = ref.watch(itemIconsProvider);
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final title = widget.group.title(l10n: l10n, dateFormat: widget.dateFormat);

    final pictureWidth = kcalComparisonWidth(context, [
      for (final item in widget.group.items)
        inventoryItemKcalComparison(l10n, item),
    ]);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppInkWell(
          onTap: widget.selection.isSelectionMode ? null : _toggleExpanded,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            child: Row(
              children: [
                Expanded(child: AppSectionHeader(title: title)),
                Text(
                  '${widget.group.items.length} '
                  '${l10n.inventoryReceiptGroupItems}',
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: colors.onSurfaceVariant),
                ),
                const SizedBox(width: AppSpacing.xs),
                InventoryExpandIndicator(
                  isExpanded: _isExpanded,
                  enabled: !widget.selection.isSelectionMode,
                  rotationKey: Key(
                    'receipt_group_expand_indicator_${widget.group.key}',
                  ),
                ),
              ],
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: _isExpanded
              ? Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.md),
                  child: Column(
                    children: widget.group.items
                        .map((item) {
                          final selection = widget.selection;
                          return InventoryEntryRow(
                            key: ValueKey('receipt_item_row_${item.id}'),
                            entry: InventoryFoodEntry(item),
                            icon: inventoryItemIcon(item, known),
                            pictureWidth: pictureWidth,
                            isSelectionMode: selection.isSelectionMode,
                            isSelected: selection.selectedItemIds.contains(
                              item.id,
                            ),
                            onTap: selection.isSelectionMode
                                ? () => selection.onSelectionToggle(item.id)
                                : () => widget.onOpenItem(item),
                            onLongPress:
                                selection.isSelectionMode ||
                                    item.isFullyConsumed
                                ? null
                                : () => selection.onItemLongPress(item.id),
                          );
                        })
                        .toList(growable: false),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }

  void _toggleExpanded() {
    if (widget.selection.isSelectionMode) {
      return;
    }
    setState(() {
      _isExpanded = !_isExpanded;
    });
    PageStorage.maybeOf(context)
        ?.writeState(context, _isExpanded, identifier: _storageKey);
  }
}

void _noopItemSelection(String _) {}
