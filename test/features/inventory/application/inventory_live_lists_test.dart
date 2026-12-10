import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/application/'
    'inventory_quick_eat_data_providers.dart';
import 'package:yamt/features/inventory/application/'
    'inventory_shopping_suggestions.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import '../../../support/prepared_meal_test_data.dart';
import '../support/live_list_fakes.dart';

/// Pins what the live Vorrat lists show, driven only through the
/// repositories, so the readers can move to one owner without a change here.
InventoryItem _item(String id, {int quantity = 1}) => InventoryItem.create(
  id: id,
  name: id,
  entryDate: DateTime.now(),
  storeName: 'Shop',
  quantity: quantity,
);

Future<void> _settle() async {
  for (var i = 0; i < 5; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  late FlakyInventoryItemRepository items;
  late LivePreparedMealRepository meals;
  late ProviderContainer container;

  setUp(() {
    items = FlakyInventoryItemRepository([_item('rice')]);
    meals = LivePreparedMealRepository(
      meals: [preparedMealTestData(id: 'm1', name: 'Soup')],
    );
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        inventoryItemRepositoryProvider.overrideWithValue(items),
        preparedMealRepositoryProvider.overrideWithValue(meals),
      ],
    );
    addTearDown(container.dispose);
  });

  test(
    'a new item and a new meal reach the quick-eat inventory data',
    () async {
      addTearDown(
        container.listen(inventoryQuickEatInventoryProvider, (_, _) {}).close,
      );
      var data = await container.read(
        inventoryQuickEatInventoryProvider.future,
      );
      expect(data.items.map((item) => item.id), ['rice']);
      expect(data.meals.map((meal) => meal.id), ['m1']);

      await items.appendAll([_item('beans')]);
      await meals.put(preparedMealTestData(id: 'm2', name: 'Stew'));
      await _settle();

      data = await container.read(inventoryQuickEatInventoryProvider.future);
      expect(data.items.map((item) => item.id), ['rice', 'beans']);
      expect(data.meals.map((meal) => meal.id), ['m1', 'm2']);
    },
  );

  test('a changed item shows its new state in the quick-eat data', () async {
    addTearDown(
      container.listen(inventoryQuickEatInventoryProvider, (_, _) {}).close,
    );
    await container.read(inventoryQuickEatInventoryProvider.future);

    await items.replaceItems([_item('rice', quantity: 7)]);
    await _settle();

    final data = await container.read(
      inventoryQuickEatInventoryProvider.future,
    );
    expect(data.items.single.quantity, 7);
  });

  test('a new empty item becomes a shopping suggestion', () async {
    addTearDown(
      container.listen(inventoryShoppingSuggestionsProvider, (_, _) {}).close,
    );
    await _settle();
    expect(container.read(inventoryShoppingSuggestionsProvider).value, isEmpty);

    await items.appendAll([_item('milk', quantity: 0)]);
    await _settle();

    final suggestions = container
        .read(inventoryShoppingSuggestionsProvider)
        .requireValue;
    expect(suggestions.map((s) => s.name), ['milk']);
    expect(suggestions.single.isOutOfStock, isTrue);
  });

  test('livePreparedMeal follows the meal in the repository', () async {
    final provider = livePreparedMealProvider('m1');
    addTearDown(container.listen(provider, (_, _) {}).close);
    await _settle();
    expect(container.read(provider).requireValue?.name, 'Soup');

    await meals.put(preparedMealTestData(id: 'm1', name: 'Better soup'));
    await _settle();
    expect(container.read(provider).requireValue?.name, 'Better soup');

    await meals.remove('m1');
    await _settle();
    expect(container.read(provider).requireValue, isNull);
  });

  test(
    'livePreparedMeal is null for a meal that is not in the Vorrat',
    () async {
      final provider = livePreparedMealProvider('nope');
      addTearDown(container.listen(provider, (_, _) {}).close);
      await _settle();

      expect(container.read(provider).hasValue, isTrue);
      expect(container.read(provider).value, isNull);
    },
  );
}
