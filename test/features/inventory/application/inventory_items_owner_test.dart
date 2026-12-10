import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/household/application/household_scope_provider.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/application/inventory_pending_consumption_store.dart';
import 'package:yamt/features/inventory/application/inventory_quick_eat_data_providers.dart';
import 'package:yamt/features/inventory/application/inventory_shopping_suggestions.dart';
import 'package:yamt/features/inventory/application/prepared_meals.dart';
import 'package:yamt/features/inventory/data/'
    'inventory_activity_event_repository.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_activity_event.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/presentation/controllers/inventory_items_controller.dart';

import '../support/live_list_fakes.dart';

final _now = DateTime.now();

InventoryItem _item(String id, String name, {int quantity = 1}) {
  return InventoryItem.create(
    id: id,
    name: name,
    entryDate: _now.subtract(const Duration(days: 2)),
    storeName: 'Store',
    quantity: quantity,
    initialQuantity: quantity,
  );
}

/// A pack that is nearly used up: the Vorrat suggests buying it again.
InventoryItem _almostEmpty(String id, String name) {
  return InventoryItem.create(
    id: id,
    name: name,
    entryDate: _now.subtract(const Duration(days: 2)),
    storeName: 'Store',
    quantity: 1,
    initialAmount: 1000,
    currentAmount: 100,
    amountUnit: InventoryAmountUnit.gram,
  );
}

PreparedMeal _meal(String id, String name) => PreparedMeal(
  id: id,
  name: name,
  totalPortions: 2,
  remainingPortions: 2,
  totalKcal: 600,
  totalProtein: 30,
  totalCarbs: 60,
  totalFat: 15,
  createdAt: DateTime(2026, 12, 10),
  updatedAt: DateTime(2026, 12, 10),
  components: const [],
);

class _Activity implements InventoryActivityEventRepository {
  final events = <InventoryActivityEvent>[];

  @override
  Future<bool> appendAll(List<InventoryActivityEvent> events) async {
    this.events.addAll(events);
    return true;
  }

  @override
  Stream<List<InventoryActivityEvent>> watchRecent({int limit = 100}) =>
      Stream.value(events);
}

final _denied = FirebaseException(
  plugin: 'cloud_firestore',
  code: 'permission-denied',
);

