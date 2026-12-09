import 'package:yamt/features/inventory/data/'
    'inventory_activity_event_repository.dart';
import 'package:yamt/features/inventory/data/'
    'inventory_discard_event_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_activity_event.dart';
import 'package:yamt/features/inventory/domain/inventory_discard_event.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import 'inventory_item_whole_list_writes.dart';

/// A Vorrat held in memory that the meal service changes; [items] is what
/// the service stored last.
class StoredInventoryItems with InventoryItemWholeListWrites {
  /// Creates the Vorrat with [items].
  new(this.items);

  /// The stored Vorrat.
  List<InventoryItem> items;

  @override
  Stream<List<InventoryItem>> watchAll() => Stream.value(items);

  @override
  Future<List<InventoryItem>> readAll() async => List.of(items);

  @override
  Future<bool> replaceItems(List<InventoryItem> items) async {
    this.items = List.of(items);
    return true;
  }

  @override
  Future<bool> appendAll(List<InventoryItem> items) async {
    this.items = [...this.items, ...items];
    return true;
  }
}

/// An activity log that takes every event and keeps none.
class NoActivityEvents implements InventoryActivityEventRepository {
  @override
  Stream<List<InventoryActivityEvent>> watchRecent({int limit = 0}) =>
      const Stream.empty();

  @override
  Future<bool> appendAll(List<InventoryActivityEvent> events) async => true;
}

/// A discard log that takes every event and keeps none.
class NoDiscardEvents implements InventoryDiscardEventRepository {
  @override
  Future<List<InventoryDiscardEvent>> readAll() async => const [];

  @override
  Future<bool> saveEvent(InventoryDiscardEvent event) async => true;

  @override
  Future<bool> deleteEvent(String eventId) async => true;
}
