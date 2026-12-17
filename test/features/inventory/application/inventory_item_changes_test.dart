import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/application/inventory_item_changes.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/data/'
    'inventory_activity_event_repository.dart';
import 'package:yamt/features/inventory/data/'
    'inventory_discard_event_repository.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_discard_event.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import '../../../helpers/fake_inventory_item_repository.dart';
import '../../../helpers/prepared_meal_service_fakes.dart';

/// Counts the reads and writes, and keeps a write off the live stream, so the
/// shown list can only change through the module's publish.
class _CountingRepository extends FakeInventoryItemRepository {
  new(super.items);

  int reads = 0;
  int writes = 0;

  @override
  Future<List<InventoryItem>> readAllForChange() async {
    reads++;
    return List.of(items);
  }

  @override
  Future<bool> replaceItems(List<InventoryItem> items) async {
    writes++;
    await hold?.future;
    if (!saves) return false;
    this.items = List.of(items);
    return true;
  }
}

InventoryItem _item(String id, {int quantity = 5}) => InventoryItem.create(
  id: id,
  name: 'Milk',
  entryDate: DateTime.parse('2026-02-19T10:00:00Z'),
  storeName: 'Store',
  quantity: quantity,
  initialQuantity: quantity,
  unitPrice: 1,
);

({ProviderContainer container, InventoryItemChanges changes}) _setup(
  _CountingRepository repository,
) {
  final container = ProviderContainer(
    retry: (_, _) => null,
    overrides: [
      inventoryItemRepositoryProvider.overrideWithValue(repository),
      inventoryActivityEventRepositoryProvider.overrideWithValue(
        NoActivityEvents(),
      ),
      inventoryDiscardEventRepositoryProvider.overrideWithValue(
        NoDiscardEvents(),
      ),
    ],
  );
  addTearDown(container.dispose);
  // The test's listeners are the only ones that keep the module alive.
  container
    ..listen(inventoryItemChangesProvider, (_, _) {})
    ..listen(inventoryItemsProvider, (_, _) {});
  return (
    container: container,
    changes: container.read(inventoryItemChangesProvider.notifier),
  );
}

int _quantityShown(ProviderContainer container) =>
    container.read(inventoryItemsProvider).requireValue.single.quantity;

void main() {
  group('guards before the queue', () {
    test('eat and throwAway below 1 give null without a read', () async {
      final repository = _CountingRepository([_item('a')]);
      final (:container, :changes) = _setup(repository);
      await container.listen(inventoryItemsProvider.future, (_, _) {}).read();

      expect(await changes.eat('a', 0), isNull);
      expect(await changes.eat('a', -1), isNull);
      expect(
        await changes.throwAway('a', 0, InventoryDiscardReason.other),
        isNull,
      );

      expect(repository.reads, 0);
      expect(repository.writes, 0);
    });

    test('restore with no map or an amount below 1 gives false', () async {
      final repository = _CountingRepository([_item('a')]);
      final (:container, :changes) = _setup(repository);
      await container.listen(inventoryItemsProvider.future, (_, _) {}).read();

      expect(await changes.restore(const {}), isFalse);
      expect(await changes.restore({'a': 1, 'b': 0}), isFalse);

      expect(repository.reads, 0);
      expect(repository.writes, 0);
    });

    test('undoThrowAway with amount below 1 or a blank event id gives '
        'false', () async {
      final repository = _CountingRepository([_item('a')]);
      final (:container, :changes) = _setup(repository);
      await container.listen(inventoryItemsProvider.future, (_, _) {}).read();

      expect(
        await changes.undoThrowAway(
          itemId: 'a',
          amount: 0,
          discardEventId: 'e',
        ),
        isFalse,
      );
      expect(
        await changes.undoThrowAway(
          itemId: 'a',
          amount: 1,
          discardEventId: ' ',
        ),
        isFalse,
      );

      expect(repository.reads, 0);
      expect(repository.writes, 0);
    });
  });

  test('two changes started together run one after the other', () async {
    final repository = _CountingRepository([_item('a')])
      ..hold = Completer<void>();
    final (:container, :changes) = _setup(repository);
    await container.listen(inventoryItemsProvider.future, (_, _) {}).read();

    final first = changes.eat('a', 2);
    final second = changes.eat('a', 2);
    await pumpEventQueue();

    expect(repository.reads, 1, reason: 'the second waits for the first');
    repository.hold!.complete();
    final results = await Future.wait([first, second]);

    expect(repository.reads, 2);
    expect(results.map((result) => result?.removedAmount), [2, 2]);
    expect(repository.items.single.quantity, 1);
    expect(_quantityShown(container), 1);
  });

  group('publish', () {
    test('a write shows its list, though the stream sends nothing', () async {
      final repository = _CountingRepository([_item('a')]);
      final (:container, :changes) = _setup(repository);
      await container.listen(inventoryItemsProvider.future, (_, _) {}).read();

      final result = await changes.eat('a', 2);

      expect(result?.removedAmount, 2);
      expect(_quantityShown(container), 3);
    });

    test('a refresh during the write stops the publish', () async {
      final repository = _CountingRepository([_item('a')])
        ..hold = Completer<void>();
      final (:container, :changes) = _setup(repository);
      await container.listen(inventoryItemsProvider.future, (_, _) {}).read();

      final eating = changes.eat('a', 2);
      await pumpEventQueue();
      await container.read(inventoryItemsProvider.notifier).refresh();
      repository.hold!.complete();
      final result = await eating;

      expect(result?.removedAmount, 2, reason: 'the write itself happened');
      expect(repository.items.single.quantity, 3);
      expect(_quantityShown(container), 5, reason: 'the old list stays shown');
    });
  });

  test('a disposed module turns a change down', () async {
    final repository = _CountingRepository([_item('a')]);
    final (:container, :changes) = _setup(repository);
    await container.listen(inventoryItemsProvider.future, (_, _) {}).read();
    container.dispose();

    expect(await changes.eat('a', 1), isNull);
    expect(await changes.restore({'a': 1}), isFalse);
    expect(await changes.add(_item('b')), isFalse);
    expect(repository.writes, 0);
  });
}
