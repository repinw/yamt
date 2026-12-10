import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/app_version_config_repository.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/shoppinglist/application/shopping_list_names_service.dart';
import 'package:yamt/features/shoppinglist/application/shopping_list_writer.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_list_controller.dart';

import '../../support/fake_shopping_list_repository.dart';

class _HeldSaveRepository extends FakeShoppingListRepository {
  new({super.initialItems});

  Completer<void>? holdNextSave;
  final saveReached = Completer<void>();

  @override
  Future<bool> saveAll(List<ShoppingListItem> items) async {
    final hold = holdNextSave;
    holdNextSave = null;
    if (hold != null) {
      if (!saveReached.isCompleted) saveReached.complete();
      await hold.future;
    }
    return await super.saveAll(items);
  }
}

ShoppingListItem _item(String name, {DateTime? due, bool isPrivate = false}) =>
    ShoppingListItem(
      id: name,
      name: name,
      normalizedName: name.toLowerCase(),
      normalizedBrand: '',
      quantity: 1,
      estimatedUnitPrice: 0,
      isDone: due != null,
      repeatEveryDays: due == null ? 0 : 7,
      nextDueDate: due,
      isPrivate: isPrivate,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final now = DateTime(2026, 12, 10, 12);

  ProviderContainer containerFor(FakeShoppingListRepository repository) {
    final container = ProviderContainer(
      overrides: [
        shoppingListRepositoryProvider.overrideWithValue(repository),
        appUpdateStatusProvider.overrideWith((ref) => const Stream.empty()),
        clockProvider.overrideWithValue(() => now),
      ],
    );
    addTearDown(container.dispose);
    addTearDown(repository.dispose);
    return container;
  }

  List<String> names(Iterable<ShoppingListItem> items) => [
    for (final i in items) i.name,
  ];

  test('a names-service save reaches the controller state before its next '
      'queued mutation', () async {
    final repository = FakeShoppingListRepository()..emitRealtimeOnSave = false;
    final container = containerFor(repository);
    final subscription = container.listen(
      shoppingListControllerProvider,
      (_, _) {},
    );
    addTearDown(subscription.close);
    await container.read(shoppingListControllerProvider.future);
    final service = container.read(shoppingListNamesServiceProvider);
    final controller = container.read(shoppingListControllerProvider.notifier);

    final added = service.add('Milch');
    final second = controller.addItem(name: 'Brot');
    await added;
    expect(
      names(container.read(shoppingListControllerProvider).requireValue),
      contains('Milch'),
    );
    await second;

    expect(
      names(container.read(shoppingListControllerProvider).requireValue),
      unorderedEquals(['Milch', 'Brot']),
    );
    expect(names(repository.savedItems), unorderedEquals(['Milch', 'Brot']));
  });

  test('a mutation during a pending build save finishes and both changes '
      'are stored', () async {
    final yesterday = now.subtract(const Duration(days: 1));
    final repository = _HeldSaveRepository(
      initialItems: [_item('Milch', due: yesterday)],
    );
    final hold = repository.holdNextSave = Completer<void>();
    final container = containerFor(repository);
    final subscription = container.listen(
      shoppingListControllerProvider,
      (_, _) {},
    );
    addTearDown(subscription.close);
    await repository.saveReached.future;
    expect(container.read(shoppingListControllerProvider).isLoading, isTrue);

    final added = container
        .read(shoppingListControllerProvider.notifier)
        .addItem(name: 'Brot');
    await pumpEventQueue();
    hold.complete();
    final ok = await added.timeout(const Duration(seconds: 5));

    expect(ok, isTrue);
    final stored = repository.savedItems;
    expect(names(stored), unorderedEquals(['Milch', 'Brot']));
    expect(stored.firstWhere((i) => i.name == 'Milch').isDone, isFalse);
  });

  test('a mutation queued just before refresh is not lost: it waits for the '
      'reload and then saves', () async {
    final repository = FakeShoppingListRepository(
      initialItems: [_item('Milch')],
    );
    final container = containerFor(repository);
    final subscription = container.listen(
      shoppingListControllerProvider,
      (_, _) {},
    );
    addTearDown(subscription.close);
    await container.read(shoppingListControllerProvider.future);
    final controller = container.read(shoppingListControllerProvider.notifier);

    final added = controller.addItem(name: 'Brot');
    final refreshed = controller.refresh();
    final ok = await added.timeout(const Duration(seconds: 5));
    await refreshed.timeout(const Duration(seconds: 5));

    expect(ok, isTrue);
    expect(names(repository.savedItems), contains('Brot'));
    expect(
      names(container.read(shoppingListControllerProvider).requireValue),
      containsAll(['Milch', 'Brot']),
    );
  });

  test('after the writer is rebuilt a queued mutation retries with the new '
      'writer and does not save through the old repository', () async {
    final oldRepository = FakeShoppingListRepository(
      initialItems: [_item('Milch')],
    );
    final newRepository = FakeShoppingListRepository(
      initialItems: [_item('Milch')],
    );
    final container = ProviderContainer(
      overrides: [
        shoppingListRepositoryProvider.overrideWith(
          (ref) => ref.watch(_repositoryHolder),
        ),
        _repositoryHolder.overrideWith(() => _Holder(oldRepository)),
        appUpdateStatusProvider.overrideWith((ref) => const Stream.empty()),
        clockProvider.overrideWithValue(() => now),
      ],
    );
    addTearDown(container.dispose);
    addTearDown(oldRepository.dispose);
    addTearDown(newRepository.dispose);
    final subscription = container.listen(
      shoppingListControllerProvider,
      (_, _) {},
    );
    addTearDown(subscription.close);
    await container.read(shoppingListControllerProvider.future);
    final oldWriter = container.read(shoppingListWriterProvider);
    final gate = Completer<void>();
    final blocker = oldWriter.run((save) => gate.future);
    final controller = container.read(shoppingListControllerProvider.notifier);
    oldRepository.savedItems = const [];

    final added = controller.addItem(name: 'Brot');
    await pumpEventQueue();
    container.read(_repositoryHolder.notifier).state = newRepository;
    await pumpEventQueue();
    gate.complete();
    await blocker;
    final ok = await added.timeout(const Duration(seconds: 5));

    expect(ok, isTrue);
    expect(names(oldRepository.savedItems), isNot(contains('Brot')));
    expect(names(newRepository.savedItems), contains('Brot'));
    expect(
      names(container.read(shoppingListControllerProvider).requireValue),
      contains('Brot'),
    );
  });

  test('with an unreadable private list a names-service save keeps the '
      'private entries in the controller state', () async {
    final household = _item('Milch');
    final private = _item('Geheim', isPrivate: true);
    var readable = [household, private];
    final repository =
        FakeShoppingListRepository(onReadAll: () async => List.of(readable))
          ..privateUnreadable = true
          ..emitRealtimeOnSave = false;
    final container = containerFor(repository);
    final subscription = container.listen(
      shoppingListControllerProvider,
      (_, _) {},
    );
    addTearDown(subscription.close);
    await container.read(shoppingListControllerProvider.future);
    readable = [household];

    await container.read(shoppingListNamesServiceProvider).add('Brot');

    expect(
      names(container.read(shoppingListControllerProvider).requireValue),
      unorderedEquals(['Milch', 'Brot', 'Geheim']),
    );
  });

  test('a mutation after a watch error works on the last list and saves it '
      'plus the new entry', () async {
    final repository = FakeShoppingListRepository(
      initialItems: [_item('Milch')],
    );
    final container = containerFor(repository);
    final subscription = container.listen(
      shoppingListControllerProvider,
      (_, _) {},
    );
    addTearDown(subscription.close);
    await container.read(shoppingListControllerProvider.future);
    repository.emitWatchError(StateError('watch broke'));
    await Future<void>.delayed(Duration.zero);
    expect(container.read(shoppingListControllerProvider).hasError, isTrue);
    final controller = container.read(shoppingListControllerProvider.notifier);

    final added = await controller
        .addItem(name: 'Brot')
        .timeout(const Duration(seconds: 5));

    expect(added, isTrue);
    expect(names(repository.savedItems), unorderedEquals(['Milch', 'Brot']));
  });

  test('a mutation after a build error returns false and null', () async {
    final repository = FakeShoppingListRepository(
      onReadAll: () async => throw StateError('unreadable'),
    );
    final container = containerFor(repository);
    final subscription = container.listen(
      shoppingListControllerProvider,
      (_, _) {},
    );
    addTearDown(subscription.close);
    await expectLater(
      container.read(shoppingListControllerProvider.future),
      throwsStateError,
    );
    final controller = container.read(shoppingListControllerProvider.notifier);

    expect(await controller.addItem(name: 'Brot'), isFalse);
    expect(await controller.addItemWithRevert(name: 'Brot'), isNull);
    expect(repository.savedItems, isEmpty);
  });
}

class _Holder extends Notifier<ShoppingListRepository> {
  new(this._initial);

  final ShoppingListRepository _initial;

  @override
  ShoppingListRepository build() => _initial;
}

final _repositoryHolder = NotifierProvider<_Holder, ShoppingListRepository>(() {
  throw UnimplementedError();
});