ProviderContainer _container({
  required InventoryItemRepository items,
  PreparedMealRepository? meals,
}) {
  final container = ProviderContainer(
    retry: (_, _) => null,
    overrides: [
      inventoryItemRepositoryProvider.overrideWithValue(items),
      if (meals != null)
        preparedMealRepositoryProvider.overrideWithValue(meals),
      inventoryActivityActorProvider.overrideWithValue(
        const InventoryActivityActor(userId: 'user-1', displayName: 'Alex'),
      ),
      inventoryActivityEventRepositoryProvider.overrideWithValue(_Activity()),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

/// A user who sees the household "shared"; the own household is "own".
ProviderContainer _leftHousehold({
  required FlakyInventoryItemRepository sharedItems,
  required FlakyInventoryItemRepository ownItems,
  required LivePreparedMealRepository sharedMeals,
  required LivePreparedMealRepository ownMeals,
  String shown = 'shared',
}) {
  final container = ProviderContainer(
    retry: (_, _) => null,
    overrides: [
      householdDataOwnerUserIdProvider.overrideWithValue(shown),
      ownHouseholdIdProvider.overrideWithValue('own'),
      inventoryItemRepositoryProvider.overrideWith(
        (ref) => ref.watch(activeHouseholdIdProvider) == 'own'
            ? ownItems
            : sharedItems,
      ),
      preparedMealRepositoryProvider.overrideWith(
        (ref) => ref.watch(activeHouseholdIdProvider) == 'own'
            ? ownMeals
            : sharedMeals,
      ),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  group('household access recovery', () {
    late FlakyInventoryItemRepository sharedItems;
    late FlakyInventoryItemRepository ownItems;
    late LivePreparedMealRepository sharedMeals;
    late LivePreparedMealRepository ownMeals;

    setUp(() {
      sharedItems = FlakyInventoryItemRepository([_item('s', 'Hafermilch')]);
      ownItems = FlakyInventoryItemRepository([_item('o', 'Skyr')]);
      sharedMeals = LivePreparedMealRepository(meals: [_meal('s', 'Eintopf')]);
      ownMeals = LivePreparedMealRepository(meals: [_meal('o', 'Linsensuppe')]);
    });

    ProviderContainer container({String shown = 'shared'}) => _leftHousehold(
      sharedItems: sharedItems,
      ownItems: ownItems,
      sharedMeals: sharedMeals,
      ownMeals: ownMeals,
      shown: shown,
    );

    test('a denied read of the items in a left household shows the own '
        'Vorrat, without an error', () async {
      sharedItems
        ..failing = true
        ..failure = _denied;
      final states = <AsyncValue<List<InventoryItem>>>[];
      final owned = container()
        ..listen(inventoryItemsProvider, (_, next) {
          states.add(next);
        }, fireImmediately: true);

      await owned.read(inventoryItemsProvider.future);
      await pumpEventQueue();

      expect(owned.read(activeHouseholdIdProvider), 'own');
      expect(owned.read(inventoryItemsProvider).value?.map((i) => i.name), [
        'Skyr',
      ]);
      expect(states.where((state) => state.hasError), isEmpty);
    });

    test('a denied read of the meals in a left household shows the own '
        'meals, without an error', () async {
      sharedMeals
        ..failing = true
        ..failure = _denied;
      final states = <AsyncValue<List<PreparedMeal>>>[];
      final owned = container()
        ..listen(preparedMealsProvider, (_, next) {
          states.add(next);
        }, fireImmediately: true);

      await owned.read(preparedMealsProvider.future);
      await pumpEventQueue();

      expect(owned.read(activeHouseholdIdProvider), 'own');
      expect(owned.read(preparedMealsProvider).value?.map((m) => m.name), [
        'Linsensuppe',
      ]);
      expect(states.where((state) => state.hasError), isEmpty);
    });

    test('a denied read in the own household stays an error', () async {
      ownItems
        ..failing = true
        ..failure = _denied;
      ownMeals
        ..failing = true
        ..failure = _denied;
      final owned = container(shown: 'own')
        ..listen(inventoryItemsProvider, (_, _) {})
        ..listen(preparedMealsProvider, (_, _) {});

      await expectLater(
        owned.read(inventoryItemsProvider.future),
        throwsA(isA<FirebaseException>()),
      );
      await expectLater(
        owned.read(preparedMealsProvider.future),
        throwsA(isA<FirebaseException>()),
      );
    });

    test('another load error stays an error until one invalidate retries '
        'it', () async {
      sharedItems.failing = true;
      sharedMeals.failing = true;
      final owned = container()
        ..listen(inventoryItemsProvider, (_, _) {})
        ..listen(preparedMealsProvider, (_, _) {});

      await expectLater(
        owned.read(inventoryItemsProvider.future),
        throwsStateError,
      );
      await expectLater(
        owned.read(preparedMealsProvider.future),
        throwsStateError,
      );
      expect(owned.read(activeHouseholdIdProvider), 'shared');

      sharedItems.failing = false;
      sharedMeals.failing = false;
      owned
        ..invalidate(inventoryItemsProvider)
        ..invalidate(preparedMealsProvider);

      expect(
        (await owned.read(inventoryItemsProvider.future)).map((i) => i.name),
        ['Hafermilch'],
      );
      expect(
        (await owned.read(preparedMealsProvider.future)).map((m) => m.name),
        ['Eintopf'],
      );
    });
  });

  group('finalization overlay', () {
    test('shows the stock a finalized eat left before the stream '
        'catches up', () async {
      final container = _container(
        items: FlakyInventoryItemRepository([_item('a', 'Skyr', quantity: 2)]),
      )..listen(inventoryItemsProvider, (_, _) {});
      await container.read(inventoryItemsProvider.future);

      container
          .read(inventoryPendingConsumptionStoreProvider)
          .finalize(id: 'p1', itemId: 'a', quantity: 1, currentAmount: 1);

      expect(container.read(inventoryItemsProvider).value!.single.quantity, 1);
    });

    test('is subscribed again after an invalidate', () async {
      final container = _container(
        items: FlakyInventoryItemRepository([_item('a', 'Skyr', quantity: 2)]),
      )..listen(inventoryItemsProvider, (_, _) {});
      await container.read(inventoryItemsProvider.future);
      final store = container.read(inventoryPendingConsumptionStoreProvider);

      container.invalidate(inventoryItemsProvider);
      final reloaded = await container.read(inventoryItemsProvider.future);
      expect(reloaded.single.quantity, 2);

      store.finalize(id: 'p2', itemId: 'a', quantity: 0, currentAmount: 0);

      expect(container.read(inventoryItemsProvider).value!.single.quantity, 0);
    });
  });

  group('refresh, generation and publish', () {
    test('refresh shows loading, then the list read again', () async {
      final vorrat = FlakyInventoryItemRepository([_item('a', 'Skyr')]);
      final container = _container(items: vorrat);
      final states = <AsyncValue<List<InventoryItem>>>[];
      container.listen(inventoryItemsProvider, (_, next) {
        states.add(next);
      });
      await container.read(inventoryItemsProvider.future);
      states.clear();

      vorrat.items = [_item('a', 'Skyr'), _item('b', 'Quark')];
      await container.read(inventoryItemsProvider.notifier).refresh();

      expect(states.first, isA<AsyncLoading<List<InventoryItem>>>());
      expect(states.last.value?.map((item) => item.name), ['Skyr', 'Quark']);
    });

    test(
      'refresh of the meals shows loading, then the meals read again',
      () async {
        final repository = LivePreparedMealRepository(
          meals: [_meal('m1', 'Linsensuppe')],
        );
        final container = _container(
          items: FlakyInventoryItemRepository(),
          meals: repository,
        );
        final states = <AsyncValue<List<PreparedMeal>>>[];
        container.listen(preparedMealsProvider, (_, next) {
          states.add(next);
        });
        await container.read(preparedMealsProvider.future);
        states.clear();

        repository.meals = [_meal('m1', 'Linsensuppe'), _meal('m2', 'Eintopf')];
        await container.read(preparedMealsProvider.notifier).refresh();

        expect(states.first, isA<AsyncLoading<List<PreparedMeal>>>());
        expect(states.last.value?.map((meal) => meal.name), [
          'Linsensuppe',
          'Eintopf',
        ]);
      },
    );

    test('publish shows the list as newest; refresh starts a new '
        'generation', () async {
      final container = _container(
        items: FlakyInventoryItemRepository([_item('a', 'Skyr')]),
      )..listen(inventoryItemsProvider, (_, _) {});
      await container.read(inventoryItemsProvider.future);
      final owner = container.read(inventoryItemsProvider.notifier);
      final firstGeneration = owner.generation();
      expect(owner.latest()?.map((item) => item.name), ['Skyr']);

      owner.publish([_item('b', 'Quark')]);

      expect(owner.generation(), firstGeneration);
      expect(owner.latest()?.map((item) => item.name), ['Quark']);
      expect(container.read(inventoryItemsProvider).value?.map((i) => i.name), [
        'Quark',
      ]);

      await owner.refresh();

      expect(owner.generation(), greaterThan(firstGeneration));
      expect(owner.latest()?.map((item) => item.name), ['Skyr']);
    });
  });

  group('writer', () {
    test(
      'a pending delete-undo is dropped when the list is refreshed',
      () async {
        final empty = _item(
          'empty',
          'Skyr',
        ).copyWith(quantity: 0, currentAmount: 0);
        final container =
            _container(items: FlakyInventoryItemRepository([empty]))
              ..listen(inventoryItemsControllerProvider, (_, _) {})
              ..listen(inventoryItemsProvider, (_, _) {});
        await container.read(inventoryItemsProvider.future);
        final writer = container.read(
          inventoryItemsControllerProvider.notifier,
        );

        expect(await writer.deleteItem('empty'), isTrue);
        await container.read(inventoryItemsProvider.notifier).refresh();

        expect(await writer.undoLastDeletedItem(), isFalse);
        expect(container.read(inventoryItemsProvider).value, isEmpty);
      },
    );

    test('the undo works while the list was not refreshed', () async {
      final empty = _item(
        'empty',
        'Skyr',
      ).copyWith(quantity: 0, currentAmount: 0);
      final container = _container(items: FlakyInventoryItemRepository([empty]))
        ..listen(inventoryItemsControllerProvider, (_, _) {})
        ..listen(inventoryItemsProvider, (_, _) {});
      await container.read(inventoryItemsProvider.future);
      final writer = container.read(inventoryItemsControllerProvider.notifier);

      expect(await writer.deleteItem('empty'), isTrue);

      expect(await writer.undoLastDeletedItem(), isTrue);
    });
  });

  group('one invalidate of the owner', () {
    test('reloads the quick-eat inventory, the shopping suggestions and '
        'the live meal', () async {
      final vorrat = FlakyInventoryItemRepository();
      final meals = LivePreparedMealRepository();
      final container = _container(items: vorrat, meals: meals)
        ..listen(inventoryQuickEatInventoryProvider, (_, _) {})
        ..listen(inventoryShoppingSuggestionsProvider, (_, _) {})
        ..listen(livePreparedMealProvider('m1'), (_, _) {});
      final quickEat = await container.read(
        inventoryQuickEatInventoryProvider.future,
      );
      expect(quickEat.items, isEmpty);
      expect(container.read(livePreparedMealProvider('m1')).value, isNull);

      vorrat.items = [_almostEmpty('a', 'Skyr')];
      meals.meals = [_meal('m1', 'Linsensuppe')];
      container
        ..invalidate(inventoryItemsProvider)
        ..invalidate(preparedMealsProvider);
      await container.read(inventoryQuickEatInventoryProvider.future);
      await pumpEventQueue();

      expect(
        container
            .read(inventoryQuickEatInventoryProvider)
            .value!
            .items
            .map((item) => item.name),
        ['Skyr'],
      );
      expect(
        container
            .read(inventoryShoppingSuggestionsProvider)
            .value
            ?.map((suggestion) => suggestion.name),
        ['Skyr'],
      );
      expect(
        container.read(livePreparedMealProvider('m1')).value?.name,
        'Linsensuppe',
      );
    });
  });
}
