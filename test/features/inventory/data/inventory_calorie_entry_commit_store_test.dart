import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cryptography/cryptography.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/encrypted_payload.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/core/data/sealed_collection.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/data/calorie_log_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/household/application/household_key_session.dart';
import 'package:yamt/features/household/data/household_key_repository.dart';
import 'package:yamt/features/inventory/data/'
    'firestore_inventory_calorie_entry_commit_store.dart';
import 'package:yamt/features/inventory/domain/inventory_activity_event.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_consumption.dart';

const _usersCollection = 'users';
const _householdsCollection = 'households';
const _calorieEntriesCollection = 'calorie_entries';
const _inventoryItemsCollection = 'inventory_items';
const _activityEventsCollection = 'inventory_activity_events';
const _actor = InventoryActivityActor(userId: 'user-1', displayName: 'Alex');

CollectionReference<Map<String, dynamic>> _inventoryCollection({
  required FirebaseFirestore firestore,
  String householdId = 'household-1',
}) {
  return firestore
      .collection(_householdsCollection)
      .doc(householdId)
      .collection(_inventoryItemsCollection);
}

CollectionReference<Map<String, dynamic>> _entryCollection({
  required FirebaseFirestore firestore,
  String userId = 'user-1',
}) {
  return firestore
      .collection(_usersCollection)
      .doc(userId)
      .collection(_calorieEntriesCollection);
}

CollectionReference<Map<String, dynamic>> _activityCollection({
  required FirebaseFirestore firestore,
  String householdId = 'household-1',
}) {
  return firestore
      .collection(_householdsCollection)
      .doc(householdId)
      .collection(_activityEventsCollection);
}

InventoryItem _inventoryItem({int currentAmount = 750}) {
  return InventoryItem.create(
    id: 'inventory-1',
    name: 'Milk',
    entryDate: DateTime.parse('2026-03-27T10:00:00Z'),
    storeName: 'Store',
    quantity: 1,
    initialAmount: 1000,
    currentAmount: currentAmount,
    amountUnit: InventoryAmountUnit.milliliter,
  );
}

CalorieEntry _entry() {
  return CalorieEntry.create(
    id: 'entry-1',
    userId: 'user-1',
    name: 'Milk',
    mealType: MealType.breakfast,
    consumedAmount: 250,
    consumedUnit: ConsumedUnit.milliliters,
    per100Kcal: 60,
    per100Protein: 3.2,
    per100Carbs: 4.8,
    per100Fat: 1.5,
    sourceInventoryItemId: 'inventory-1',
    sourceInventoryAmountToRestore: 250,
    loggedAt: DateTime(2026, 3, 27, 8),
    createdAt: DateTime(2026, 3, 27, 8),
    updatedAt: DateTime(2026, 3, 27, 8),
  );
}

late PayloadCipher _cipher;
late SecretKey _householdKey;

HouseholdCipher _household(String householdId) {
  return (
    householdId: householdId,
    key: _householdKey,
    cipher: PayloadCipher(_householdKey),
  );
}

SealedCollection _sealedItems(
  FirebaseFirestore firestore, {
  String householdId = 'household-1',
}) {
  return SealedCollection(
    _inventoryCollection(firestore: firestore, householdId: householdId),
    cipher: PayloadCipher(_householdKey),
    plaintextFields: inventoryItemPlaintextFields,
  );
}

Future<void> _putItem(
  FirebaseFirestore firestore,
  Map<String, dynamic> json, {
  String householdId = 'household-1',
  String itemId = 'inventory-1',
}) async {
  final items = _sealedItems(firestore, householdId: householdId);
  await items.reference.doc(itemId).set(await items.seal(itemId, json));
}

Future<Map<String, dynamic>> _openItem(
  FirebaseFirestore firestore, {
  String householdId = 'household-1',
  String itemId = 'inventory-1',
}) async {
  final items = _sealedItems(firestore, householdId: householdId);
  final snapshot = await items.reference.doc(itemId).get();
  return <String, dynamic>{'id': snapshot.id, ...?await items.open(snapshot)};
}

