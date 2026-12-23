import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/known_item_icons.dart';
import 'package:yamt/features/shoppinglist/application/shopping_list_writer.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';

ShoppingListItem _item(String name) => ShoppingListItem(
  id: name,
  name: name,
  normalizedName: name.toLowerCase(),
  normalizedBrand: '',
  quantity: 1,
  estimatedUnitPrice: 0,
);

class _Repository implements ShoppingListRepository {
  List<ShoppingListItem> stored = const [];
  bool saveResult = true;
  Exception? readError;
  Completer<void>? holdRead;
  int saveCalls = 0;

  @override
  bool holdsUnmigratedItems = false;

  @override
  bool privateUnreadable = false;

  @override
  Future<List<ShoppingListItem>> readAll() async {
    final error = readError;
    if (error != null) throw error;
    final read = List<ShoppingListItem>.of(stored);
    final hold = holdRead;
    if (hold != null) await hold.future;
    return read;
  }

  @override
  Stream<List<ShoppingListItem>> watchAll() => const Stream.empty();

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
    saveCalls++;
    await Future<void>.delayed(Duration.zero);
    if (saveResult) stored = List<ShoppingListItem>.of(items);
    return saveResult;
  }
}

void main() {
  late _Repository repository;
  late ShoppingListWriter writer;

  setUp(() {
    repository = _Repository();
    writer = ShoppingListWriter(repository, iconOfItem: (_) => null);
  });

  List<String> names(List<ShoppingListItem> items) => [
    for (final i in items) i.name,
  ];

  test('edit re-reads when a save ran since its read began', () async {
    final hold = repository.holdRead = Completer<void>();
    List<ShoppingListItem>? seen;

    final edit = writer.edit((stored) {
      seen = stored;
      return [...stored, _item('Brot')];
    });
    await Future<void>.delayed(Duration.zero);
    repository.holdRead = null;
    await writer.run((save) => save([_item('Milch')]));
    hold.complete();
    await edit;

    expect(names(seen!), ['Milch']);
    expect(names(repository.stored), ['Milch', 'Brot']);
  });

  test('a failed save is not passed to the listeners', () async {
    final heard = <List<ShoppingListItem>>[];
    writer.addListener(heard.add);
    repository.saveResult = false;

    final saved = await writer.run((save) => save([_item('Milch')]));

    expect(saved, isFalse);
    expect(heard, isEmpty);
  });

  test('a stored list is passed to the listeners', () async {
    final heard = <List<ShoppingListItem>>[];
    writer.addListener(heard.add);

    await writer.run((save) => save([_item('Milch')]));

    expect(heard.map(names), [
      ['Milch'],
    ]);
  });

  test('edit throws a StateError when the save returns false', () async {
    repository.saveResult = false;

    await expectLater(
      writer.edit((stored) => [_item('Milch')]),
      throwsStateError,
    );
  });

  test('edit passes a read error on', () async {
    repository.readError = Exception('unreadable');

    await expectLater(
      writer.edit((stored) => [_item('Milch')]),
      throwsA(isA<Exception>()),
    );
    expect(repository.saveCalls, 0);
  });

  test('edit with a change that returns null saves nothing', () async {
    await writer.edit((stored) => null);

    expect(repository.saveCalls, 0);
  });

  test('the remover of addListener stops the calls', () async {
    final heard = <List<ShoppingListItem>>[];
    final remove = writer.addListener(heard.add);

    await writer.run((save) => save([_item('Milch')]));
    remove();
    await writer.run((save) => save([_item('Brot')]));

    expect(heard.map(names), [
      ['Milch'],
    ]);
  });

  test('operations run one after the other', () async {
    final log = <String>[];
    final gate = Completer<void>();

    final first = writer.run((save) async {
      log.add('first start');
      await gate.future;
      log.add('first end');
    });
    final second = writer.run((save) async => log.add('second'));
    await Future<void>.delayed(Duration.zero);
    expect(log, ['first start']);
    gate.complete();
    await Future.wait([first, second]);

    expect(log, ['first start', 'first end', 'second']);
  });

  test('a failed operation does not stop the next one', () async {
    final failing = writer.run<void>((save) async => throw StateError('x'));
    final next = writer.run((save) async => 'ok');

    await expectLater(failing, throwsStateError);
    expect(await next, 'ok');
  });

  test(
    'saves and lastSaved start empty and follow stored lists only',
    () async {
      expect(writer.saves, 0);
      expect(writer.lastSaved, isNull);

      final first = [_item('Milch')];
      await writer.run((save) => save(first));
      repository.saveResult = false;
      await writer.run((save) => save([_item('Brot')]));

      expect(writer.saves, 1);
      expect(writer.lastSaved, first);
    },
  );
}
