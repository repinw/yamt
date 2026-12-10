import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/application/inventory_pending_consumption_store.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_consumption.dart';

/// The real pending-consumption store, which also remembers every stock
/// reservation it made, so that a test can check that an eat gave all of
/// them back.
class RecordingPendingConsumptionStore
    implements InventoryPendingConsumptionStore {
  /// Creates the store and closes it when the test ends.
  new() {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    _inner = container.read(inventoryPendingConsumptionStoreProvider);
  }

  late final InventoryPendingConsumptionStore _inner;

  /// Every reservation this store made, in order.
  final staged = <PendingInventoryConsumption>[];

  /// The reservations that are still held.
  List<PendingInventoryConsumption> get held => [
    for (final pending in staged)
      if (_inner.pendingConsumptionById(pending.id) != null) pending,
  ];

  @override
  Stream<InventoryPendingConsumptionFinalized> get finalizations =>
      _inner.finalizations;

  @override
  PendingInventoryConsumption? stage(InventoryItem item, int amount) {
    final pending = _inner.stage(item, amount);
    if (pending != null) {
      staged.add(pending);
    }
    return pending;
  }

  @override
  PendingInventoryConsumption? pendingConsumptionById(String id) =>
      _inner.pendingConsumptionById(id);

  @override
  Future<bool> discard(String id) => _inner.discard(id);

  @override
  void finalize({
    required String id,
    required String itemId,
    required int quantity,
    required int currentAmount,
    DateTime? consumedAt,
  }) => _inner.finalize(
    id: id,
    itemId: itemId,
    quantity: quantity,
    currentAmount: currentAmount,
    consumedAt: consumedAt,
  );
}
