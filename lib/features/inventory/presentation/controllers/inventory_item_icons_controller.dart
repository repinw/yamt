import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/domain/known_item_icons.dart';
import 'package:yamt/core/provider/item_icon_sweep.dart';
import 'package:yamt/core/utils/product_image_url.dart';
import 'package:yamt/features/inventory/application/inventory_item_changes.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_icon.dart';

part 'inventory_item_icons_controller.g.dart';

/// Gives the Vorrat items without a picture their drawn icon (#967) while the
/// Vorrat page or the item writer watches it, and stores it on the item.
/// Storing it is no change of the user: no history event, no undo step, no
/// message. [mayAskInventoryItemIcon] says whose name goes to the server.
@riverpod
class InventoryItemIconsController extends _$InventoryItemIconsController {
  // The items whose icon is written, as they were then. Until the watch shows
  // the write they look as before; one that changed otherwise is written
  // again.
  final _written = <String, InventoryItem>{};

  @override
  void build() {
    // Held, so a write outlives the change that started it.
    ref.listen(inventoryItemChangesProvider, (_, _) {});
    sweepItemIcons(
      ref,
      items: inventoryItemsProvider,
      candidates: _candidates,
      store: _store,
    );
  }

  List<InventoryItem> _items() =>
      ref.read(inventoryItemsProvider).value ?? const <InventoryItem>[];

  List<ItemIconCandidate> _candidates() {
    final candidates = <ItemIconCandidate>[];
    for (final item in _items()) {
      // The watch shows the icon, so a later loss of it is written again.
      if (item.icon?.name != null) _written.remove(item.id);
      if (item.isReviewOnly ||
          normalizeProductImageUrl(item.imageUrl) != null) {
        continue;
      }
      candidates.add((
        id: item.id,
        name: item.name,
        icon: item.icon,
        mayAsk: mayAskInventoryItemIcon(item),
      ));
    }
    return candidates;
  }

  Future<void> _store(Map<String, ItemIconToStore> icons) async {
    final items = {for (final item in _items()) item.id: item};
    final due = {
      for (final MapEntry(:key, :value) in icons.entries)
        if (_written[key] != items[key]) key: value,
    };
    if (due.isEmpty) return;
    final written = await ref
        .read(inventoryItemChangesProvider.notifier)
        .storeIcons(due);
    for (final id in written) {
      if (items[id] case final item?) _written[id] = item;
    }
  }
}
