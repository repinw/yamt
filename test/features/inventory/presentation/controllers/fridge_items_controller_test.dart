import 'dart:async';
import 'dart:collection';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/app_version_config_repository.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/application/inventory_pending_consumption_store.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/controllers/inventory_items_controller.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_revert.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_planned_meal.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_list_controller.dart';

import '../../../../helpers/inventory_item_whole_list_writes.dart';

// The controller asks for the update status, which reads the app version from
// the platform. A test without a binding, or one that disposes at once, has
// none to read.
final Override _noUpdateStatus = appUpdateStatusProvider.overrideWith(
  (ref) => const Stream.empty(),
);

class _FakeFridgeItemRepository with InventoryItemWholeListWrites {
  new({required this.onReadAll});

  final Future<List<InventoryItem>> Function() onReadAll;
  final StreamController<List<InventoryItem>> _watchController =
      StreamController<List<InventoryItem>>.broadcast();
  List<InventoryItem> savedItems = const <InventoryItem>[];
  Duration saveDelay = Duration.zero;
  bool saveAllShouldFail = false;
  bool saveAllShouldThrow = false;
  bool emitRealtimeOnSave = true;
  final Queue<bool> _saveResults = Queue<bool>();
  final Queue<Object> _saveErrors = Queue<Object>();

  @override
  Future<List<InventoryItem>> readAll() {
    return onReadAll();
  }

  /// The local cache: the last stored list, or the read list before that.
  @override
  Future<List<InventoryItem>> readAllForChange() async =>
      _stored ? savedItems : await onReadAll();

  bool _stored = false;

  @override
  Stream<List<InventoryItem>> watchAll() {
    return Stream<List<InventoryItem>>.multi((controller) {
      final watchSubscription = _watchController.stream.listen(
        controller.add,
        onError: controller.addError,
        onDone: controller.close,
      );
      unawaited(onReadAll().then(controller.add, onError: controller.addError));
      controller.onCancel = () {
        unawaited(watchSubscription.cancel());
      };
    });
  }

  /// Runs while a write is stored, like a stream update that arrives
  /// meanwhile.
  void Function()? duringReplace;

  @override
  Future<bool> replaceItems(List<InventoryItem> items) async {
    duringReplace?.call();
    if (saveDelay > Duration.zero) {
      await Future<void>.delayed(saveDelay);
    }

    savedItems = List<InventoryItem>.from(items);
    _stored = true;

    if (_saveErrors.isNotEmpty) {
      final error = _saveErrors.removeFirst();
      if (error is Error) {
        throw error;
      }
      if (error is Exception) {
        throw error;
      }
      throw StateError(error.toString());
    }
    if (saveAllShouldThrow) {
      throw StateError('saveAll failed');
    }
    if (_saveResults.isNotEmpty) {
      return _saveResults.removeFirst();
    }
    if (saveAllShouldFail) {
      return false;
    }
    if (emitRealtimeOnSave) {
      _watchController.add(savedItems);
    }
    return true;
  }

  /// Runs while an append is written, like a stream update that arrives
  /// meanwhile.
  void Function()? duringAppend;

  @override
  Future<bool> appendAll(List<InventoryItem> items) async {
    duringAppend?.call();
    await pumpEventQueue();
    return true;
  }

  Future<void> dispose() {
    return _watchController.close();
  }

  void emitWatchItems(List<InventoryItem> items) {
    _watchController.add(items);
  }

  void emitWatchError(Object error, [StackTrace? stackTrace]) {
    _watchController.addError(error, stackTrace);
  }

  void enqueueSaveResult({required bool result}) {
    _saveResults.add(result);
  }

  void enqueueSaveError(Object error) {
    _saveErrors.add(error);
  }
}

class _RecordingShoppingListController extends ShoppingListController {
  ({String name, String? brand, int quantity, double estimatedUnitPrice})?
  _addItemInput;

