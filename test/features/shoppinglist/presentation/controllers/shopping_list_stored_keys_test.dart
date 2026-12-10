import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_scope.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/'
    'shopping_list_order_controller.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/'
    'shopping_list_scope_controller.dart';

import '../../../../helpers/memory_app_preferences.dart';

// Order and scope are enum names under `shopping_list_order_v1` and
// `shopping_list_scope_v1`.
void main() {
  ProviderContainer containerWith(MemoryAppPreferences preferences) {
    final container = ProviderContainer(
      overrides: [
        appPreferencesProvider.overrideWithValue(preferences),
        shoppingListIsSharedProvider.overrideWithValue(true),
      ],
    );
    addTearDown(container.dispose);
    container
      ..listen(shoppingListOrderControllerProvider, (_, _) {})
      ..listen(shoppingListScopeControllerProvider, (_, _) {});
    return container;
  }

  test('reads the order that an install stored raw', () {
    final container = containerWith(
      MemoryAppPreferences(
        initialStrings: {'shopping_list_order_v1': 'byName'},
      ),
    );

    expect(
      container.read(shoppingListOrderControllerProvider),
      ShoppingListOrder.byName,
    );
  });

  test('toggle stores the order name under the same name', () async {
    final preferences = MemoryAppPreferences();
    final container = containerWith(preferences);

    await container.read(shoppingListOrderControllerProvider.notifier).toggle();

    expect(preferences.getStringSync('shopping_list_order_v1'), 'byName');
    expect(await preferences.keys(), {'shopping_list_order_v1'});
  });

  test('reads the scope that an install stored raw', () {
    final container = containerWith(
      MemoryAppPreferences(
        initialStrings: {'shopping_list_scope_v1': 'private'},
      ),
    );

    expect(
      container.read(shoppingListScopeControllerProvider),
      ShoppingListScope.private,
    );
  });

  test('select stores the scope name under the same name', () async {
    final preferences = MemoryAppPreferences();
    final container = containerWith(preferences);

    await container
        .read(shoppingListScopeControllerProvider.notifier)
        .select(ShoppingListScope.both);

    expect(preferences.getStringSync('shopping_list_scope_v1'), 'both');
    expect(await preferences.keys(), {'shopping_list_scope_v1'});
  });
}
