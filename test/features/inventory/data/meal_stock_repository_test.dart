import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/encrypted_payload.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/household/application/household_data_scope.dart';
import 'package:yamt/features/inventory/application/'
    'prepared_meal_cooking_service.dart';
import 'package:yamt/features/inventory/application/'
    'prepared_meal_mutation_models.dart';
import 'package:yamt/features/inventory/application/'
    'prepared_meal_mutation_service.dart';
import 'package:yamt/features/inventory/data/inventory_activity_event_repository.dart';
import 'package:yamt/features/inventory/data/inventory_item_documents.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/meal_stock_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_activity_event.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';

import '../../../helpers/hooked_fake_firestore.dart';

const _actor = InventoryActivityActor(userId: 'user-1', displayName: 'Ada');
final _now = DateTime.utc(2026, 12, 26, 12);

InventoryItem _grams(String id, String name, int amount) =>
    InventoryItem.create(
      id: id,
      name: name,
      entryDate: DateTime.utc(2026, 12, 20),
      storeName: 'Store',
      quantity: 1,
      initialAmount: 1000,
      currentAmount: amount,
      amountUnit: InventoryAmountUnit.gram,
      nutrition: const GlobalFoodNutrition(
        qualityStatus: GlobalFoodNutritionQualityStatus.verified,
        per100Kcal: 100,
        per100Protein: 5,
        per100Carbs: 20,
        per100Fat: 1,
      ),
    );

PreparedMeal _meal(String id, {String name = 'Eintopf'}) => PreparedMeal(
  id: id,
  name: name,
  totalPortions: 4,
  remainingPortions: 4,
  totalKcal: 0,
  totalProtein: 0,
  totalCarbs: 0,
  totalFat: 0,
  createdAt: _now,
  updatedAt: _now,
  components: const [],
);

InventoryActivityEvent _event(String id, InventoryItem item) =>
    InventoryActivityEvent.fromStockChange(
      id: id,
      type: InventoryActivityEventType.itemUsedInPreparedMeal,
      actor: _actor,
      item: item,
      amount: 100,
      beforeQuantity: 1,
      afterQuantity: 1,
      beforeCurrentAmount: item.currentAmount,
      afterCurrentAmount: item.currentAmount - 100,
      happenedAt: _now,
    );

