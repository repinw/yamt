import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/scanner/domain/receipt_item_id.dart';

import '../../acceptance/gateway_harness.dart';

void main() {
  Future<SaveRig> rig() async {
    final r = SaveRig();
    await r.start();
    return r;
  }

  test('lines marked saved are not written again', () async {
    final r = await rig();
    await r.drafts.markItemsSaved(r.draftId, {'l1', 'l2'});
    await r.drafts.markAliasesSaved(r.draftId, {'l1', 'l2'});

    expect(await r.save(), isFalse);

    expect(r.vorratNames.toSet(), {'Butter', 'Eier', 'Brot'});
    expect(r.aliases.writtenFor('Bananen Lose MT'), 0);
    expect(r.aliases.writtenFor('Butter'), 1);
  });

  test(
    'an item found in stock but unmarked is marked without a second write',
    () async {
      final r = await rig();
      // The kill came between the write of the item and its mark.
      final changed = InventoryItem.create(
        id: receiptItemId(r.draftId, 'l1'),
        name: 'Bananen',
        entryDate: DateTime(2026, 12, 9),
        storeName: 'REWE',
        quantity: 1,
      ).copyWith(currentAmount: 123);
      r.inventory.items = [changed];

      expect(await r.save(), isFalse);

      expect(r.countOf('Bananen'), 1);
      expect(r.item('Bananen'), changed);
      expect(r.item('Bananen').id, receiptItemId(r.draftId, 'l1'));
      expect(r.inventory.items, hasLength(5));
      expect((await r.draft()).savedLineIds, contains('l1'));
    },
  );

  test('a failed line stops the save; earlier lines stay marked', () async {
    final r = await rig();
    r.inventory.itemLimit = 3;

    expect(await r.save(), isTrue);

    expect((await r.draft()).savedLineIds, {'l1', 'l2', 'l3'});
    expect(r.inventory.items, hasLength(3));
  });

  test('the alias fails after the item was written: the retry writes only the '
      'alias, and an item deleted meanwhile does not come back', () async {
    final r = await rig();
    r.aliases.failAll = true;
    expect(await r.save(), isTrue);
    final draft = await r.draft();
    expect(draft.savedLineIds, {'l1'});
    expect(draft.aliasLineIds, isEmpty);
    await r.inventory.delete(r.item('Bananen').id);

    r.aliases.failAll = false;
    expect(await r.save(), isFalse);

    expect(r.countOf('Bananen'), 0);
    expect(r.aliases.writtenFor('Bananen Lose MT'), 1);
    expect(r.inventory.items, hasLength(4));
  });

  test(
    'the alias fails after the item write: a changed item stays as it is',
    () async {
      final r = await rig();
      r.aliases.failAll = true;
      expect(await r.save(), isTrue);
      final changed = r.item('Bananen').copyWith(currentAmount: 300);
      r.inventory.items = [changed];

      r.aliases.failAll = false;
      expect(await r.save(), isFalse);

      expect(r.item('Bananen'), changed);
      expect(r.countOf('Bananen'), 1);
    },
  );

  test('the alias of a saved line is not counted again on the retry', () async {
    final r = await rig();
    r.inventory.itemLimit = 3;
    expect(await r.save(), isTrue);
    final aliasesBefore = r.aliases.written.length;

    r.inventory.itemLimit = null;
    expect(await r.save(), isFalse);

    expect(r.aliases.written.length, 5);
    expect(aliasesBefore, lessThan(5));
    expect(r.aliases.writtenFor('Bananen Lose MT'), 1);
  });

  test('removeSavedLines deletes the derived ids and nothing else', () async {
    final r = await rig();
    expect(await r.save(), isFalse);
    expect(r.inventory.items, hasLength(5));

    await r.gateway().removeSavedLines(
      draftId: r.draftId,
      lineIds: {'l1', 'l3'},
    );

    expect(r.vorratNames.toSet(), {'Hafermilch', 'Eier', 'Brot'});
  });

  test('removeSavedLines throws when the Vorrat refuses', () async {
    final r = await rig();
    expect(await r.save(), isFalse);
    r.inventory.failDelete = true;

    await expectLater(
      r.gateway().removeSavedLines(draftId: r.draftId, lineIds: {'l1'}),
      throwsA(anything),
    );
  });

  test('a receipt without a draft is not saved', () async {
    final r = await rig();
    final loose = r.receipt.copyWith(draftId: null);

    await expectLater(
      r.gateway().saveReceipt(receipt: loose, items: loose.savableItems),
      throwsA(isA<StateError>()),
    );
    expect(r.inventory.items, isEmpty);
  });
}