  @override
  Future<List<ShoppingListItem>> build() async {
    return const <ShoppingListItem>[];
  }

  @override
  Future<ShoppingListRevert?> addItemWithRevert({
    required String name,
    String? brand,
    String? note,
    ShoppingPlannedMeal? plannedFor,
    ShoppingStockLink? stock,
    String? recipe,
    int quantity = 1,
    double estimatedUnitPrice = 0.0,
    bool isPrivate = false,
  }) async {
    _addItemInput = (
      name: name,
      brand: brand,
      quantity: quantity,
      estimatedUnitPrice: estimatedUnitPrice,
    );
    return const <String, ShoppingListItem?>{};
  }
}

InventoryItem _item(String id, {int quantity = 1}) {
  return InventoryItem.create(
    id: id,
    name: 'Milk',
    entryDate: DateTime.parse('2026-02-19T10:00:00Z'),
    storeName: 'Store',
    quantity: quantity,
    unitPrice: 1,
  );
}

InventoryItem _amountItem(String id) {
  return InventoryItem.create(
    id: id,
    name: 'Juice',
    entryDate: DateTime.parse('2026-02-19T10:00:00Z'),
    storeName: 'Store',
    quantity: 2,
    initialQuantity: 2,
    unitPrice: 1,
    initialAmount: 1000,
    currentAmount: 600,
    amountUnit: InventoryAmountUnit.milliliter,
  );
}

Future<void> _waitForItems(
  ProviderContainer container,
  bool Function(List<InventoryItem> items) predicate,
) async {
  final currentItems = container.read(inventoryItemsProvider).asData?.value;
  if (currentItems != null && predicate(currentItems)) {
    return;
  }

  final ready = Completer<void>();
  late final ProviderSubscription<AsyncValue<List<InventoryItem>>> subscription;
  subscription = container.listen(inventoryItemsProvider, (_, next) {
    final items = next.asData?.value;
    if (items == null || !predicate(items) || ready.isCompleted) {
      return;
    }
    ready.complete();
    subscription.close();
  }, fireImmediately: true);
  await ready.future.timeout(const Duration(seconds: 1));
}

ProviderSubscription<AsyncValue<List<InventoryItem>>> _keepControllerAlive(
  ProviderContainer container,
) {
  // The writer keeps the undo state; the list is what the tests read.
  container.listen(inventoryItemsControllerProvider, (previous, next) {});
  return container.listen(inventoryItemsProvider, (previous, next) {});
}

