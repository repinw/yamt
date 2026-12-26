import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_eat_request.dart';
import 'package:yamt/features/inventory/presentation/controllers/inventory_item_combine_controller.dart';

final DateTime _now = DateTime.parse('2026-09-26T12:00:00Z');

InventoryItem _item(String id, {bool nutrition = true, int amount = 500}) {
  return InventoryItem.create(
    id: id,
    name: id,
    entryDate: _now,
    storeName: 'Store',
    quantity: 1,
    initialAmount: 500,
    currentAmount: amount,
    amountUnit: InventoryAmountUnit.gram,
    nutrition: nutrition
        ? const GlobalFoodNutrition(
            qualityStatus: GlobalFoodNutritionQualityStatus.verified,
            per100Kcal: 200,
            per100Protein: 10,
            per100Carbs: 20,
            per100Fat: 5,
          )
        : null,
  );
}

InventoryItemEatRequest _request(int amount) {
  return InventoryItemEatRequest(
    inventoryAmount: amount,
    loggedAt: _now,
    mealType: MealType.lunch,
  );
}

InventoryItemCombineControllerProvider get _provider =>
    inventoryItemCombineControllerProvider('hub');

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer();
    addTearDown(container.dispose);
    final subscription = container.listen(_provider, (_, _) {});
    addTearDown(subscription.close);
  });

  test('adds a food with its calories', () {
    container.read(_provider.notifier).add(_item('rice'), _request(150));

    final pick = container.read(_provider).single;
    expect(pick.component.totalKcal, 300);
    expect(pick.component.amountLabel, '150 g');
  });

  test('sets a typed amount and keeps one the food cannot take', () {
    final notifier = container.read(_provider.notifier)
      ..add(_item('rice', amount: 250), _request(100));

    expect(notifier.setAmountText('rice', '137'), isTrue);
    expect(container.read(_provider).single.request.inventoryAmount, 137);
    expect(container.read(_provider).single.component.totalKcal, 274);

    expect(notifier.setAmountText('rice', '300'), isFalse);
    expect(notifier.setAmountText('rice', 'abc'), isFalse);
    expect(notifier.setAmountText('apple', '50'), isFalse);
    expect(container.read(_provider).single.request.inventoryAmount, 137);
  });

  test('puts a pick back as it was, in place of the food of its item', () {
    final notifier = container.read(_provider.notifier)
      ..add(_item('rice'), _request(150))
      ..add(_item('apple'), _request(100));
    final before = container.read(_provider).first;

    expect(notifier.setAmountText('rice', '40'), isTrue);
    expect(container.read(_provider).first.request.inventoryAmount, 40);
    notifier.putBack(before);

    final picks = container.read(_provider);
    expect(picks.map((pick) => pick.item.id), ['rice', 'apple']);
    expect(picks.first.request.inventoryAmount, 150);
    expect(picks.first.component.totalKcal, 300);
    expect(picks.last.request.inventoryAmount, 100);
  });

  test('putBack of a food that is no longer on the list adds nothing', () {
    final notifier = container.read(_provider.notifier)
      ..add(_item('rice'), _request(150));
    final before = container.read(_provider).single;
    notifier
      ..remove('rice')
      ..putBack(before);

    expect(container.read(_provider), isEmpty);
  });

  test('removes a food', () {
    container.read(_provider.notifier)
      ..add(_item('rice'), _request(150))
      ..add(_item('apple'), _request(100))
      ..remove('rice');

    expect(container.read(_provider).map((pick) => pick.item.id), ['apple']);
  });
}
