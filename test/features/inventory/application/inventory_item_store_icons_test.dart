import 'dart:async';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/app_version_config_repository.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/core/domain/app_update_status.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/core/domain/known_item_icons.dart';
import 'package:yamt/core/provider/session_shutdown_controller.dart';
import 'package:yamt/features/inventory/application/inventory_item_changes.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/data/inventory_activity_event_repository.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_activity_event.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import '../support/hooked_item_store.dart';

const _household = 'household-1';

class _History implements InventoryActivityEventRepository {
  final List<InventoryActivityEvent> events = [];

  @override
  Stream<List<InventoryActivityEvent>> watchRecent({int limit = 50}) =>
      Stream.value(const []);

  @override
  Future<bool> appendAll(List<InventoryActivityEvent> events) async {
    this.events.addAll(events);
    return true;
  }
}

InventoryItem _milk({String name = 'Milch', int amount = 500}) =>
    InventoryItem.create(
      id: 'milk',
      name: name,
      entryDate: DateTime(2026, 11, 20),
      storeName: 'Aldi',
      quantity: 1,
      weight: '500 g',
      initialAmount: 500,
      currentAmount: amount,
      amountUnit: InventoryAmountUnit.gram,
    );

const _milchIcon = ItemIcon(name: 'milch', generation: 1);
const ItemIconToStore _forMilk = (name: 'Milch', icon: _milchIcon);

class _World {
  const new(this.store, this.inner, this.container, this.history);

  final HookedItemStore store;
  final FirestoreInventoryItemStore inner;
  final ProviderContainer container;
  final _History history;

  Future<void> storeIcons(Map<String, ItemIconToStore> icons) =>
      container.read(inventoryItemChangesProvider.notifier).storeIcons(icons);

  Future<Map<String, dynamic>?> stored(String id) async => [
    for (final doc in await inner.readAll(householdId: _household))
      if (doc.id == id) doc.data,
  ].firstOrNull;
}

Future<_World> _open(List<InventoryItem> items) async {
  final inner = FirestoreInventoryItemStore(
    firestore: FakeFirebaseFirestore(),
    cipher: PayloadCipher(await PayloadCipher.newDataKey()),
  );
  for (final item in items) {
    await inner.save(householdId: _household, id: item.id, data: item.toJson());
  }
  final store = HookedItemStore(inner);
  final history = _History();
  final container = ProviderContainer(
    overrides: [
      inventoryItemRepositoryProvider.overrideWithValue(
        FirestoreInventoryItemRepository(
          household: (householdId: _household, store: store),
          sessionShutdownSignal: SessionShutdownSignal(),
        ),
      ),
      inventoryActivityEventRepositoryProvider.overrideWithValue(history),
      appUpdateStatusProvider.overrideWith(
        (ref) => Stream.value(const AppUpToDate()),
      ),
    ],
  );
  addTearDown(container.dispose);
  container
    ..listen(inventoryItemsProvider, (_, _) {})
    ..listen(inventoryItemChangesProvider, (_, _) {});
  await container.read(inventoryItemsProvider.future);
  await pumpEventQueue();
  return _World(store, inner, container, history);
}

Map<String, dynamic> _snapshot(Map<String, dynamic> stored) =>
    stored['product_snapshot'] as Map<String, dynamic>;

void main() {
  // Source: InventoryItemChanges.storeIcons (#967, stage 3a): the icon is
  // written in a transaction on the item as the server holds it.
  test('only the icon is written; everything else of the item is as it '
      'was, and no history is recorded', () async {
    final world = await _open([_milk()]);
    final before = (await world.stored('milk'))!;

    await world.storeIcons({'milk': _forMilk});

    final after = (await world.stored('milk'))!;
    expect(_snapshot(after)['icon'], {'name': 'milch', 'generation': 1});
    expect(
      {
        ...after,
        'product_snapshot': {..._snapshot(after)}..remove('icon'),
      },
      {
        ...before,
        'product_snapshot': {..._snapshot(before)}..remove('icon'),
      },
    );
    expect(world.store.written, ['milk']);
    expect(world.store.wholeSaves, isEmpty, reason: 'no whole-item write');
    expect(world.history.events, isEmpty);
  });

  test('an amount changed on another device meanwhile stays', () async {
    final world = await _open([_milk()]);
    world.store.beforeUpdate = (id) async {
      await world.inner.save(
        householdId: _household,
        id: id,
        data: _milk(amount: 120).toJson(),
      );
    };

    await world.storeIcons({'milk': _forMilk});

    final after = (await world.stored('milk'))!;
    expect(after['current_amount'], 120);
    expect(_snapshot(after)['icon'], {'name': 'milch', 'generation': 1});
  });

  test('an item renamed meanwhile is not written', () async {
    final world = await _open([_milk()]);
    world.store.beforeUpdate = (id) async {
      await world.inner.save(
        householdId: _household,
        id: id,
        data: _milk(name: 'Hafermilch').toJson(),
      );
    };

    await world.storeIcons({'milk': _forMilk});

    expect(world.store.written, isEmpty);
    final after = (await world.stored('milk'))!;
    expect(_snapshot(after)['name'], 'Hafermilch');
    expect(_snapshot(after).containsKey('icon'), isFalse);
  });

  test('an item that got a named icon meanwhile is not written', () async {
    final world = await _open([_milk()]);
    world.store.beforeUpdate = (id) async {
      final other = _milk().toJson();
      (other['product_snapshot'] as Map<String, dynamic>)['icon'] = {
        'name': 'kaese',
        'generation': 0,
      };
      await world.inner.save(householdId: _household, id: id, data: other);
    };

    await world.storeIcons({'milk': _forMilk});

    expect(world.store.written, isEmpty);
    expect(_snapshot((await world.stored('milk'))!)['icon'], {
      'name': 'kaese',
      'generation': 0,
    });
  });

  test('"nothing fits" of an older generation is replaced by a named '
      'icon', () async {
    final item = _milk().toJson();
    (item['product_snapshot'] as Map<String, dynamic>)['icon'] = {
      'name': null,
      'generation': 1,
    };
    final world = await _open([InventoryItem.fromJson(item)]);

    await world.storeIcons({
      'milk': (name: 'Milch', icon: const ItemIcon(name: 'ei', generation: 2)),
    });

    expect(_snapshot((await world.stored('milk'))!)['icon'], {
      'name': 'ei',
      'generation': 2,
    });
  });

  test(
    'an item deleted meanwhile is no error and nothing is written',
    () async {
      final world = await _open([_milk()]);

      await world.storeIcons({'ghost': _forMilk});

      expect(world.store.written, isEmpty);
      expect(world.store.wholeSaves, isEmpty);
      expect(world.history.events, isEmpty);
    },
  );

  test('offline it throws and nothing is written', () async {
    final world = await _open([_milk()]);
    world.store.offline = true;

    await expectLater(
      world.storeIcons({'milk': _forMilk}),
      throwsA(isA<StateError>()),
    );

    expect(world.store.written, isEmpty);
    expect(_snapshot((await world.stored('milk'))!).containsKey('icon'), false);
    expect(world.history.events, isEmpty);
  });
}
