import 'package:yamt/core/domain/known_item_icons.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository_contract.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_icon.dart';

/// Lets a test fake that keeps the whole Vorrat as one list take single item
/// writes: [save] and [delete] change the list from [storedItems] and hand it
/// to [replaceItems].
mixin InventoryItemWholeListWrites implements InventoryItemRepository {
  /// Stores [items] as the whole Vorrat.
  Future<bool> replaceItems(List<InventoryItem> items);

  /// The whole Vorrat as stored. A fake that counts its reads overrides this,
  /// so single writes do not count as reads.
  Future<List<InventoryItem>> storedItems() => readAll();

  @override
  Future<List<InventoryItem>> readAllForChange() => readAll();

  @override
  Future<bool> save(InventoryItem item) async {
    final items = await storedItems();
    final index = items.indexWhere((stored) => stored.id == item.id);
    return await replaceItems([
      for (final stored in items)
        if (stored.id == item.id) item else stored,
      if (index < 0) item,
    ]);
  }

  @override
  Future<Set<String>> updateIcons(Map<String, ItemIconToStore> icons) async {
    final written = <String>{};
    final next = [
      for (final item in await storedItems())
        if (inventoryStoredWithIcon(item.toJson(), icons[item.id])
            case final json?)
          () {
            written.add(item.id);
            return InventoryItem.fromJson(json);
          }()
        else
          item,
    ];
    if (written.isNotEmpty) await replaceItems(next);
    return written;
  }

  @override
  Future<bool> delete(String itemId) async {
    final items = await storedItems();
    return await replaceItems([
      for (final stored in items)
        if (stored.id != itemId) stored,
    ]);
  }
}
