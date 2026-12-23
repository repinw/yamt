import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/inventory/application/inventory_shopping_suggestions.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_plan_need.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_suggestion.dart';

const _milk = ShoppingSuggestion(name: 'Milch');

final ShoppingPlanNeedGroup _eggs = (
  day: DateTime(2026, 11, 16),
  mealType: MealType.breakfast,
  needs: [
    ShoppingPlanNeed(
      name: 'Eier',
      day: DateTime(2026, 11, 16),
      mealType: MealType.breakfast,
      amount: null,
      inMilliliters: false,
      isPartial: false,
    ),
  ],
);

ProviderContainer _container(
  Future<List<ShoppingPlanNeedGroup>> Function() plans,
) {
  final container = ProviderContainer(
    overrides: [
      inventoryShoppingSuggestionsProvider.overrideWithValue(
        const AsyncData([_milk]),
      ),
      inventoryShoppingPlanNeedGroupsProvider.overrideWith((_) => plans()),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('what the plans need comes before the stock suggestions', () async {
    final container = _container(() async => [_eggs])
      ..listen(inventoryShoppingSuggestionsWithPlanProvider, (_, _) {});
    await container.read(inventoryShoppingPlanNeedGroupsProvider.future);

    final names = container
        .read(inventoryShoppingSuggestionsWithPlanProvider)
        .requireValue
        .map((suggestion) => suggestion.name);
    expect(names, ['Eier', 'Milch']);
  });

  test('until the plans have loaded once, nothing shows', () {
    final plans = Completer<List<ShoppingPlanNeedGroup>>();
    final container = _container(() => plans.future)
      ..listen(inventoryShoppingSuggestionsWithPlanProvider, (_, _) {});

    final state = container.read(inventoryShoppingSuggestionsWithPlanProvider);

    expect(state.isLoading, isTrue);
    expect(state.hasValue, isFalse);
  });

  test('once the plans have loaded, both show', () async {
    final container = _container(() async => [_eggs])
      ..listen(inventoryShoppingSuggestionsWithPlanProvider, (_, _) {});
    await container.read(inventoryShoppingPlanNeedGroupsProvider.future);

    final state = container.read(inventoryShoppingSuggestionsWithPlanProvider);

    expect(state.isLoading, isFalse);
    expect(state.requireValue.map((s) => s.name), ['Eier', 'Milch']);
  });

  test('while the plans reload later, the known ones stay', () async {
    var round = 0;
    final second = Completer<List<ShoppingPlanNeedGroup>>();
    final container = _container(() {
      round++;
      return round == 1 ? Future.value([_eggs]) : second.future;
    })..listen(inventoryShoppingSuggestionsWithPlanProvider, (_, _) {});
    await container.read(inventoryShoppingPlanNeedGroupsProvider.future);

    container.invalidate(inventoryShoppingPlanNeedGroupsProvider);
    await Future<void>.delayed(Duration.zero);

    final state = container.read(inventoryShoppingSuggestionsWithPlanProvider);
    expect(state.hasValue, isTrue, reason: 'the known plans stay');
    expect(state.requireValue.map((s) => s.name), ['Eier', 'Milch']);
  });

  test('a failure of the plans fails the whole list', () async {
    final container = _container(() async => throw StateError('offline'))
      ..listen(inventoryShoppingSuggestionsWithPlanProvider, (_, _) {});
    await expectLater(
      container.read(inventoryShoppingPlanNeedGroupsProvider.future),
      throwsStateError,
    );

    expect(
      container.read(inventoryShoppingSuggestionsWithPlanProvider),
      isA<AsyncError<List<ShoppingSuggestion>>>(),
    );
  });
}