void main() {
  late PayloadCipher cipher;
  late HookedFakeFirestore firestore;
  late DocumentReference<Map<String, dynamic>> household;

  setUp(() async {
    cipher = PayloadCipher(await PayloadCipher.newDataKey());
    firestore = HookedFakeFirestore();
    household = firestore.collection('households').doc('household-1');
  });

  HouseholdDataScope scope() =>
      (householdId: 'household-1', firestore: firestore, cipher: cipher);

  MealStockRepository repository() => MealStockRepository(scope: scope());

  Future<Map<String, dynamic>> raw(String collection, String id) async {
    await pumpEventQueue();
    final snapshot = await household.collection(collection).doc(id).get();
    expect(snapshot.exists, isTrue, reason: '$collection/$id is written');
    return snapshot.data()!;
  }

  Future<bool> exists(String collection, String id) async {
    await pumpEventQueue();
    return (await household.collection(collection).doc(id).get()).exists;
  }

  group('saveStockChange', () {
    test('writes items, meals and events together, sealed', () async {
      final rice = _grams('rice', 'Reis', 800);
      final meal = _meal('meal-1');
      final event = _event('event-1', rice);

      await repository().saveStockChange(
        items: [rice],
        deletedItemIds: const [],
        meals: [meal],
        deletedMealIds: const [],
        events: [event],
      );

      final stockCollections = stockCollectionsOf(scope());
      final item = await raw('inventory_items', 'rice');
      final stored = await raw('prepared_meals', 'meal-1');
      final history = await raw('inventory_activity_events', 'event-1');

      // The content is sealed; only the fields that queries need stay open.
      expect(item.containsKey('name'), isFalse);
      expect(
        item['entry_date'],
        normalizedInventoryItem(rice).toJson()['entry_date'],
      );
      expect(item.containsKey(encryptedPayloadField), isTrue);
      expect(stored.keys.toSet(), {encryptedPayloadField});
      expect(history.containsKey('item_name'), isFalse);
      expect(history['happened_at'], event.toJson()['happened_at']);
      expect(history.containsKey(encryptedPayloadField), isTrue);

      // And it opens to what was handed in.
      final openedItem = await stockCollections.items.open(
        await household.collection('inventory_items').doc('rice').get(),
      );
      expect(InventoryItem.fromJson(openedItem!).currentAmount, 800);
      final openedMeal = await stockCollections.meals.open(
        await household.collection('prepared_meals').doc('meal-1').get(),
      );
      expect(PreparedMeal.fromJson(openedMeal!).name, 'Eintopf');
      final openedEvent = await stockCollections.events.open(
        await household
            .collection('inventory_activity_events')
            .doc('event-1')
            .get(),
      );
      expect(
        InventoryActivityEvent.fromJson(openedEvent!).afterCurrentAmount,
        700,
      );
    });

    test('is one batch: one commit for everything', () async {
      final rice = _grams('rice', 'Reis', 800);

      await repository().saveStockChange(
        items: [rice, _grams('oats', 'Hafer', 300)],
        deletedItemIds: const [],
        meals: [_meal('meal-1'), _meal('meal-2')],
        deletedMealIds: const [],
        events: [_event('event-1', rice), _event('event-2', rice)],
      );
      await pumpEventQueue();

      expect(firestore.writeOps, 1, reason: 'one commit, not one per list');
      for (final (collection, id) in [
        ('inventory_items', 'rice'),
        ('inventory_items', 'oats'),
        ('prepared_meals', 'meal-1'),
        ('prepared_meals', 'meal-2'),
        ('inventory_activity_events', 'event-1'),
        ('inventory_activity_events', 'event-2'),
      ]) {
        expect(await exists(collection, id), isTrue, reason: '$collection/$id');
      }
    });

    test('deletes items and meals in the same batch', () async {
      final rice = _grams('rice', 'Reis', 800);
      await household.collection('inventory_items').doc('gone').set({'a': 1});
      await household.collection('prepared_meals').doc('gone-meal').set({
        'a': 1,
      });
      firestore.resetCounts();

      await repository().saveStockChange(
        items: [rice],
        deletedItemIds: const ['gone'],
        meals: const [],
        deletedMealIds: const ['gone-meal'],
        events: const [],
      );
      await pumpEventQueue();

      expect(firestore.writeOps, 1);
      expect(await exists('inventory_items', 'rice'), isTrue);
      expect(await exists('inventory_items', 'gone'), isFalse);
      expect(await exists('prepared_meals', 'gone-meal'), isFalse);
    });

    test('commits nothing without a change', () async {
      await repository().saveStockChange(
        items: const [],
        deletedItemIds: const [],
        meals: const [],
        deletedMealIds: const [],
        events: const [],
      );
      await pumpEventQueue();

      expect(firestore.writeOps, 0);
    });

    test('throws a StateError while signed out and writes nothing', () async {
      await expectLater(
        const MealStockRepository(scope: null).saveStockChange(
          items: [_grams('rice', 'Reis', 800)],
          deletedItemIds: const [],
          meals: [_meal('meal-1')],
          deletedMealIds: const [],
          events: const [],
        ),
        throwsStateError,
      );

      expect(firestore.writeOps, 0);
      expect(await exists('prepared_meals', 'meal-1'), isFalse);
      expect(await exists('inventory_items', 'rice'), isFalse);
    });

    test('throws a StateError above 500 writes and writes nothing', () async {
      final tooMany = [
        for (var i = 0; i < 501; i++) _grams('item-$i', 'Food $i', 100),
      ];

      await expectLater(
        repository().saveStockChange(
          items: tooMany,
          deletedItemIds: const [],
          meals: [_meal('meal-1')],
          deletedMealIds: const [],
          events: const [],
        ),
        throwsStateError,
      );

      expect(firestore.writeOps, 0);
      expect(await exists('prepared_meals', 'meal-1'), isFalse);
      expect(await exists('inventory_items', 'item-0'), isFalse);
    });

    test('takes exactly 500 writes in one batch', () async {
      await repository().saveStockChange(
        items: [
          for (var i = 0; i < 500; i++) _grams('item-$i', 'Food $i', 100),
        ],
        deletedItemIds: const [],
        meals: const [],
        deletedMealIds: const [],
        events: const [],
      );
      await pumpEventQueue();

      expect(firestore.writeOps, 1);
      expect(await exists('inventory_items', 'item-499'), isTrue);
    });
  });

  group('through the meal services', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer(
        overrides: [
          householdDataScopeProvider.overrideWithValue(scope()),
          inventoryActivityActorProvider.overrideWithValue(_actor),
          clockProvider.overrideWithValue(() => _now),
        ],
      );
      addTearDown(container.dispose);
    });

    InventoryItemRepository items() =>
        container.read(inventoryItemRepositoryProvider);
    PreparedMealRepository meals() =>
        container.read(preparedMealRepositoryProvider);

    Future<void> seed(List<InventoryItem> stock) async {
      for (final item in stock) {
        await items().save(item);
      }
      await pumpEventQueue();
      firestore.resetCounts();
    }

    Future<List<InventoryActivityEvent>> history() async {
      await pumpEventQueue();
      final opened = await stockCollectionsOf(scope()).events.openAll(
        await household.collection('inventory_activity_events').get(),
      );
      return [
        for (final doc in opened) InventoryActivityEvent.fromJson(doc.data),
      ];
    }

    Future<InventoryItem?> item(String id) async {
      await pumpEventQueue();
      for (final item in await items().readAll()) {
        if (item.id == id) return item;
      }
      return null;
    }

    Future<List<PreparedMeal>> storedMeals() async {
      await pumpEventQueue();
      return await meals().readAll();
    }

    test('a meal, its stock and its history go out in one commit', () async {
      await seed([_grams('rice', 'Reis', 500)]);

      final result = await container
          .read(preparedMealMutationServiceProvider)
          .createPreparedMeal(
            name: 'Reispfanne',
            totalPortions: 2,
            items: const [
              PreparedMealItemInput(itemId: 'rice', usedAmount: 200),
            ],
          );
      await pumpEventQueue();

      expect(result.isSuccess, isTrue);
      expect(firestore.writeOps, 1, reason: 'meal, stock and history: one');
      expect((await item('rice'))!.currentAmount, 300);
      expect(await storedMeals(), hasLength(1));
      expect(await history(), hasLength(1));
    });

    test('the history names the type, the amount and the values before and '
        'after', () async {
      await seed([_grams('rice', 'Reis', 500)]);
      final mutations = container.read(preparedMealMutationServiceProvider);

      final created = await mutations.createPreparedMeal(
        name: 'Reispfanne',
        totalPortions: 2,
        items: const [PreparedMealItemInput(itemId: 'rice', usedAmount: 200)],
      );
      final used = (await history()).single;
      expect(used.type, InventoryActivityEventType.itemUsedInPreparedMeal);
      expect(used.itemId, 'rice');
      expect(used.itemName, 'Reis');
      expect(used.amount, 200);
      expect(used.beforeCurrentAmount, 500);
      expect(used.afterCurrentAmount, 300);
      expect(used.happenedAt, _now, reason: 'the clock of the writer');
      expect(used.actorUserId, 'user-1');
      expect(used.actorDisplayName, 'Ada');

      expect(
        await mutations.unbundlePreparedMeal(created.preparedMealId!),
        isTrue,
      );
      final events = await history();
      final returned = events.singleWhere(
        (event) =>
            event.type ==
            InventoryActivityEventType.itemReturnedFromPreparedMeal,
      );
      expect(events, hasLength(2));
      expect(returned.happenedAt, _now, reason: 'the clock of the writer');
      expect(returned.amount, 200);
      expect(returned.beforeCurrentAmount, 300);
      expect(returned.afterCurrentAmount, 500);
      expect((await item('rice'))!.currentAmount, 500);
      expect(await storedMeals(), isEmpty);
    });

    test(
      'without an actor the stock changes and no history is written',
      () async {
        final bare = ProviderContainer(
          overrides: [
            householdDataScopeProvider.overrideWithValue(scope()),
            inventoryActivityActorProvider.overrideWithValue(null),
            clockProvider.overrideWithValue(() => _now),
          ],
        );
        addTearDown(bare.dispose);
        await bare
            .read(inventoryItemRepositoryProvider)
            .save(_grams('rice', 'Reis', 500));
        await pumpEventQueue();

        await bare
            .read(preparedMealMutationServiceProvider)
            .createPreparedMeal(
              name: 'Reispfanne',
              totalPortions: 2,
              items: const [
                PreparedMealItemInput(itemId: 'rice', usedAmount: 200),
              ],
            );

        expect(await history(), isEmpty);
        expect((await item('rice'))!.currentAmount, 300);
      },
    );

    test('a meal that only changes its name writes the meal alone, not the '
        'Vorrat', () async {
      await seed([_grams('rice', 'Reis', 500)]);
      final mutations = container.read(preparedMealMutationServiceProvider);
      final created = await mutations.createPreparedMeal(
        name: 'Reispfanne',
        totalPortions: 2,
        items: const [PreparedMealItemInput(itemId: 'rice', usedAmount: 200)],
      );
      await pumpEventQueue();
      // A marker that a rewrite of the item would drop.
      await household.collection('inventory_items').doc('rice').update({
        'marker': 1,
      });
      final eventsBefore = (await history()).length;

      await mutations.updatePreparedMealDetails(
        mealId: created.preparedMealId!,
        name: 'Reisauflauf',
        totalPortions: 2,
        items: const [PreparedMealItemInput(itemId: 'rice', usedAmount: 200)],
      );

      expect((await raw('inventory_items', 'rice'))['marker'], 1);
      expect((await storedMeals()).single.name, 'Reisauflauf');
      expect(await history(), hasLength(eventsBefore));
    });

    test('only the items a change moves are written', () async {
      await seed([_grams('rice', 'Reis', 500), _grams('oats', 'Hafer', 400)]);
      for (final id in ['rice', 'oats']) {
        await household.collection('inventory_items').doc(id).update({
          'marker': 1,
        });
      }

      await container
          .read(preparedMealMutationServiceProvider)
          .createPreparedMeal(
            name: 'Reispfanne',
            totalPortions: 2,
            items: const [
              PreparedMealItemInput(itemId: 'rice', usedAmount: 200),
            ],
          );
      await pumpEventQueue();

      expect(
        (await raw('inventory_items', 'rice')).containsKey('marker'),
        isFalse,
      );
      expect((await raw('inventory_items', 'oats'))['marker'], 1);
    });

    test('a meal that the pot writer adds is in the pot, one that the other '
        'writer adds is not', () async {
      await seed([_grams('rice', 'Reis', 500)]);
      final mutations = container.read(preparedMealMutationServiceProvider);

      await mutations.createPreparedMeal(
        name: 'Im Topf',
        totalPortions: 2,
        startInPot: true,
        items: const [PreparedMealItemInput(itemId: 'rice', usedAmount: 100)],
      );
      await mutations.createPreparedMeal(
        name: 'Fertig',
        totalPortions: 2,
        items: const [PreparedMealItemInput(itemId: 'rice', usedAmount: 100)],
      );

      final stored = await storedMeals();
      expect(
        stored.singleWhere((meal) => meal.name == 'Im Topf').isInPot,
        isTrue,
      );
      expect(
        stored.singleWhere((meal) => meal.name == 'Fertig').isInPot,
        isFalse,
      );
    });

    test('cooking a Vorlage puts the meal in the pot in one commit, with its '
        'history', () async {
      await seed([_grams('rice', 'Reis', 1000)]);

      final result = await container
          .read(preparedMealCookingServiceProvider)
          .cookVorlage(
            vorlage: _meal('vorlage', name: 'Reispfanne'),
            portions: 1,
            foods: const [
              (
                name: 'Reis',
                unit: InventoryAmountUnit.gram,
                amount: 200,
                itemIds: ['rice'],
              ),
            ],
          );
      await pumpEventQueue();

      expect(result.isSuccess, isTrue);
      expect(firestore.writeOps, 1);
      expect((await storedMeals()).single.isInPot, isTrue);
      expect((await item('rice'))!.currentAmount, 800);
      final event = (await history()).single;
      expect(event.type, InventoryActivityEventType.itemUsedInPreparedMeal);
      expect(event.amount, 200);
      expect(event.beforeCurrentAmount, 1000);
      expect(event.afterCurrentAmount, 800);
    });

    test('discarding a meal in the pot returns the stock and deletes the '
        'meal in one commit', () async {
      await seed([_grams('rice', 'Reis', 1000)]);
      final cooking = container.read(preparedMealCookingServiceProvider);
      await cooking.cookVorlage(
        vorlage: _meal('vorlage', name: 'Reispfanne'),
        portions: 1,
        foods: const [
          (
            name: 'Reis',
            unit: InventoryAmountUnit.gram,
            amount: 200,
            itemIds: ['rice'],
          ),
        ],
      );
      final mealId = (await storedMeals()).single.id;
      firestore.resetCounts();

      await cooking.discard(mealId);
      await pumpEventQueue();

      expect(firestore.writeOps, 1);
      expect(await storedMeals(), isEmpty);
      expect((await item('rice'))!.currentAmount, 1000);
    });
  });
}
