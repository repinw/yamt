import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/app_version_config_repository.dart';
import 'package:yamt/core/domain/app_update_status.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_list_controller.dart';

import '../../support/fake_shopping_list_repository.dart';

/// Keeps every list that was stored, in order.
class _RecordingRepository extends FakeShoppingListRepository {
  new({super.initialItems});

  final List<List<String>> saves = [];

  @override
  Future<bool> saveAll(List<ShoppingListItem> items) {
    saves.add([for (final i in items) i.name]);
    return super.saveAll(items);
  }
}

/// A repository whose realtime stream never delivers the stored list.
class _SilentRepository extends _RecordingRepository {
  new() : super();

  final _silent = StreamController<List<ShoppingListItem>>.broadcast();

  @override
  Stream<List<ShoppingListItem>> watchAll() => _silent.stream;
}

ShoppingListItem _item(String name) => ShoppingListItem(
  id: name,
  name: name,
  normalizedName: name.toLowerCase(),
  normalizedBrand: '',
  quantity: 1,
  estimatedUnitPrice: 0,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final now = DateTime(2026, 12, 11, 12);

  Future<ProviderContainer> containerFor(
    FakeShoppingListRepository repository,
  ) async {
    final container = ProviderContainer(
      overrides: [
        shoppingListRepositoryProvider.overrideWithValue(repository),
        appUpdateStatusProvider.overrideWith(
          (ref) => Stream.value(const AppUpToDate()),
        ),
        clockProvider.overrideWithValue(() => now),
      ],
    );
    addTearDown(container.dispose);
    addTearDown(repository.dispose);
    final status = container.listen(appUpdateStatusProvider, (_, _) {});
    addTearDown(status.close);
    await container.read(appUpdateStatusProvider.future);
    return container;
  }

  _RecordingRepository oldFormat() =>
      _RecordingRepository(initialItems: [_item('Milch'), _item('Eier')])
        ..holdsUnmigratedItems = true;

  test('K88: a start replaced while loading stores neither an empty list '
      'nor any list of its own', () async {
    final repository = oldFormat();
    final container = await containerFor(repository);
    final subscription = container.listen(
      shoppingListControllerProvider,
      (_, _) {},
    );
    addTearDown(subscription.close);

    // The first start is still loading; a second one replaces it.
    container.invalidate(shoppingListControllerProvider);
    final shown = await container.read(shoppingListControllerProvider.future);
    await pumpEventQueue();

    expect(repository.saves, isNot(contains(isEmpty)));
    expect(repository.saves, hasLength(1));
    expect(repository.saves.single, unorderedEquals(['Milch', 'Eier']));
    expect([for (final i in repository.savedItems) i.name], hasLength(2));
    expect([for (final i in shown) i.name], unorderedEquals(['Milch', 'Eier']));
  });

  test('K88: a start that never received the stored list stores nothing, '
      'not even an unchanged list', () async {
    final repository = _SilentRepository()..holdsUnmigratedItems = true;
    final container = await containerFor(repository);
    final subscription = container.listen(
      shoppingListControllerProvider,
      (_, _) {},
    );
    addTearDown(subscription.close);
    await pumpEventQueue();

    // Loading is stopped and replaced; neither start ever got the list.
    container.invalidate(shoppingListControllerProvider);
    await pumpEventQueue();
    subscription.close();
    await pumpEventQueue();

    expect(repository.saves, isEmpty);
  });

  test('K88 guard: a normal start with old entries still stores the list '
      "in today's form", () async {
    final repository = oldFormat();
    final container = await containerFor(repository);
    final subscription = container.listen(
      shoppingListControllerProvider,
      (_, _) {},
    );
    addTearDown(subscription.close);

    final shown = await container.read(shoppingListControllerProvider.future);

    expect(repository.saves, hasLength(1));
    expect(repository.saves.single, unorderedEquals(['Milch', 'Eier']));
    expect([for (final i in shown) i.name], unorderedEquals(['Milch', 'Eier']));
  });
}