void main() {
  test('build loads fridge items from repository', () async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => <InventoryItem>[_item('a')],
    );
    addTearDown(repository.dispose);
    final container = ProviderContainer(
      overrides: [
        inventoryItemRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);
    final controllerSubscription = _keepControllerAlive(container);
    addTearDown(controllerSubscription.close);

    final items = await container.read(inventoryItemsProvider.future);

    expect(items, hasLength(1));
    expect(items.single.id, 'a');
  });

  test('refresh reloads updated repository state', () async {
    var phase = 0;
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async {
        if (phase == 0) {
          return <InventoryItem>[_item('a')];
        }
        return <InventoryItem>[_item('a'), _item('b')];
      },
    );
    addTearDown(repository.dispose);
    final container = ProviderContainer(
      overrides: [
        inventoryItemRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);
    final controllerSubscription = _keepControllerAlive(container);
    addTearDown(controllerSubscription.close);

    await container.read(inventoryItemsProvider.future);
    phase = 1;
    await container.read(inventoryItemsProvider.notifier).refresh();

    final refreshed = container.read(inventoryItemsProvider).value;
    expect(refreshed, isNotNull);
    expect(refreshed, hasLength(2));
  });

  test('watchAll stream updates state in realtime', () async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => <InventoryItem>[_item('a')],
    );
    addTearDown(repository.dispose);
    final container = ProviderContainer(
      overrides: [
        inventoryItemRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);
    final controllerSubscription = _keepControllerAlive(container);
    addTearDown(controllerSubscription.close);

    final realtimeUpdate = Completer<void>();
    final subscription = container.listen(inventoryItemsProvider, (_, next) {
      if (next.asData?.value.length == 2 && !realtimeUpdate.isCompleted) {
        realtimeUpdate.complete();
      }
    }, fireImmediately: true);
    addTearDown(subscription.close);

    await container.read(inventoryItemsProvider.future);
    repository.emitWatchItems(<InventoryItem>[_item('a'), _item('b')]);
    await realtimeUpdate.future.timeout(const Duration(seconds: 1));

    final updated = container.read(inventoryItemsProvider).asData?.value;
    expect(updated, isNotNull);
    expect(updated, hasLength(2));
  });

  test('watchAll stream error puts controller into AsyncError', () async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => <InventoryItem>[_item('a')],
    );
    addTearDown(repository.dispose);
    final container = ProviderContainer(
      overrides: [
        inventoryItemRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);
    final controllerSubscription = _keepControllerAlive(container);
    addTearDown(controllerSubscription.close);

    final errorSeen = Completer<void>();
    final subscription = container.listen(inventoryItemsProvider, (_, next) {
      if (next.hasError && !errorSeen.isCompleted) {
        errorSeen.complete();
      }
    });
    addTearDown(subscription.close);

    await container.read(inventoryItemsProvider.future);
    final error = StateError('permission denied');
    repository.emitWatchError(error);
    await errorSeen.future.timeout(const Duration(seconds: 1));

    final state = container.read(inventoryItemsProvider);
    expect(state.hasError, isTrue);
    expect(state.error, same(error));
  });

  test(
    'initial watchAll stream error puts controller into AsyncError',
    () async {
      final error = StateError('permission denied');
      final repository = _FakeFridgeItemRepository(
        onReadAll: () async => throw error,
      );
      addTearDown(repository.dispose);
      final container = ProviderContainer(
        overrides: [
          inventoryItemRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);
      final controllerSubscription = _keepControllerAlive(container);
      addTearDown(controllerSubscription.close);

      await expectLater(
        container.read(inventoryItemsProvider.future),
        throwsA(same(error)),
      );

      final state = container.read(inventoryItemsProvider);
      expect(state.hasError, isTrue);
      expect(state.error, same(error));
    },
  );

  test('logout swaps repository stream and clears inventory state', () async {
    var signedIn = true;
    final signedInRepository = _FakeFridgeItemRepository(
      onReadAll: () async => <InventoryItem>[_item('a')],
    );
    final signedOutRepository = _FakeFridgeItemRepository(
      onReadAll: () async => const <InventoryItem>[],
    );
    addTearDown(signedInRepository.dispose);
    addTearDown(signedOutRepository.dispose);

    final container = ProviderContainer(
      overrides: [
        inventoryItemRepositoryProvider.overrideWith((ref) {
          if (signedIn) {
            return signedInRepository;
          }
          return signedOutRepository;
        }),
      ],
    );
    addTearDown(container.dispose);
    final controllerSubscription = _keepControllerAlive(container);
    addTearDown(controllerSubscription.close);

    await container.read(inventoryItemsProvider.future);
    expect(container.read(inventoryItemsProvider).asData?.value, hasLength(1));

    signedIn = false;
    container.invalidate(inventoryItemRepositoryProvider);
    final itemsAfterLogout = await container.read(
      inventoryItemsProvider.future,
    );

    expect(itemsAfterLogout, isEmpty);

    signedInRepository.emitWatchItems(<InventoryItem>[_item('old')]);
    await _waitForItems(container, (items) => items.isEmpty);
    expect(container.read(inventoryItemsProvider).asData?.value, isEmpty);

    signedOutRepository.emitWatchItems(<InventoryItem>[_item('new')]);
    await _waitForItems(
      container,
      (items) => items.length == 1 && items.single.id == 'new',
    );
    expect(container.read(inventoryItemsProvider).asData?.value, hasLength(1));
    expect(
      container.read(inventoryItemsProvider).asData?.value.single.id,
      'new',
    );
  });

  test('stale repository errors are ignored after repository swap', () async {
    var usesSharedRepository = true;
    final sharedRepository = _FakeFridgeItemRepository(
      onReadAll: () async => <InventoryItem>[_item('shared')],
    );
    final personalRepository = _FakeFridgeItemRepository(
      onReadAll: () async => const <InventoryItem>[],
    );
    addTearDown(sharedRepository.dispose);
    addTearDown(personalRepository.dispose);

    final container = ProviderContainer(
      overrides: [
        inventoryItemRepositoryProvider.overrideWith((ref) {
          if (usesSharedRepository) {
            return sharedRepository;
          }
          return personalRepository;
        }),
      ],
    );
    addTearDown(container.dispose);
    final controllerSubscription = _keepControllerAlive(container);
    addTearDown(controllerSubscription.close);

    await container.read(inventoryItemsProvider.future);
    usesSharedRepository = false;
    container.invalidate(inventoryItemRepositoryProvider);

    final reloadedItems = await container.read(inventoryItemsProvider.future);
    expect(reloadedItems, isEmpty);

    sharedRepository.emitWatchError(StateError('stale permission denied'));
    await Future<void>.delayed(const Duration(milliseconds: 1));

    final stateAfterStaleError = container.read(inventoryItemsProvider);
    expect(stateAfterStaleError.hasError, isFalse);
    expect(stateAfterStaleError.asData?.value, isEmpty);
  });

  test('deleteItem removes item and updates state', () async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => <InventoryItem>[_item('a'), _item('b')],
    );
    addTearDown(repository.dispose);
    final container = ProviderContainer(
      overrides: [
        inventoryItemRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);
    final controllerSubscription = _keepControllerAlive(container);
    addTearDown(controllerSubscription.close);

    await container.read(inventoryItemsProvider.future);
    final deleted = await container
        .read(inventoryItemsControllerProvider.notifier)
        .deleteItem('a');

    expect(deleted, isTrue);
    expect(repository.savedItems, hasLength(1));
    expect(repository.savedItems.single.id, 'b');
    expect(container.read(inventoryItemsProvider).value, hasLength(1));
  });

  test(
    'buyAgainItem forwards mapped values to shopping list controller',
    () async {
      final repository = _FakeFridgeItemRepository(
        onReadAll: () async => const <InventoryItem>[],
      );
      final shoppingListController = _RecordingShoppingListController();
      addTearDown(repository.dispose);

      final container = ProviderContainer(
        overrides: [
          inventoryItemRepositoryProvider.overrideWithValue(repository),
          _noUpdateStatus,
          shoppingListControllerProvider.overrideWith(
            () => shoppingListController,
          ),
        ],
      );
      addTearDown(container.dispose);

      final result = await container
          .read(inventoryItemsControllerProvider.notifier)
          .buyAgainItem(
            InventoryItem.create(
              id: 'buy-again-1',
              name: 'Milk',
              brand: 'Acme',
              entryDate: DateTime.parse('2026-02-19T10:00:00Z'),
              storeName: 'Store',
              quantity: 0,
              initialQuantity: 0,
              unitPrice: 2.5,
            ),
          );

      expect(result, isNotNull);
      expect(shoppingListController._addItemInput, isNotNull);
      expect(shoppingListController._addItemInput!.name, 'Milk');
      expect(shoppingListController._addItemInput!.brand, 'Acme');
      expect(shoppingListController._addItemInput!.quantity, 1);
      expect(shoppingListController._addItemInput!.estimatedUnitPrice, 2.5);
    },
  );

  test('undoLastDeletedItem restores deleted item at original index', () async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => <InventoryItem>[
        _item('a'),
        _item('b'),
        _item('c'),
      ],
    );
    addTearDown(repository.dispose);
    final container = ProviderContainer(
      overrides: [
        inventoryItemRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);
    final controllerSubscription = _keepControllerAlive(container);
    addTearDown(controllerSubscription.close);

    await container.read(inventoryItemsProvider.future);
    final deleted = await container
        .read(inventoryItemsControllerProvider.notifier)
        .deleteItem('b');
    await _waitForItems(
      container,
      (items) => items.length == 2 && items[0].id == 'a' && items[1].id == 'c',
    );

    final restored = await container
        .read(inventoryItemsControllerProvider.notifier)
        .undoLastDeletedItem();
    await _waitForItems(
      container,
      (items) =>
          items.length == 3 &&
          items[0].id == 'a' &&
          items[1].id == 'b' &&
          items[2].id == 'c',
    );

    expect(deleted, isTrue);
    expect(restored, isTrue);
    expect(repository.savedItems.map((item) => item.id).toList(), <String>[
      'a',
      'b',
      'c',
    ]);
  });

  test('a failed delete leaves the list unchanged', () async {
    final repository =
        _FakeFridgeItemRepository(
            onReadAll: () async => <InventoryItem>[_item('a'), _item('b')],
          )
          ..saveDelay = const Duration(milliseconds: 20)
          ..saveAllShouldFail = true
          ..emitRealtimeOnSave = false;
    addTearDown(repository.dispose);

    final container = ProviderContainer(
      overrides: [
        inventoryItemRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);
    final controllerSubscription = _keepControllerAlive(container);
    addTearDown(controllerSubscription.close);

    await container.read(inventoryItemsProvider.future);
    final deleteFuture = container
        .read(inventoryItemsControllerProvider.notifier)
        .deleteItem('a');

    final deleted = await deleteFuture;
    expect(deleted, isFalse);

    final itemsAfter = container.read(inventoryItemsProvider).value;
    expect(itemsAfter, isNotNull);
    expect(itemsAfter, hasLength(2));
    expect(itemsAfter?.map((item) => item.id), containsAll(<String>['a', 'b']));
  });

  test(
    'a delete that throws leaves the list unchanged and returns false',
    () async {
      final repository =
          _FakeFridgeItemRepository(
              onReadAll: () async => <InventoryItem>[_item('a'), _item('b')],
            )
            ..saveDelay = const Duration(milliseconds: 20)
            ..saveAllShouldThrow = true
            ..emitRealtimeOnSave = false;
      addTearDown(repository.dispose);

      final container = ProviderContainer(
        overrides: [
          inventoryItemRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);
      final controllerSubscription = _keepControllerAlive(container);
      addTearDown(controllerSubscription.close);

      await container.read(inventoryItemsProvider.future);
      final shownLengths = <int>[];
      container.listen(
        inventoryItemsProvider,
        (_, next) => shownLengths.add(next.value?.length ?? -1),
      );
      final deleteFuture = container
          .read(inventoryItemsControllerProvider.notifier)
          .deleteItem('a');

      final deleted = await deleteFuture;
      expect(deleted, isFalse);
      // The list never showed the delete that failed.
      expect(shownLengths, isNot(contains(1)));

      final itemsAfter = container.read(inventoryItemsProvider).value;
      expect(itemsAfter, isNotNull);
      expect(itemsAfter, hasLength(2));
      expect(
        itemsAfter?.map((item) => item.id),
        containsAll(<String>['a', 'b']),
      );
    },
  );

  test(
    'sequential deletes keep consistent state when first save fails',
    () async {
      final repository =
          _FakeFridgeItemRepository(
              onReadAll: () async => <InventoryItem>[_item('a'), _item('b')],
            )
            ..saveDelay = const Duration(milliseconds: 20)
            ..emitRealtimeOnSave = false
            ..enqueueSaveResult(result: false)
            ..enqueueSaveResult(result: true);
      addTearDown(repository.dispose);

      final container = ProviderContainer(
        overrides: [
          inventoryItemRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);
      final controllerSubscription = _keepControllerAlive(container);
      addTearDown(controllerSubscription.close);

      await container.read(inventoryItemsProvider.future);
      final deleteA = container
          .read(inventoryItemsControllerProvider.notifier)
          .deleteItem('a');
      final deleteB = container
          .read(inventoryItemsControllerProvider.notifier)
          .deleteItem('b');

      expect(await deleteA, isFalse);
      expect(await deleteB, isTrue);

      final finalItems = container.read(inventoryItemsProvider).value;
      expect(finalItems, isNotNull);
      expect(finalItems, hasLength(1));
      expect(finalItems?.single.id, 'a');
    },
  );

  test(
    'throwAwayItem reduces quantity and keeps item if quantity remains',
    () async {
      final repository = _FakeFridgeItemRepository(
        onReadAll: () async => <InventoryItem>[
          _item('a').copyWith(quantity: 3),
        ],
      );
      addTearDown(repository.dispose);
      final container = ProviderContainer(
        overrides: [
          inventoryItemRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);
      final controllerSubscription = _keepControllerAlive(container);
      addTearDown(controllerSubscription.close);

      await container.read(inventoryItemsProvider.future);
      final updated = await container
          .read(inventoryItemsControllerProvider.notifier)
          .throwAwayItemDetailed('a', 2);
      await _waitForItems(
        container,
        (items) => items.length == 1 && items.single.quantity == 1,
      );

      expect(updated, isNotNull);
      expect(repository.savedItems, hasLength(1));
      expect(repository.savedItems.single.quantity, 1);
      expect(container.read(inventoryItemsProvider).value, hasLength(1));
    },
  );

  test('a finalized eat shows its new stock without a save', () async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => <InventoryItem>[_item('a').copyWith(quantity: 3)],
    );
    addTearDown(repository.dispose);
    final container = ProviderContainer(
      overrides: [
        inventoryItemRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);
    final controllerSubscription = _keepControllerAlive(container);
    addTearDown(controllerSubscription.close);
    await container.read(inventoryItemsProvider.future);
    final pending = container
        .read(inventoryPendingConsumptionStoreProvider)
        .stage(_item('a').copyWith(quantity: 3), 2);
    final consumedAt = DateTime.parse('2026-02-20T12:00:00Z');

    container
        .read(inventoryPendingConsumptionStoreProvider)
        .finalize(
          id: pending!.id,
          itemId: 'a',
          quantity: 1,
          currentAmount: 0,
          consumedAt: consumedAt,
        );

    final item = container.read(inventoryItemsProvider).value?.single;
    expect(item?.quantity, 1);
    expect(item?.lastConsumedAt, consumedAt);
    expect(repository.savedItems, isEmpty);
  });

  test('a throw-away that throws leaves the quantity unchanged', () async {
    final repository =
        _FakeFridgeItemRepository(
            onReadAll: () async => <InventoryItem>[
              _item('a').copyWith(quantity: 3),
            ],
          )
          ..saveDelay = const Duration(milliseconds: 20)
          ..saveAllShouldThrow = true
          ..emitRealtimeOnSave = false;
    addTearDown(repository.dispose);

    final container = ProviderContainer(
      overrides: [
        inventoryItemRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);
    final controllerSubscription = _keepControllerAlive(container);
    addTearDown(controllerSubscription.close);

    await container.read(inventoryItemsProvider.future);
    final removal = container
        .read(inventoryItemsControllerProvider.notifier)
        .throwAwayItemDetailed('a', 1);

    final updated = await removal;
    expect(updated, isNull);

    final itemsAfter = container.read(inventoryItemsProvider).value;
    expect(itemsAfter, isNotNull);
    expect(itemsAfter, hasLength(1));
    expect(itemsAfter?.single.quantity, 3);
  });

  test('a throw-away that throws leaves the item in stock', () async {
    final repository =
        _FakeFridgeItemRepository(
            onReadAll: () async => <InventoryItem>[
              _item('a').copyWith(quantity: 1),
            ],
          )
          ..saveDelay = const Duration(milliseconds: 20)
          ..saveAllShouldThrow = true
          ..emitRealtimeOnSave = false;
    addTearDown(repository.dispose);

    final container = ProviderContainer(
      overrides: [
        inventoryItemRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);
    final controllerSubscription = _keepControllerAlive(container);
    addTearDown(controllerSubscription.close);

    await container.read(inventoryItemsProvider.future);
    final removal = container
        .read(inventoryItemsControllerProvider.notifier)
        .throwAwayItemDetailed('a', 1);

    final updated = await removal;
    expect(updated, isNull);

    final itemsAfter = container.read(inventoryItemsProvider).value;
    expect(itemsAfter, isNotNull);
    expect(itemsAfter, hasLength(1));
    expect(itemsAfter?.single.id, 'a');
    expect(itemsAfter?.single.quantity, 1);
  });

  test(
    'throwAwayItem clips amount and keeps quantity-based item at zero stock',
    () async {
      final repository = _FakeFridgeItemRepository(
        onReadAll: () async => <InventoryItem>[
          _item('a').copyWith(quantity: 3),
        ],
      );
      addTearDown(repository.dispose);
      final container = ProviderContainer(
        overrides: [
          inventoryItemRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);
      final controllerSubscription = _keepControllerAlive(container);
      addTearDown(controllerSubscription.close);

      await container.read(inventoryItemsProvider.future);
      final updated = await container
          .read(inventoryItemsControllerProvider.notifier)
          .throwAwayItemDetailed('a', 99);

      expect(updated, isNotNull);
      expect(repository.savedItems, hasLength(1));
      expect(repository.savedItems.single.quantity, 0);
      expect(container.read(inventoryItemsProvider).value, hasLength(1));
      expect(container.read(inventoryItemsProvider).value?.single.quantity, 0);
    },
  );

  test('throwAwayItemDetailed returns the actual discarded amount', () async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => <InventoryItem>[_amountItem('a')],
    );
    addTearDown(repository.dispose);
    final container = ProviderContainer(
      overrides: [
        inventoryItemRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);
    final controllerSubscription = _keepControllerAlive(container);
    addTearDown(controllerSubscription.close);

    await container.read(inventoryItemsProvider.future);
    final result = await container
        .read(inventoryItemsControllerProvider.notifier)
        .throwAwayItemDetailed('a', 9999);

    expect(result, isNotNull);
    expect(result?.removedAmount, 600);
  });

  test('restoreConsumedItems increases quantity-based stock again', () async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => <InventoryItem>[
        _item('a').copyWith(
          quantity: 0,
          lastConsumedAt: DateTime.parse('2026-02-20T12:00:00Z'),
        ),
      ],
    );
    addTearDown(repository.dispose);
    final container = ProviderContainer(
      overrides: [
        inventoryItemRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);
    final controllerSubscription = _keepControllerAlive(container);
    addTearDown(controllerSubscription.close);

    await container.read(inventoryItemsProvider.future);
    final restored = await container
        .read(inventoryItemsControllerProvider.notifier)
        .restoreConsumedItems({'a': 1});

    expect(restored, isTrue);
    expect(repository.savedItems.single.quantity, 1);
    expect(repository.savedItems.single.lastConsumedAt, isNull);
    expect(container.read(inventoryItemsProvider).value?.single.quantity, 1);
  });

  test('restoreConsumedItems increases amount-based stock again', () async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => <InventoryItem>[_amountItem('a')],
    );
    addTearDown(repository.dispose);
    final container = ProviderContainer(
      overrides: [
        inventoryItemRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);
    final controllerSubscription = _keepControllerAlive(container);
    addTearDown(controllerSubscription.close);

    await container.read(inventoryItemsProvider.future);
    final restored = await container
        .read(inventoryItemsControllerProvider.notifier)
        .restoreConsumedItems({'a': 200});

    expect(restored, isTrue);
    expect(repository.savedItems.single.currentAmount, 800);
    expect(repository.savedItems.single.quantity, 2);
  });

  test('an added item shows when the stream sends a list meanwhile', () async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => <InventoryItem>[_item('a')],
    );
    addTearDown(repository.dispose);
    final container = ProviderContainer(
      overrides: [
        inventoryItemRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);
    final controllerSubscription = _keepControllerAlive(container);
    addTearDown(controllerSubscription.close);
    await container.read(inventoryItemsProvider.future);
    repository.duringAppend = () =>
        repository.emitWatchItems(<InventoryItem>[_item('a'), _item('c')]);

    final added = await container
        .read(inventoryItemsControllerProvider.notifier)
        .addItem(_item('b'));

    expect(added, isTrue);
    expect(container.read(inventoryItemsProvider).value?.map((i) => i.id), [
      'a',
      'c',
      'b',
    ]);
  });

  test('a disposed controller turns a change down', () async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => <InventoryItem>[_item('a')],
    );
    addTearDown(repository.dispose);
    final container = ProviderContainer(
      overrides: [
        inventoryItemRepositoryProvider.overrideWithValue(repository),
        _noUpdateStatus,
      ],
    );
    final controller = container.read(
      inventoryItemsControllerProvider.notifier,
    );
    container.dispose();

    expect(await controller.addItem(_item('b')), isFalse);
    expect(await controller.throwAwayItemDetailed('a', 1), isNull);
  });

  test('two quick throw-aways keep both when the stream sends an older list '
      'meanwhile (#309)', () async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => <InventoryItem>[_item('a', quantity: 3)],
    )..emitRealtimeOnSave = false;
    addTearDown(repository.dispose);
    final container = ProviderContainer(
      overrides: [
        inventoryItemRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);
    final controllerSubscription = _keepControllerAlive(container);
    addTearDown(controllerSubscription.close);
    await container.read(inventoryItemsProvider.future);
    var stale = true;
    repository.duringReplace = () {
      if (stale) {
        stale = false;
        repository.emitWatchItems(<InventoryItem>[
          _item('a', quantity: 3),
          _item('b'),
        ]);
      }
    };
    final controller = container.read(
      inventoryItemsControllerProvider.notifier,
    );

    await Future.wait([
      controller.throwAwayItemDetailed('a', 1),
      controller.throwAwayItemDetailed('a', 1),
    ]);

    expect(repository.savedItems.firstWhere((i) => i.id == 'a').quantity, 1);
    expect(container.read(inventoryItemsProvider).value?.map((i) => i.id), [
      'a',
      'b',
    ]);
  });

  test('a quick throw-away after an older list arrived late keeps the first '
      '(#309)', () async {
    final repository = _FakeFridgeItemRepository(
      onReadAll: () async => <InventoryItem>[_item('a', quantity: 3)],
    )..emitRealtimeOnSave = false;
    addTearDown(repository.dispose);
    final container = ProviderContainer(
      overrides: [
        inventoryItemRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);
    final controllerSubscription = _keepControllerAlive(container);
    addTearDown(controllerSubscription.close);
    await container.read(inventoryItemsProvider.future);
    final controller = container.read(
      inventoryItemsControllerProvider.notifier,
    );

    await controller.throwAwayItemDetailed('a', 1);
    repository.emitWatchItems(<InventoryItem>[_item('a', quantity: 3)]);
    await pumpEventQueue();
    await controller.throwAwayItemDetailed('a', 1);

    expect(repository.savedItems.single.quantity, 1);
  });
}
