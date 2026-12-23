import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/app_version_config_repository.dart';
import 'package:yamt/core/domain/known_item_icons.dart';
import 'package:yamt/features/shoppinglist/application/shopping_list_names_service.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_list_controller.dart';

/// In-memory list that replaces the whole list on save, as the real
/// repository does. The watch emits only the first snapshot, so a write is
/// not seen by the controller before the test says so.
class _ReplacingRepository implements ShoppingListRepository {
  List<ShoppingListItem> stored = const [];
  Completer<void>? holdReadAll;

  @override
  bool holdsUnmigratedItems = false;

  @override
  bool privateUnreadable = false;

  @override
  Future<List<ShoppingListItem>> readAll() async {
    final read = List<ShoppingListItem>.of(stored);
    final hold = holdReadAll;
    if (hold != null) await hold.future;
    return read;
  }

  @override
  Stream<List<ShoppingListItem>> watchAll() =>
      Stream.fromFuture(Future.value(List<ShoppingListItem>.of(stored)));

  @override
  Future<void> updateStockImages(
    Map<String, ShoppingStockLink> links, {
    required Set<String> privateIds,
  }) async {}

  @override
  Future<void> updateIcons(
    Map<String, ItemIconToStore> icons, {
    required Set<String> privateIds,
  }) async {}

  @override
  Future<bool> saveAll(List<ShoppingListItem> items) async {
    await Future<void>.delayed(Duration.zero);
    stored = List<ShoppingListItem>.of(items);
    return true;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _ReplacingRepository repository;
  late ProviderContainer container;

  setUp(() async {
    repository = _ReplacingRepository();
    container = ProviderContainer(
      overrides: [
        shoppingListRepositoryProvider.overrideWithValue(repository),
        appUpdateStatusProvider.overrideWith((ref) => const Stream.empty()),
      ],
    );
    addTearDown(container.dispose);
    final subscription = container.listen(
      shoppingListControllerProvider,
      (previous, next) {},
    );
    addTearDown(subscription.close);
    await container.read(shoppingListControllerProvider.future);
  });

  List<String> storedNames() => [for (final i in repository.stored) i.name];

  test(
    'one writer: service add and controller addItem together keep both',
    () async {
      final service = container.read(shoppingListNamesServiceProvider);
      final controller = container.read(
        shoppingListControllerProvider.notifier,
      );

      await Future.wait([
        service.add('Milch'),
        controller.addItem(name: 'Brot'),
      ]);

      expect(storedNames(), unorderedEquals(['Milch', 'Brot']));
    },
  );

  test(
    'one writer: held service read does not drop a controller save',
    () async {
      final service = container.read(shoppingListNamesServiceProvider);
      final controller = container.read(
        shoppingListControllerProvider.notifier,
      );
      final hold = repository.holdReadAll = Completer<void>();

      final serviceDone = service.add('Milch');
      await Future<void>.delayed(Duration.zero);
      await controller.addItem(name: 'Brot');
      hold.complete();
      await serviceDone;

      expect(storedNames(), unorderedEquals(['Milch', 'Brot']));
    },
  );
}
