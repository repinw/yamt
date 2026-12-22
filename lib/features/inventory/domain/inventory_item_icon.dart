import 'package:yamt/core/domain/known_item_icons.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

/// The name of the drawn icon that [item] shows, or null for the letter: the
/// user's own choice for its name, else the stored one, else that of a
/// same-named item of the household, else the server's answer. The one place
/// that decides it.
String? inventoryItemIcon(InventoryItem item, KnownItemIcons known) =>
    known.shownIcon(item.name, item.icon);

/// Whether the name of [item] may go to the server. That of a food the AI
/// estimated never does. An item called like its printed receipt line is asked
/// only as a known product (of the shared catalog, or with a barcode), because
/// its name is then the product's; else it can be the printed text itself,
/// which never leaves the phone.
bool mayAskInventoryItemIcon(InventoryItem item) =>
    !item.aiEstimated &&
    (item.name.trim() != item.ocrName?.trim() ||
        !isPendingGlobalFoodItemId(item.globalFoodItemId) ||
        item.normalizedBarcode != null);

/// The named icons that [items] store, for the icons of the household.
List<KnownItemIcon> inventoryKnownIcons(List<InventoryItem> items) => [
  for (final item in items)
    if (item.icon case final icon? when icon.name != null)
      (itemId: item.id, name: item.name, icon: icon),
];

/// The stored content [stored] of an item with the icon [toStore] on it and
/// everything else as it is; null as for [storedWithIcon].
Map<String, dynamic>? inventoryStoredWithIcon(
  Map<String, dynamic> stored,
  ItemIconToStore? toStore,
) {
  final snapshot = storedWithIcon(
    Map<String, dynamic>.from(stored['product_snapshot'] as Map),
    toStore,
  );
  return snapshot == null ? null : {...stored, 'product_snapshot': snapshot};
}
