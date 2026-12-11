import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_subscription.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';

import '../support/fake_shopping_list_repository.dart';

ShoppingListItem _item(String name) => ShoppingListItem(
  id: name,
  name: name,
  normalizedName: name.toLowerCase(),
  normalizedBrand: '',
  quantity: 1,
  estimatedUnitPrice: 0,
);

/// A repository whose stream the test drives by hand.
class _ManualRepository extends FakeShoppingListRepository {
  new();

  final controllers = <StreamController<List<ShoppingListItem>>>[];

  @override
  Stream<List<ShoppingListItem>> watchAll() {
    final controller = StreamController<List<ShoppingListItem>>();
    controllers.add(controller);
    return controller.stream;
  }
}

void main() {
  late _ManualRepository repository;
  late ShoppingListSubscription subscription;

  setUp(() {
    repository = _ManualRepository();
    subscription = ShoppingListSubscription();
    addTearDown(subscription.cancel);
  });

  Future<ShoppingListStart?> start() =>
      subscription.start(repository, onData: (_) {}, onError: (_, _) {});

  test(
    'K88: a start that is replaced before its first snapshot gives null',
    () async {
      final first = start();
      await pumpEventQueue();
      final second = start();
      await pumpEventQueue();

      expect(await first, isNull);
      repository.controllers.last.add([_item('Milch')]);
      final result = await second;
      expect(result!.items.single.name, 'Milch');
      expect(result.mayStore(), isTrue);
    },
  );

  test(
    'K88: a start that is cancelled before its first snapshot gives null',
    () async {
      final first = start();
      await pumpEventQueue();
      await subscription.cancel();

      expect(await first, isNull);
    },
  );

  test('K88: a stream that closes without a snapshot gives an empty start '
      'that may not store', () async {
    final first = start();
    await pumpEventQueue();
    await repository.controllers.single.close();

    final result = await first;

    expect(result!.items, isEmpty);
    expect(result.mayStore(), isFalse);
  });

  test(
    'K88: a normal start may store, until a later start replaces it',
    () async {
      final first = start();
      await pumpEventQueue();
      repository.controllers.single.add([_item('Milch')]);
      final result = (await first)!;
      expect(result.mayStore(), isTrue);

      final second = start();
      await pumpEventQueue();

      expect(result.mayStore(), isFalse);
      repository.controllers.last.add([_item('Brot')]);
      expect((await second)!.mayStore(), isTrue);
    },
  );

  test('K88: a stopped start may not store', () async {
    final first = start();
    await pumpEventQueue();
    repository.controllers.single.add([_item('Milch')]);
    final result = (await first)!;

    await subscription.cancel();

    expect(result.mayStore(), isFalse);
  });

  test('later snapshots go to onData, not to the start', () async {
    final seen = <String>[];
    final first = subscription.start(
      repository,
      onData: (items) => seen.addAll([for (final i in items) i.name]),
      onError: (_, _) {},
    );
    await pumpEventQueue();
    repository.controllers.single
      ..add([_item('Milch')])
      ..add([_item('Brot')]);
    await first;
    await pumpEventQueue();

    expect(seen, ['Brot']);
  });
}
