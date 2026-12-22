import 'dart:async';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/app_version_config_repository.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/core/domain/app_update_status.dart';
import 'package:yamt/core/provider/session_shutdown_controller.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

const _household = 'household-1';

/// The store that records the writes and can interfere with them; everything
/// else goes to the real Firestore store on the fake Firestore.
class _RecordingStore
    implements InventoryItemStore, InventoryItemStoredUpdateStore {
  new(this._inner);

  final FirestoreInventoryItemStore _inner;

  /// The ids of every transaction that was asked for, in order.
  final List<String> updateCalls = <String>[];

  /// The ids of the transactions that wrote.
  final List<String> updated = <String>[];

  /// Full writes of an item (the migration must not use them).
  final List<String> saved = <String>[];
  int deletes = 0;

  /// Ids whose transaction fails the way an offline one does: it throws
  /// (architecture/errors.md: a failure is an exception).
  Set<String> failing = <String>{};

  /// Runs before a transaction starts: the world changes under the pass.
  Future<void> Function(String id)? beforeUpdate;

  // The migration writes item by item, never all at once.
  @override
  Future<Set<String>> updateStoredEach({
    required String householdId,
    required Iterable<String> ids,
    required Map<String, dynamic>? Function(
      String id,
      Map<String, dynamic> stored,
    )
    change,
  }) => _inner.updateStoredEach(
    householdId: householdId,
    ids: ids,
    change: change,
  );

  @override
  Future<bool> updateStored({
    required String householdId,
    required String id,
    required Map<String, dynamic>? Function(Map<String, dynamic> stored) change,
  }) async {
    updateCalls.add(id);
    await beforeUpdate?.call(id);
    if (failing.contains(id)) throw StateError('transaction failed: $id');
    final written = await _inner.updateStored(
      householdId: householdId,
      id: id,
      change: change,
    );
    if (written) updated.add(id);
    return written;
  }

  @override
  Future<List<InventoryItemDocument>> readAll({required String householdId}) =>
      _inner.readAll(householdId: householdId);

  @override
  Future<List<InventoryItemDocument>> readAllLocal({
    required String householdId,
  }) => _inner.readAllLocal(householdId: householdId);

  @override
  Stream<List<InventoryItemDocument>> watchAll({required String householdId}) =>
      _inner.watchAll(householdId: householdId);

  @override
  Future<bool> save({
    required String householdId,
    required String id,
    required Map<String, dynamic> data,
  }) async {
    saved.add(id);
    return await _inner.save(householdId: householdId, id: id, data: data);
  }

  @override
  Future<bool> delete({required String householdId, required String id}) async {
    deletes += 1;
    return await _inner.delete(householdId: householdId, id: id);
  }

  @override
  Future<bool> upsertAll({
    required String householdId,
    required Map<String, Map<String, dynamic>> documentsById,
  }) =>
      _inner.upsertAll(householdId: householdId, documentsById: documentsById);
}

final DateTime _added = DateTime(2026, 11, 20, 20);

InventoryItem _byHand(String id, {DateTime? lastUse, int amount = 0}) =>
    InventoryItem.create(
      id: id,
      name: 'Lasagne $id',
      entryDate: _added,
      storeName: 'Manual',
      quantity: amount > 0 ? 1 : 0,
      weight: '500 g',
      initialAmount: 500,
      currentAmount: amount,
      amountUnit: InventoryAmountUnit.gram,
      origin: InventoryItemOrigin.manualAdd,
      lastConsumedAt: lastUse,
    );

// Old row as the app stored it before the change: no never_stocked.
final InventoryItem _directEat = _byHand('direct', lastUse: _added);
final InventoryItem _stockedUp = _byHand(
  'stocked',
  lastUse: _added.add(const Duration(hours: 5)),
);
final InventoryItem _someLeft = _byHand('left', lastUse: _added, amount: 200);
final InventoryItem _receipt = InventoryItem.create(
  id: 'receipt',
  name: 'Milch',
  entryDate: _added,
  storeName: 'Store',
  quantity: 0,
  receiptId: 'receipt-1',
  lastConsumedAt: _added,
);

Map<String, dynamic> _old(InventoryItem item) =>
    item.toJson()..remove('never_stocked');

class _Setup {
  const new(this.store, this.recording);

  final FirestoreInventoryItemStore store;
  final _RecordingStore recording;
}

Future<_Setup> _seed(List<Map<String, dynamic>> documents) async {
  final store = FirestoreInventoryItemStore(
    firestore: FakeFirebaseFirestore(),
    cipher: PayloadCipher(await PayloadCipher.newDataKey()),
  );
  for (final data in documents) {
    await store.save(
      householdId: _household,
      id: data['id'] as String,
      data: data,
    );
  }
  return _Setup(store, _RecordingStore(store));
}

