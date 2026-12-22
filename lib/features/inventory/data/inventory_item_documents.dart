import 'dart:developer' show log;

import 'package:yamt/features/inventory/data/inventory_item_migration.dart';
import 'package:yamt/features/inventory/data/inventory_item_store.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

/// The items of the stored [documents]; a corrupted one is logged and left
/// out.
List<InventoryItem> decodeInventoryItemDocuments(
  List<InventoryItemDocument> documents,
) {
  final items = <InventoryItem>[];
  for (var index = 0; index < documents.length; index++) {
    try {
      final InventoryItemDocument(:id, :data) = documents[index];
      items.add(normalizedInventoryItem(readStoredInventoryItem(id, data)));
    } on Object catch (error, stackTrace) {
      log(
        'Skipping corrupted inventory item at index $index.',
        name: 'FirestoreInventoryItemRepository',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
  return items;
}

/// [item] as it is stored and read: with a trimmed catalog id, its barcode
/// normalized and its food fingerprint set.
InventoryItem normalizedInventoryItem(InventoryItem item) {
  final barcode = item.normalizedBarcode;
  return item.copyWith(
    globalFoodItemId: item.globalFoodItemId.trim(),
    barcode: barcode,
    foodFingerprint: item.resolvedFoodFingerprint,
  );
}
