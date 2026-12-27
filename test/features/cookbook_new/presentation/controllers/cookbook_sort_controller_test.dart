import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/features/cookbook_new/domain/cookbook_recipe_order.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/'
    'cookbook_sort_controller.dart';

import '../../../../helpers/memory_app_preferences.dart';

const _key = 'cookbook_sort_order_v1';

ProviderContainer _container(MemoryAppPreferences preferences) {
  final container = ProviderContainer(
    overrides: [appPreferencesProvider.overrideWithValue(preferences)],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('nothing stored: the default is "last cooked"', () {
    final container = _container(MemoryAppPreferences());
    expect(
      container.read(cookbookSortControllerProvider),
      CookbookSortOrder.lastCooked,
    );
  });

  test('the stored choice is read back', () {
    final container = _container(
      MemoryAppPreferences(initialStrings: {_key: 'fewestKcal'}),
    );
    expect(
      container.read(cookbookSortControllerProvider),
      CookbookSortOrder.fewestKcal,
    );
  });

  test('an unknown stored value falls back to the default', () {
    final container = _container(
      MemoryAppPreferences(initialStrings: {_key: 'by-colour'}),
    );
    expect(
      container.read(cookbookSortControllerProvider),
      CookbookSortOrder.lastCooked,
    );
  });

  test('choosing sets the order and stores it for the next start', () async {
    final preferences = MemoryAppPreferences();
    final container = _container(preferences);

    await container
        .read(cookbookSortControllerProvider.notifier)
        .choose(CookbookSortOrder.name);

    expect(
      container.read(cookbookSortControllerProvider),
      CookbookSortOrder.name,
    );
    expect(preferences.getStringSync(_key), 'name');
    expect(
      _container(preferences).read(cookbookSortControllerProvider),
      CookbookSortOrder.name,
    );
  });
}