/// Opens the Vorrat over [setup] with [status] and gives the migration its
/// time.
Future<ProviderContainer> _open(
  _Setup setup, {
  AppUpdateStatus status = const AppUpToDate(),
}) async {
  final repository = FirestoreInventoryItemRepository(
    household: (householdId: _household, store: setup.recording),
    sessionShutdownSignal: SessionShutdownSignal(),
  );
  final container = ProviderContainer(
    overrides: [
      inventoryItemRepositoryProvider.overrideWithValue(repository),
      appUpdateStatusProvider.overrideWith((ref) => Stream.value(status)),
    ],
  );
  addTearDown(container.dispose);
  container.listen(inventoryItemsProvider, (_, _) {});
  await container.read(inventoryItemsProvider.future);
  for (var i = 0; i < 20; i++) {
    await Future<void>.delayed(const Duration(milliseconds: 10));
    await pumpEventQueue();
  }
  return container;
}

Future<Map<String, Map<String, dynamic>>> _stored(_Setup setup) async => {
  for (final doc in await setup.store.readAll(householdId: _household))
    doc.id: doc.data,
};

// Source: K77 "What I ate before this change is treated the same" in
// lib/features/shoppinglist/CRITERIA.md, hygiene.md (migration waits for a
// known update status, never runs below the minimum version), and the review
// blocker "write only the documents without the field" (data safety: a
// document that has the field is never touched, and a write keeps what the
// server holds now).
void main() {
  test('old documents: only the direct eat row is marked, all gain the field, '
      'nothing is deleted or changed otherwise', () async {
    final items = [_directEat, _stockedUp, _someLeft, _receipt];
    final setup = await _seed([for (final item in items) _old(item)]);

    final container = await _open(setup);

    final stored = await _stored(setup);
    expect(stored.keys.toSet(), {'direct', 'stocked', 'left', 'receipt'});
    expect(stored['direct']!['never_stocked'], isTrue);
    for (final id in ['stocked', 'left', 'receipt']) {
      expect(stored[id]!['never_stocked'], isFalse, reason: id);
    }
    for (final item in items) {
      expect(
        stored[item.id]!..remove('never_stocked'),
        item.toJson()..remove('never_stocked'),
        reason: 'no other field of ${item.id} changed',
      );
    }
    expect(setup.recording.updated.toSet(), stored.keys.toSet());
    expect(setup.recording.saved, isEmpty, reason: 'no whole-item write');
    expect(setup.recording.deletes, 0);
    final inApp = container.read(inventoryItemsProvider).value!;
    expect(inApp.firstWhere((i) => i.id == 'direct').neverStocked, isTrue);
    expect(inApp.firstWhere((i) => i.id == 'stocked').neverStocked, isFalse);
  });

  test('a second start writes nothing', () async {
    final setup = await _seed([_old(_directEat), _old(_stockedUp)]);
    await _open(setup);
    setup.recording.updated.clear();

    await _open(setup);

    expect(setup.recording.updated, isEmpty);
    expect(setup.recording.saved, isEmpty);
    expect((await _stored(setup))['direct']!['never_stocked'], isTrue);
  });

  test('documents that all have the field are never touched, also a row '
      'that looks like an old direct eat', () async {
    final setup = await _seed([
      _directEat.toJson(),
      _stockedUp.toJson(),
      _receipt.toJson(),
    ]);

    await _open(setup);

    expect(setup.recording.updateCalls, isEmpty);
    expect(setup.recording.saved, isEmpty);
    expect((await _stored(setup))['direct']!['never_stocked'], isFalse);
  });

  test(
    'one old document among migrated ones: only that one is written',
    () async {
      final setup = await _seed([
        _old(_directEat),
        _stockedUp.toJson(),
        _receipt.toJson(),
      ]);

      await _open(setup);

      expect(setup.recording.updateCalls, ['direct']);
      expect(setup.recording.updated, ['direct']);
      expect((await _stored(setup))['direct']!['never_stocked'], isTrue);
    },
  );

  test('below the minimum version nothing is written', () async {
    final setup = await _seed([_old(_directEat), _old(_stockedUp)]);

    await _open(setup, status: const AppUpdateRequired());

    expect(setup.recording.updateCalls, isEmpty);
    final stored = await _stored(setup);
    expect(stored['direct']!.containsKey('never_stocked'), isFalse);
  });

  test('a failing transaction writes nothing, the items stay and the Vorrat '
      'loads', () async {
    final setup = await _seed([_old(_directEat), _old(_stockedUp)]);
    setup.recording.failing = {'direct', 'stocked'};

    final container = await _open(setup);

    final inApp = container.read(inventoryItemsProvider).value!;
    expect(inApp.map((i) => i.id).toSet(), {'direct', 'stocked'});
    final stored = await _stored(setup);
    expect(stored['direct']!.containsKey('never_stocked'), isFalse);
    expect(stored.keys.toSet(), {'direct', 'stocked'});
    expect(setup.recording.updated, isEmpty);
  });

  // Source: architecture/errors.md, PR review 2026-12-05 (one failing
  // document does not stop the rest; a failed one is not counted as done).
  test('one transaction fails: the others are still written, the failed '
      'one is not done and is picked up at the next start', () async {
    final setup = await _seed([
      _old(_directEat),
      _old(_stockedUp),
      _old(_someLeft),
    ]);
    setup.recording.failing = {'stocked'};

    final container = await _open(setup);

    final inApp = container.read(inventoryItemsProvider).value!;
    expect(inApp.map((i) => i.id).toSet(), {'direct', 'stocked', 'left'});
    final stored = await _stored(setup);
    expect(setup.recording.updateCalls.toSet(), {'direct', 'stocked', 'left'});
    expect(setup.recording.updated.toSet(), {'direct', 'left'});
    expect(stored['direct']!['never_stocked'], isTrue);
    expect(stored['left']!['never_stocked'], isFalse);
    expect(stored['stocked']!.containsKey('never_stocked'), isFalse);

    setup.recording.failing = {};
    setup.recording.updated.clear();
    await _open(setup);

    expect(setup.recording.updated, ['stocked']);
    expect((await _stored(setup))['stocked']!['never_stocked'], isFalse);
  });

  test('the document changed on the server meanwhile: the write keeps the '
      'newer stock and only adds the field', () async {
    final setup = await _seed([_old(_someLeft)]);
    setup.recording.beforeUpdate = (id) async {
      // Someone else eats from it between the list read and the write.
      await setup.store.save(
        householdId: _household,
        id: id,
        data: _old(_someLeft.copyWith(currentAmount: 50)),
      );
    };

    await _open(setup);

    final stored = (await _stored(setup))['left']!;
    expect(stored['current_amount'], 50);
    expect(stored['never_stocked'], isFalse);
    expect(
      stored..remove('never_stocked'),
      _someLeft.copyWith(currentAmount: 50).toJson()..remove('never_stocked'),
    );
  });

  test('the document deleted meanwhile is not brought back', () async {
    final setup = await _seed([_old(_directEat), _old(_stockedUp)]);
    setup.recording.beforeUpdate = (id) async {
      if (id == 'direct') {
        await setup.store.delete(householdId: _household, id: id);
      }
    };

    await _open(setup);

    final stored = await _stored(setup);
    expect(stored.keys.toSet(), {'stocked'});
    expect(setup.recording.updated, ['stocked']);
  });

  test('the fresh document already has the field: no write', () async {
    final setup = await _seed([_old(_stockedUp)]);
    final newer = _stockedUp.copyWith(neverStocked: true).toJson();
    setup.recording.beforeUpdate = (id) async {
      await setup.store.save(householdId: _household, id: id, data: newer);
    };

    await _open(setup);

    expect(setup.recording.updateCalls, ['stocked']);
    expect(setup.recording.updated, isEmpty);
    expect((await _stored(setup))['stocked'], newer);
  });

  test(
    'a rebuild of the Vorrat while a pass runs starts no second pass',
    () async {
      final setup = await _seed([_old(_directEat)]);
      final release = Completer<void>();
      setup.recording.beforeUpdate = (_) => release.future;

      final container = await _open(setup);
      container.invalidate(inventoryItemsProvider);
      await container.read(inventoryItemsProvider.future);
      for (var i = 0; i < 10; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
        await pumpEventQueue();
      }
      release.complete();
      for (var i = 0; i < 10; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
        await pumpEventQueue();
      }

      expect(setup.recording.updateCalls, ['direct']);
      expect((await _stored(setup))['direct']!['never_stocked'], isTrue);
    },
  );

  test('a document that an older app rewrote without the field is picked up '
      'at the next start', () async {
    final setup = await _seed([_old(_directEat), _old(_receipt)]);
    await _open(setup);
    expect((await _stored(setup))['direct']!['never_stocked'], isTrue);
    // The older app saves the receipt item again, without the field.
    await setup.store.save(
      householdId: _household,
      id: 'receipt',
      data: _old(_receipt.copyWith(name: 'Milch 1,5 %')),
    );
    setup.recording.updated.clear();

    await _open(setup);

    final stored = await _stored(setup);
    expect(setup.recording.updated, ['receipt']);
    expect(stored['receipt']!['never_stocked'], isFalse);
    expect(
      (stored['receipt']!['product_snapshot'] as Map<String, dynamic>)['name'],
      'Milch 1,5 %',
    );
  });
}
