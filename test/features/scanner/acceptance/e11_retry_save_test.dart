import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import 'gateway_harness.dart';

void main() {
  const names = ['Bananen', 'Hafermilch', 'Butter', 'Eier', 'Brot'];

  void expectFiveOnce(SaveRig rig) {
    expect(rig.inventory.items, hasLength(5));
    for (final name in names) {
      expect(rig.countOf(name), 1, reason: name);
    }
  }

  Future<SaveRig> rig() async {
    final r = SaveRig();
    await r.start();
    return r;
  }

  test(
    'E11: first try wrote nothing; retry gives 5 items, each once',
    () async {
      final r = await rig();
      r.plan.failFrom = 1;
      expect(await r.save(), isTrue);
      expect(r.inventory.items, isEmpty);

      r.plan.failFrom = null;
      expect(await r.save(), isFalse);
      expectFiveOnce(r);
    },
  );

  test(
    'E11: the new product Hafermilch exists once, 5 items each once',
    () async {
      final r = await rig();
      r.inventory.failAll = true;
      expect(await r.save(), isTrue);
      expect(r.inventory.items, isEmpty);

      r.inventory.failAll = false;
      expect(await r.save(), isFalse);
      expect(
        r.catalog.stored.values.where((g) => g.name == 'Hafermilch'),
        hasLength(1),
      );
      expectFiveOnce(r);
    },
  );

  test('E11: 3 of 5 items written; retry gives 5 items, each once', () async {
    final r = await rig();
    r.inventory.itemLimit = 3;
    expect(await r.save(), isTrue);
    expect(r.inventory.items, hasLength(3));

    r.inventory.itemLimit = null;
    expect(await r.save(), isFalse);
    expectFiveOnce(r);
  });

  test(
    'E11: all items written, aliases not; each alias written once',
    () async {
      final r = await rig();
      r.aliases.failAll = true;
      expect(await r.save(), isTrue);

      r.aliases.failAll = false;
      expect(await r.save(), isFalse);
      expectFiveOnce(r);
      for (final printed in [
        'Bananen Lose MT',
        'Hafermilch',
        'Butter',
        'Eier',
        'Brot',
      ]) {
        expect(r.aliases.writtenFor(printed), 1, reason: printed);
      }
    },
  );

  test(
    'E11: everything written, the last answer lost; nothing twice, draft ends',
    () async {
      final dry = await rig();
      expect(await dry.save(), isFalse);
      final writeCalls = dry.plan.calls;

      final r = await rig();
      r.plan
        ..failFrom = writeCalls
        ..writeThenThrow = true;
      expect(await r.save(), isTrue);
      expectFiveOnce(r);

      r.plan.failFrom = null;
      expect(await r.save(), isFalse);
      expectFiveOnce(r);
      expect(r.aliases.writtenFor('Bananen Lose MT'), 1);
      expect(
        r.catalog.stored.values.where((g) => g.name == 'Hafermilch'),
        hasLength(1),
      );
    },
  );

  final changes = <String, InventoryItem Function(InventoryItem)>{
    'ate 100 g (1 kg to 900 g)': (i) => i.copyWith(currentAmount: 900),
    'used it in a cooked meal': (i) => i.copyWith(currentAmount: 650),
    'changed amount by hand': (i) => i.copyWith(quantity: 7),
    'a household member changed it': (i) => i.copyWith(currentAmount: 300),
  };
  for (final entry in changes.entries) {
    test(
      'E11: Bananen saved, then ${entry.key}; retry keeps it, once',
      () async {
        final r = await rig();
        r.inventory.itemLimit = 3;
        expect(await r.save(), isTrue);
        expect(r.countOf('Bananen'), 1, reason: 'Bananen is the first line');
        final changed = entry.value(r.item('Bananen'));
        r.inventory.items = [
          for (final i in r.inventory.items)
            if (i.id == changed.id) changed else i,
        ];

        r.inventory.itemLimit = null;
        expect(await r.save(), isFalse);
        expect(r.countOf('Bananen'), 1);
        expect(r.item('Bananen'), changed);
        expectFiveOnce(r);
      },
    );
  }

  test(
    'E11: Bananen saved, then deleted from the Vorrat; it does not come back',
    () async {
      final r = await rig();
      r.inventory.itemLimit = 3;
      expect(await r.save(), isTrue);
      expect(r.countOf('Bananen'), 1, reason: 'Bananen is the first line');
      await r.inventory.delete(r.item('Bananen').id);

      r.inventory.itemLimit = null;
      expect(await r.save(), isFalse);
      expect(r.countOf('Bananen'), 0);
      for (final name in names.where((n) => n != 'Bananen')) {
        expect(r.countOf(name), 1, reason: name);
      }
    },
  );

  test(
    'E11: alias written in the first try is not written a second time',
    () async {
      final r = await rig();
      r.inventory.itemLimit =
          3; // fails after the aliases of other steps or before
      expect(await r.save(), isTrue);
      final firstTry = r.aliases.writtenFor('Bananen Lose MT');

      r.inventory.itemLimit = null;
      expect(await r.save(), isFalse);
      expect(r.aliases.writtenFor('Bananen Lose MT'), 1);
      expect(firstTry, lessThanOrEqualTo(1));
    },
  );
}
