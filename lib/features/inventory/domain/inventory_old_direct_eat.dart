import 'package:yamt/features/inventory/domain/inventory_item.dart';

/// Temporary migration, added in 3.11.1: removed in 3.14.0. Whether [item] is
/// a row that an eat straight into the diary left behind before
/// `InventoryItem.neverStocked` existed: added by hand, no receipt, nothing
/// left, and last used when it was added or before, at most one minute
/// after. Such a row never was stock, so the migration marks it.
bool isOldDirectEatRow(InventoryItem item) {
  final consumedAt = item.lastConsumedAt;
  return item.origin == InventoryItemOrigin.manualAdd &&
      item.receiptId == null &&
      item.isFullyConsumed &&
      consumedAt != null &&
      !consumedAt.isAfter(item.entryDate.add(_directEatWindow));
}

const _directEatWindow = Duration(seconds: 60);
