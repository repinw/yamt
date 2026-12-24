import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

/// The stock that [entry] names per item: one item for a single entry, one
/// per food for a combined entry.
Map<String, int> inventoryStockNamedBy(CalorieEntry entry) {
  if (entry.isCombined) {
    return {
      for (final component in entry.bundleComponents)
        if (component.canRestoreToInventory)
          component.sourceInventoryItemId!.trim():
              component.sourceInventoryAmountToRestore!,
    };
  }
  if (!entry.canRestoreToInventory) {
    return const {};
  }
  return {
    entry.sourceInventoryItemId!.trim(): entry.sourceInventoryAmountToRestore!,
  };
}

/// [named] without food made only to be eaten
/// ([InventoryItem.neverStocked]): it never lay in the Vorrat, so its entry
/// gets nothing back and takes nothing again. The item of [items] tells, so
/// entries saved earlier follow too. An item that is gone stays.
Map<String, int> inventoryStockInVorrat(
  Map<String, int> named,
  List<InventoryItem> items,
) {
  final neverStocked = {
    for (final item in items)
      if (item.neverStocked) item.id,
  };
  return {
    for (final MapEntry(key: itemId, value: amount) in named.entries)
      if (!neverStocked.contains(itemId)) itemId: amount,
  };
}
