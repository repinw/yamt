import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/shoppinglist/application/shopping_list_writer.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_list_saved_lists.dart';

import '../../support/fake_shopping_list_repository.dart';

ShoppingListItem _item(String name, {bool isPrivate = false}) =>
    ShoppingListItem(
      id: name,
      name: name,
      normalizedName: name.toLowerCase(),
      normalizedBrand: '',
      quantity: 1,
      estimatedUnitPrice: 0,
      isPrivate: isPrivate,
    );

List<String> _names(Iterable<ShoppingListItem> items) => [
  for (final i in items) i.name,
];

void main() {
  final now = DateTime(2026, 12, 10, 12);
  late FakeShoppingListRepository repository;
  late ShoppingListWriter writer;

  setUp(() {
    repository = FakeShoppingListRepository();
    writer = ShoppingListWriter(repository, iconOfItem: (_) => null);
    addTearDown(repository.dispose);
  });

  test('keepPrivateEntries takes household entries of the saved list and '
      'private entries of the current one', () {
    final result = keepPrivateEntries(
      [_item('Milch'), _item('Alt', isPrivate: true)],
      [_item('Brot'), _item('Geheim', isPrivate: true)],
    );

    expect(_names(result), ['Milch', 'Geheim']);
  });

  test('renewal keeps a save that was queued ahead of it', () async {
    final snapshot = [_item('Milch')];
    final savesAtStart = writer.saves;
    final gate = Completer<void>();
    final ahead = writer.run((save) async {
      await gate.future;
      return await save([_item('Milch'), _item('Brot')]);
    });

    final renewed = renewStoredShoppingList(
      writer: writer,
      savesAtStart: savesAtStart,
      snapshot: snapshot,
      mayStore: () => true,
      now: now,
      mayRewrite: true,
      privateUnreadable: false,
    );
    gate.complete();
    await ahead;
    final result = await renewed;

    expect(_names(result), ['Milch', 'Brot']);
    expect(_names(writer.lastSaved!), ['Milch', 'Brot']);
    expect(writer.saves, 2);
  });

  test('renewal without an earlier save works on the snapshot', () async {
    final snapshot = [_item('Milch')];

    final result = await renewStoredShoppingList(
      writer: writer,
      savesAtStart: writer.saves,
      snapshot: snapshot,
      mayStore: () => true,
      now: now,
      mayRewrite: false,
      privateUnreadable: false,
    );

    expect(result, same(snapshot));
    expect(writer.saves, 0);
  });

  test('renewal with an unreadable private list merges the earlier save '
      'with the private entries of the snapshot', () async {
    final snapshot = [_item('Milch'), _item('Geheim', isPrivate: true)];
    final savesAtStart = writer.saves;
    await writer.run((save) => save([_item('Milch'), _item('Brot')]));

    final result = await renewStoredShoppingList(
      writer: writer,
      savesAtStart: savesAtStart,
      snapshot: snapshot,
      mayStore: () => true,
      now: now,
      mayRewrite: true,
      privateUnreadable: true,
    );

    expect(_names(result), ['Milch', 'Brot', 'Geheim']);
    expect(_names(writer.lastSaved!), ['Milch', 'Brot', 'Geheim']);
  });

  test('a failed renewal save leaves the base', () async {
    final snapshot = [_item('Milch')];
    repository.saveAllShouldFail = true;

    final result = await renewStoredShoppingList(
      writer: writer,
      savesAtStart: writer.saves,
      snapshot: snapshot,
      mayStore: () => true,
      now: now,
      mayRewrite: true,
      privateUnreadable: false,
    );

    expect(result, same(snapshot));
  });

  test('K88: renewal that may not store leaves the list and returns the '
      'snapshot', () async {
    final snapshot = [_item('Milch')];

    final result = await renewStoredShoppingList(
      writer: writer,
      savesAtStart: writer.saves,
      snapshot: snapshot,
      mayStore: () => false,
      now: now,
      mayRewrite: true,
      privateUnreadable: false,
    );

    expect(result, same(snapshot));
    expect(writer.saves, 0);
    expect(repository.savedItems, isEmpty);
  });

  test('K88: renewal whose start turns stale while it waits in the writer '
      'queue stores nothing', () async {
    final snapshot = [_item('Milch')];
    var current = true;
    final gate = Completer<void>();
    final ahead = writer.run((save) => gate.future);

    final renewed = renewStoredShoppingList(
      writer: writer,
      savesAtStart: writer.saves,
      snapshot: snapshot,
      mayStore: () => current,
      now: now,
      mayRewrite: true,
      privateUnreadable: false,
    );
    await pumpEventQueue();
    current = false;
    gate.complete();
    await ahead;
    final result = await renewed;

    expect(result, same(snapshot));
    expect(writer.saves, 0);
    expect(repository.savedItems, isEmpty);
  });
}