Future<List<Map<String, dynamic>>> _openActivity(
  FirebaseFirestore firestore, {
  String householdId = 'household-1',
}) async {
  final events = SealedCollection(
    _activityCollection(firestore: firestore, householdId: householdId),
    cipher: PayloadCipher(_householdKey),
    plaintextFields: inventoryActivityEventPlaintextFields,
  );
  final opened = await events.openAll(await events.reference.get());
  return opened.map((document) => document.data).toList();
}

FirestoreCalorieLogRepository _diary(FirebaseFirestore firestore, String uid) =>
    FirestoreCalorieLogRepository(
      dataCipher: (uid: uid, cipher: _cipher),
      firestore: firestore,
    );

Future<Map<String, dynamic>> _decrypted(
  DocumentSnapshot<Map<String, dynamic>> snapshot,
) {
  return _cipher.decryptJson(
    snapshot.data()!['payload'] as String,
    aad: snapshot.reference.path,
  );
}

void main() {
  setUpAll(() async {
    _cipher = PayloadCipher(await PayloadCipher.newDataKey());
    _householdKey = await PayloadCipher.newDataKey();
  });
  test(
    'commitEntryAndInventoryItems saves entry and reduces inventory together',
    () async {
      final firestore = FakeFirebaseFirestore();
      await _putItem(firestore, _inventoryItem().toJson());

      final store = FirestoreInventoryCalorieEntryCommitStore(
        firestore: firestore,
        diary: _diary(firestore, 'user-1'),
        householdCipher: _household('household-1'),
        actor: _actor,
      );

      final result = (await store.commitEntryAndInventoryItems(
        entry: _entry(),
        pendingConsumptions: [
          const PendingInventoryConsumption(
            id: 'pending-1',
            itemId: 'inventory-1',
            amount: 250,
          ),
        ],
      ))?.single;

      expect(result, isNotNull);
      expect(result?.itemId, 'inventory-1');
      expect(result?.quantity, 1);
      expect(result?.currentAmount, 500);
      await pumpEventQueue();

      final savedEntrySnapshot = await _entryCollection(firestore: firestore)
          .doc('entry-1')
          .get();
      expect(savedEntrySnapshot.exists, isTrue);
      expect(
        savedEntrySnapshot.data()!.keys,
        unorderedEquals(<String>['payload', 'logged_at']),
      );
      expect(
        (await _decrypted(savedEntrySnapshot))['source_inventory_item_id'],
        'inventory-1',
      );

      final rawItem = await _inventoryCollection(firestore: firestore)
          .doc('inventory-1')
          .get();
      expect(
        rawItem.data()!.keys,
        unorderedEquals(<String>[
          encryptedPayloadField,
          ...inventoryItemPlaintextFields,
        ]),
      );
      final savedItem = InventoryItem.fromJson(await _openItem(firestore));
      expect(savedItem.name, 'Milk');
      expect(savedItem.currentAmount, 500);
      expect(savedItem.initialAmount, 1000);
      expect(savedItem.amountScale, 1);
      expect(savedItem.quantity, 1);
      expect(savedItem.lastConsumedAt, _entry().loggedAt);

      final activitySnapshot = await _activityCollection(firestore: firestore)
          .get();
      expect(
        activitySnapshot.docs.single.data().keys,
        unorderedEquals(<String>[encryptedPayloadField, 'happened_at']),
      );
      final activityEvent = InventoryActivityEvent.fromJson(
        (await _openActivity(firestore)).single,
      );
      expect(activityEvent.type, InventoryActivityEventType.itemConsumed);
      expect(activityEvent.actorUserId, 'user-1');
      expect(activityEvent.actorDisplayName, 'Alex');
      expect(activityEvent.itemId, 'inventory-1');
      expect(activityEvent.amount, 250);
      expect(activityEvent.beforeCurrentAmount, 750);
      expect(activityEvent.afterCurrentAmount, 500);
    },
  );

  test(
    'commitEntryAndInventoryItems fails when pending amount exceeds stock',
    () async {
      final firestore = FakeFirebaseFirestore();
      await _putItem(firestore, _inventoryItem(currentAmount: 100).toJson());

      final store = FirestoreInventoryCalorieEntryCommitStore(
        firestore: firestore,
        diary: _diary(firestore, 'user-1'),
        householdCipher: _household('household-1'),
        actor: _actor,
      );

      final result = (await store.commitEntryAndInventoryItems(
        entry: _entry(),
        pendingConsumptions: [
          const PendingInventoryConsumption(
            id: 'pending-1',
            itemId: 'inventory-1',
            amount: 250,
          ),
        ],
      ))?.single;

      expect(result, isNull);

      final savedEntrySnapshot = await _entryCollection(firestore: firestore)
          .doc('entry-1')
          .get();
      expect(savedEntrySnapshot.exists, isFalse);

      final savedItem = InventoryItem.fromJson(await _openItem(firestore));
      expect(savedItem.currentAmount, 100);
    },
  );

  test(
    'commitEntryAndInventoryItems preserves unknown inventory document fields',
    () async {
      final firestore = FakeFirebaseFirestore();
      final itemJson = _inventoryItem().toJson()
        ..['custom_server_flag'] = true
        ..['notes'] = 'keep me';
      await _putItem(firestore, itemJson);

      final store = FirestoreInventoryCalorieEntryCommitStore(
        firestore: firestore,
        diary: _diary(firestore, 'user-1'),
        householdCipher: _household('household-1'),
        actor: _actor,
      );

      (await store.commitEntryAndInventoryItems(
        entry: _entry(),
        pendingConsumptions: [
          const PendingInventoryConsumption(
            id: 'pending-1',
            itemId: 'inventory-1',
            amount: 250,
          ),
        ],
      ))?.single;
      await pumpEventQueue();

      final savedItem = await _openItem(firestore);
      expect(savedItem['custom_server_flag'], isTrue);
      expect(savedItem['notes'], 'keep me');
      expect(savedItem['current_amount'], 500);
    },
  );

  test('commitEntryAndInventoryItems writes stock to the household '
      'and the entry to the user', () async {
    final firestore = FakeFirebaseFirestore();
    await _putItem(
      firestore,
      _inventoryItem().toJson(),
      householdId: 'household-shared',
    );

    final store = FirestoreInventoryCalorieEntryCommitStore(
      firestore: firestore,
      diary: _diary(firestore, 'member-1'),
      householdCipher: _household('household-shared'),
      actor: const InventoryActivityActor(
        userId: 'member-1',
        displayName: 'Jamie',
      ),
    );
    final entry = _entry().copyWith(userId: 'member-1');

    final result = (await store.commitEntryAndInventoryItems(
      entry: entry,
      pendingConsumptions: const [
        PendingInventoryConsumption(
          id: 'pending-1',
          itemId: 'inventory-1',
          amount: 250,
        ),
      ],
    ))?.single;

    expect(result, isNotNull);
    await pumpEventQueue();

    final savedEntry = await _entryCollection(
      firestore: firestore,
      userId: 'member-1',
    ).doc('entry-1').get();
    final savedItem = await _openItem(
      firestore,
      householdId: 'household-shared',
    );

    expect(savedEntry.exists, isTrue);
    expect((await _decrypted(savedEntry))['user_id'], 'member-1');
    expect(savedItem['current_amount'], 500);
    final activity = await _openActivity(
      firestore,
      householdId: 'household-shared',
    );
    expect(activity.single['actor_user_id'], 'member-1');
  });

  group('commitEntryAndInventoryItems', () {
    const milk = PendingInventoryConsumption(
      id: 'pending-1',
      itemId: 'inventory-1',
      amount: 250,
    );
    const bread = PendingInventoryConsumption(
      id: 'pending-2',
      itemId: 'inventory-2',
      amount: 1,
    );

    Future<FirestoreInventoryCalorieEntryCommitStore> storeWithItems(
      FakeFirebaseFirestore firestore, {
      int breadQuantity = 2,
    }) async {
      await _putItem(firestore, _inventoryItem().toJson());
      await _putItem(
        firestore,
        InventoryItem.create(
          id: 'inventory-2',
          name: 'Bread',
          entryDate: DateTime.parse('2026-03-27T10:00:00Z'),
          storeName: 'Store',
          quantity: breadQuantity,
          initialQuantity: 2,
        ).toJson(),
        itemId: 'inventory-2',
      );
      return FirestoreInventoryCalorieEntryCommitStore(
        firestore: firestore,
        diary: _diary(firestore, 'user-1'),
        householdCipher: _household('household-1'),
        actor: _actor,
      );
    }

    test('saves the entry and reduces every item in one write', () async {
      final firestore = FakeFirebaseFirestore();
      final store = await storeWithItems(firestore);

      final results = await store.commitEntryAndInventoryItems(
        entry: _entry(),
        pendingConsumptions: const [milk, bread],
      );
      await pumpEventQueue();

      expect(results?.map((result) => result.itemId), [
        'inventory-1',
        'inventory-2',
      ]);
      final entry = await _entryCollection(firestore: firestore)
          .doc('entry-1')
          .get();
      expect(entry.exists, isTrue);
      expect((await _openItem(firestore))['current_amount'], 500);
      final savedBread = await _openItem(firestore, itemId: 'inventory-2');
      expect(savedBread['quantity'], 1);
      expect(await _openActivity(firestore), hasLength(2));
    });

    test('writes nothing when one item has too little stock', () async {
      final firestore = FakeFirebaseFirestore();
      final store = await storeWithItems(firestore, breadQuantity: 0);

      final results = await store.commitEntryAndInventoryItems(
        entry: _entry(),
        pendingConsumptions: const [milk, bread],
      );
      await pumpEventQueue();

      expect(results, isNull);
      final entry = await _entryCollection(firestore: firestore)
          .doc('entry-1')
          .get();
      expect(entry.exists, isFalse);
      expect((await _openItem(firestore))['current_amount'], 750);
    });

    test('rejects the same item twice', () async {
      final firestore = FakeFirebaseFirestore();
      final store = await storeWithItems(firestore);

      final results = await store.commitEntryAndInventoryItems(
        entry: _entry(),
        pendingConsumptions: const [
          milk,
          PendingInventoryConsumption(
            id: 'pending-3',
            itemId: 'inventory-1',
            amount: 100,
          ),
        ],
      );

      expect(results, isNull);
    });
  });

  group('K10: an old piece item without a scale', () {
    Future<FirestoreInventoryCalorieEntryCommitStore> storeWithEggs(
      FakeFirebaseFirestore firestore,
    ) async {
      final legacy = {
        ...InventoryItem.create(
          id: 'inventory-1',
          name: 'Eier',
          entryDate: DateTime.utc(2026, 3),
          storeName: 'Store',
          quantity: 6,
          initialAmount: 6,
          currentAmount: 6,
          amountUnit: InventoryAmountUnit.piece,
        ).toJson(),
        'initial_amount': 6,
        'current_amount': 6,
      }..remove('amount_scale');
      await _putItem(firestore, legacy);
      return FirestoreInventoryCalorieEntryCommitStore(
        firestore: firestore,
        diary: _diary(firestore, 'user-1'),
        householdCipher: _household('household-1'),
        actor: _actor,
      );
    }

    const onePiece = PendingInventoryConsumption(
      id: 'pending-1',
      itemId: 'inventory-1',
      amount: inventoryPieceAmountScale,
    );

    test('K10: eating one piece stores 5 of 6 pieces', () async {
      final firestore = FakeFirebaseFirestore();
      final store = await storeWithEggs(firestore);

      await store.commitEntryAndInventoryItems(
        entry: _entry(),
        pendingConsumptions: const [onePiece],
      );
      await pumpEventQueue();

      final stored = InventoryItem.fromJson(await _openItem(firestore));
      expect(stored.amountScale, inventoryPieceAmountScale);
      expect(stored.currentAmount, 5000);
      expect(stored.initialAmount, 6000);
    });

    test('K10: restoring the eaten piece stores 6 of 6 pieces', () async {
      final firestore = FakeFirebaseFirestore();
      final store = await storeWithEggs(firestore);
      await store.commitEntryAndInventoryItems(
        entry: _entry(),
        pendingConsumptions: const [onePiece],
      );
      await pumpEventQueue();

      await store.deleteEntryAndRestoreItems(
        entry: _entry(),
        amountsByItemId: {'inventory-1': inventoryPieceAmountScale},
      );
      await pumpEventQueue();

      final stored = InventoryItem.fromJson(await _openItem(firestore));
      expect(stored.amountScale, inventoryPieceAmountScale);
      expect(stored.currentAmount, 6000);
      expect(stored.initialAmount, 6000);
    });
  });

  test('a piece item with a stored scale keeps its pieces', () async {
    final firestore = FakeFirebaseFirestore();
    await _putItem(
      firestore,
      InventoryItem.create(
        id: 'inventory-1',
        name: 'Eier',
        entryDate: DateTime.utc(2026, 3),
        storeName: 'Store',
        quantity: 6,
        initialAmount: 6 * inventoryPieceAmountScale,
        currentAmount: 6 * inventoryPieceAmountScale,
        amountScale: inventoryPieceAmountScale,
        amountUnit: InventoryAmountUnit.piece,
      ).toJson(),
    );
    final store = FirestoreInventoryCalorieEntryCommitStore(
      firestore: firestore,
      diary: _diary(firestore, 'user-1'),
      householdCipher: _household('household-1'),
      actor: _actor,
    );

    await store.commitEntryAndInventoryItems(
      entry: _entry(),
      pendingConsumptions: const [
        PendingInventoryConsumption(
          id: 'pending-1',
          itemId: 'inventory-1',
          amount: inventoryPieceAmountScale,
        ),
      ],
    );
    await pumpEventQueue();

    final stored = InventoryItem.fromJson(await _openItem(firestore));
    expect(stored.amountScale, inventoryPieceAmountScale);
    expect(stored.currentAmount, 5 * inventoryPieceAmountScale);
    expect(stored.initialAmount, 6 * inventoryPieceAmountScale);
  });

  test('the diary cache follows the commits of the store', () async {
    final firestore = FakeFirebaseFirestore();
    await _putItem(firestore, _inventoryItem(currentAmount: 100).toJson());
    final diary = _diary(firestore, 'user-1');
    final store = FirestoreInventoryCalorieEntryCommitStore(
      firestore: firestore,
      diary: diary,
      householdCipher: _household('household-1'),
      actor: _actor,
    );

    await store.commitEntryAndInventoryItems(
      entry: _entry(),
      pendingConsumptions: [
        const PendingInventoryConsumption(
          id: 'pending-1',
          itemId: 'inventory-1',
          amount: 500,
        ),
      ],
    );
    expect(diary.cachedById('entry-1'), isNull);

    await store.commitEntryAndInventoryItems(
      entry: _entry(),
      pendingConsumptions: [
        const PendingInventoryConsumption(
          id: 'pending-1',
          itemId: 'inventory-1',
          amount: 50,
        ),
      ],
    );
    expect(diary.cachedById('entry-1')?.userId, 'user-1');

    await store.deleteEntryAndRestoreItems(
      entry: _entry(),
      amountsByItemId: {'inventory-1': 50},
    );
    expect(diary.cachedById('entry-1'), isNull);
  });
}
