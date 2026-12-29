import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/models/inventory_list_entry.dart';
import 'package:yamt/features/inventory/presentation/widgets/inventory_kcal_comparison.dart';
import 'package:yamt/features/inventory/presentation/widgets/inventory_list/inventory_entry_row.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Opens the inventory list to pick stock foods for a prepared meal.
/// Returns the ticked items in list order, or null when the user closes it.
/// [emptyMessage] replaces the hint shown without [candidates].
Future<List<InventoryItem>?> showInventoryCombinePickPage(
  BuildContext context, {
  required List<InventoryItem> candidates,
  String? emptyMessage,
}) {
  return Navigator.of(context, rootNavigator: true).push<List<InventoryItem>>(
    MaterialPageRoute<List<InventoryItem>>(
      fullscreenDialog: true,
      builder: (_) => InventoryCombinePickPage(
        candidates: candidates,
        emptyMessage: emptyMessage,
      ),
    ),
  );
}

/// The inventory list in selection mode, showing only [candidates].
class InventoryCombinePickPage extends StatefulWidget {
  /// Creates the page.
  const new({required this.candidates, this.emptyMessage, super.key});

  /// Key of the button that takes over the selection.
  static const confirmKey = Key('inventory_combine_pick_confirm');

  /// Key of the hint shown when no stock item is left to pick.
  static const emptyKey = Key('inventory_combine_pick_empty');

  /// Stock items that can be combined.
  final List<InventoryItem> candidates;

  /// The hint shown without [candidates], instead of the meal's one.
  final String? emptyMessage;

  @override
  State<InventoryCombinePickPage> createState() =>
      _InventoryCombinePickPageState();
}

class _InventoryCombinePickPageState extends State<InventoryCombinePickPage> {
  var _selected = const <String>{};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final pictureWidth = kcalComparisonWidth(context, [
      for (final item in widget.candidates)
        inventoryItemKcalComparison(l10n, item),
    ]);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _selected.isEmpty
              ? l10n.inventoryPageTitle
              : l10n.preparedMealSelectionCount(_selected.length),
        ),
        actions: [
          TextButton(
            key: InventoryCombinePickPage.confirmKey,
            onPressed: _selected.isEmpty ? null : _confirm,
            child: Text(l10n.eatPageCombinePickConfirm),
          ),
        ],
      ),
      body: widget.candidates.isEmpty
          ? Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Center(
                child: Text(
                  widget.emptyMessage ?? l10n.eatPageCombineNoMoreStock,
                  key: InventoryCombinePickPage.emptyKey,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              itemCount: widget.candidates.length,
              itemBuilder: (context, index) {
                final item = widget.candidates[index];
                return InventoryEntryRow(
                  key: ValueKey('combine_pick_row_${item.id}'),
                  entry: InventoryFoodEntry(item),
                  pictureWidth: pictureWidth,
                  isSelectionMode: true,
                  isSelected: _selected.contains(item.id),
                  onTap: () => _toggle(item.id),
                );
              },
            ),
    );
  }

  void _toggle(String itemId) {
    setState(() {
      _selected = _selected.contains(itemId)
          ? ({..._selected}..remove(itemId))
          : {..._selected, itemId};
    });
  }

  List<InventoryItem> get _selectedItems => [
    for (final item in widget.candidates)
      if (_selected.contains(item.id)) item,
  ];

  void _confirm() {
    Navigator.of(context).pop(_selectedItems);
  }
}
