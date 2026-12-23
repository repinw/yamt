import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/features/shoppinglist/application/shopping_list_names_service.dart';
import 'package:yamt/features/shoppinglist/application/shopping_list_writer.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';

import '../support/fake_shopping_list_repository.dart';

final _now = DateTime(2026, 12, 22, 10);

const _flour = ShoppingListItem(
  id: 'flour',
  name: 'Mehl',
  normalizedName: 'mehl',
  normalizedBrand: '',
  quantity: 1,
  estimatedUnitPrice: 0,
);

ShoppingListItem _entry(
  String name, {
  int quantity = 1,
  bool isDone = false,
  bool isPrivate = false,
}) => ShoppingListItem(
  id: name,
  name: name,
  normalizedName: name.toLowerCase(),
  normalizedBrand: '',
  quantity: quantity,
  estimatedUnitPrice: 0,
  isDone: isDone,
  isPrivate: isPrivate,
);

void main() {
  List<(String, String?, int)> saved(FakeShoppingListRepository repository) => [
    for (final item in repository.savedItems)
      (item.name, item.note, item.quantity),
  ];

  test('adds the names that are not on the list yet, as the catalog calls '
      'them (K34)', () async {
    final repository = FakeShoppingListRepository(initialItems: [_flour]);
    addTearDown(repository.dispose);

    await ShoppingListNamesService(
      repository,
      ShoppingListWriter(repository, iconOfItem: (_) => null),
      now: () => _now,
    ).addMissing(['1 mittlere Zwiebel', '200 g Karotten', '2 Zwiebeln', ' ']);

    expect(saved(repository), [
      ('Mehl', null, 1),
      ('Zwiebeln', '1 mittlere', 3),
      ('Karotten', '200 g', 1),
    ]);
  });

  test('a line joins the entry of its name: quantity on top, note grows '
      '(K58)', () async {
    final repository = FakeShoppingListRepository(initialItems: [_flour]);
    addTearDown(repository.dispose);

    await ShoppingListNamesService(
      repository,
      ShoppingListWriter(repository, iconOfItem: (_) => null),
      now: () => _now,
    ).addMissing(['200 g Mehl']);

    expect(saved(repository), [('Mehl', '200 g', 2)]);
  });

  test('asking twice for the same source does not double, also with two open '
      'entries of the name in other brands (K58)', () async {
    final repository = FakeShoppingListRepository(
      initialItems: [
        _entry('Milch')
            .copyWith(id: 'alpro', brand: 'Alpro', normalizedBrand: 'alpro'),
        _entry('Milch').copyWith(
          id: 'wei',
          brand: 'Weihenstephan',
          normalizedBrand: 'weihenstephan',
        ),
      ],
    );
    addTearDown(repository.dispose);
    final service = ShoppingListNamesService(
      repository,
      ShoppingListWriter(repository, iconOfItem: (_) => null),
      now: () => _now,
    );

    await service.addMissingLines([(text: 'Milch', pieces: null)], source: 'r');
    await service.addMissingLines([(text: 'Milch', pieces: null)], source: 'r');

    expect(
      {for (final item in repository.savedItems) item.id: item.quantity},
      {'alpro': 2, 'wei': 1},
    );
  });

  test('a hand-added entry takes the recipe line in (K58)', () async {
    final repository = FakeShoppingListRepository(
      initialItems: [_entry('Zwiebeln', quantity: 2)],
    );
    addTearDown(repository.dispose);

    await ShoppingListNamesService(
      repository,
      ShoppingListWriter(repository, iconOfItem: (_) => null),
      now: () => _now,
    ).addMissing(['1 mittlere Zwiebel']);

    expect(saved(repository), [('Zwiebeln', '1 mittlere', 3)]);
  });

  test(
    'two lines with one ingredient make one entry, notes joined (K59)',
    () async {
      final repository = FakeShoppingListRepository();
      addTearDown(repository.dispose);

      await ShoppingListNamesService(
        repository,
        ShoppingListWriter(repository, iconOfItem: (_) => null),
        now: () => _now,
      ).addMissing(['1 mittlere Zwiebel', '1 kleine Zwiebel']);

      expect(saved(repository), [('Zwiebeln', '1 mittlere, 1 kleine', 2)]);
    },
  );

  test('asking twice for the same lines does not double them', () async {
    final repository = FakeShoppingListRepository();
    addTearDown(repository.dispose);
    final service = ShoppingListNamesService(
      repository,
      ShoppingListWriter(repository, iconOfItem: (_) => null),
      now: () => _now,
    );

    await service.addMissing([
      '1 mittlere Zwiebel',
      '1 kleine Zwiebel',
    ], source: 'run-1');
    await service.addMissing([
      '1 mittlere Zwiebel',
      '1 kleine Zwiebel',
    ], source: 'run-1');

    expect(saved(repository), [('Zwiebeln', '1 mittlere, 1 kleine', 2)]);
  });

  test('the same recipe added twice stays one line of the entry', () async {
    final repository = FakeShoppingListRepository();
    addTearDown(repository.dispose);
    final service = ShoppingListNamesService(
      repository,
      ShoppingListWriter(repository, iconOfItem: (_) => null),
      now: () => _now,
    );

    await service.addMissing(['200 g Karotten'], source: 'run-1');
    await service.addMissing(['200 g Karotten'], source: 'run-1');

    expect(saved(repository), [('Karotten', '200 g', 1)]);
  });

  test('a ticked-off entry comes back with the new quantity alone', () async {
    final repository = FakeShoppingListRepository(
      initialItems: [_entry('Zwiebeln', quantity: 5, isDone: true)],
    );
    addTearDown(repository.dispose);

    await ShoppingListNamesService(
      repository,
      ShoppingListWriter(repository, iconOfItem: (_) => null),
      now: () => _now,
    ).addMissing(['2 Zwiebeln']);

    final item = repository.savedItems.single;
    expect((item.quantity, item.isDone), (2, false));
  });

  test(
    'a product on the private list still goes on the household list',
    () async {
      final repository = FakeShoppingListRepository(
        initialItems: [_entry('Zwiebeln', isPrivate: true)],
      );
      addTearDown(repository.dispose);

      await ShoppingListNamesService(
        repository,
        ShoppingListWriter(repository, iconOfItem: (_) => null),
        now: () => _now,
      ).addMissing(['Zwiebeln']);

      expect(repository.savedItems.map((item) => (item.name, item.isPrivate)), [
        ('Zwiebeln', true),
        ('Zwiebeln', false),
      ]);
    },
  );

  // Source: K58 in lib/features/shoppinglist/CRITERIA.md, user decision
  // 2026-11-25: the same source twice does not double, so no write is needed.
  test('a line whose source is on the open entry needs no write', () async {
    final repository = FakeShoppingListRepository(
      initialItems: [
        _flour.copyWith(sources: ['run-1']),
      ],
    )..saveAllShouldFail = true;
    addTearDown(repository.dispose);

    await ShoppingListNamesService(
      repository,
      ShoppingListWriter(repository, iconOfItem: (_) => null),
      now: () => _now,
    ).addMissing(['mehl'], source: 'run-1');
  });

  // Source: K58, same decision: a line without an addition and with a new
  // source raises the quantity of the open entry.
  test(
    'a line without an addition and a new source raises the quantity',
    () async {
      final repository = FakeShoppingListRepository(initialItems: [_flour]);
      addTearDown(repository.dispose);

      await ShoppingListNamesService(
        repository,
        ShoppingListWriter(repository, iconOfItem: (_) => null),
        now: () => _now,
      ).addMissing(['2 Mehl'], source: 'run-1');

      final item = repository.savedItems.single;
      expect((item.quantity, item.note), (3, null));
      expect(item.sources, ['run-1']);
    },
  );

  test(
    'a line without an addition and no source raises it each time',
    () async {
      final repository = FakeShoppingListRepository(initialItems: [_flour]);
      addTearDown(repository.dispose);
      final service = ShoppingListNamesService(
        repository,
        ShoppingListWriter(repository, iconOfItem: (_) => null),
        now: () => _now,
      );

      await service.addMissing(['Mehl']);
      await service.addMissing(['Mehl']);

      expect(repository.savedItems.single.quantity, 3);
    },
  );

  test('a failed read never replaces the list', () async {
    final repository = FakeShoppingListRepository(
      initialItems: [_flour],
      onReadAll: () => Future.error(StateError('offline')),
    );
    addTearDown(repository.dispose);

    await expectLater(
      ShoppingListNamesService(
        repository,
        ShoppingListWriter(repository, iconOfItem: (_) => null),
        now: () => _now,
      ).addMissing(['Milch']),
      throwsStateError,
    );
    expect(repository.savedItems, isEmpty);
  });

  test('a failed save says so', () async {
    final repository = FakeShoppingListRepository()..saveAllShouldFail = true;
    addTearDown(repository.dispose);

    await expectLater(
      ShoppingListNamesService(
        repository,
        ShoppingListWriter(repository, iconOfItem: (_) => null),
        now: () => _now,
      ).addMissing(['Mehl']),
      throwsStateError,
    );
  });

  test('two sources with the same amount add up (600 g Karotten)', () async {
    final repository = FakeShoppingListRepository();
    addTearDown(repository.dispose);
    final service = ShoppingListNamesService(
      repository,
      ShoppingListWriter(repository, iconOfItem: (_) => null),
      now: () => _now,
    );

    await service.addMissing(['600 g Karotten'], source: 'run-1');
    await service.addMissing(['600 g Karotten'], source: 'run-2');

    expect(saved(repository), [('Karotten', '600 g', 2)]);
    expect(repository.savedItems.single.sources, ['run-1', 'run-2']);
  });

  test('without a source nothing counts as asked before', () async {
    final repository = FakeShoppingListRepository();
    addTearDown(repository.dispose);
    final service = ShoppingListNamesService(
      repository,
      ShoppingListWriter(repository, iconOfItem: (_) => null),
      now: () => _now,
    );

    await service.addMissing(['600 g Karotten']);
    await service.addMissing(['600 g Karotten']);

    expect(saved(repository), [('Karotten', '600 g', 2)]);
  });

  test(
    'a source that was put back on the list asks again after it left',
    () async {
      final repository = FakeShoppingListRepository();
      addTearDown(repository.dispose);
      final service = ShoppingListNamesService(
        repository,
        ShoppingListWriter(repository, iconOfItem: (_) => null),
        now: () => _now,
      );
      await service.addMissing(['600 g Karotten'], source: 'run-1');
      await repository.saveAll([
        repository.savedItems.single.copyWith(isArchived: true),
      ]);

      await service.addMissing(['600 g Karotten'], source: 'run-1');

      final item = repository.savedItems.single;
      expect((item.isOpen, item.quantity), (true, 1));
      expect(item.sources, ['run-1']);
    },
  );

  group('the Vorrat link (K89)', () {
    const link = (itemId: 'v1', imageUrl: 'https://x.test/m.jpg');

    ShoppingListNamesService serviceOn(FakeShoppingListRepository repository) =>
        ShoppingListNamesService(
          repository,
          ShoppingListWriter(repository, iconOfItem: (_) => null),
          now: () => _now,
        );

    test('add stores the link on a new entry', () async {
      final repository = FakeShoppingListRepository();
      addTearDown(repository.dispose);

      await serviceOn(repository).add('Vollmilch', brand: 'Arla', stock: link);

      expect(repository.savedItems.single.stock, link);
    });

    test('add without a link stores none', () async {
      final repository = FakeShoppingListRepository();
      addTearDown(repository.dispose);

      await serviceOn(repository).add('Vollmilch');

      expect(repository.savedItems.single.stock, isNull);
    });

    test('add on an open entry without an image takes the link and raises '
        'the count', () async {
      final repository = FakeShoppingListRepository(
        initialItems: [_entry('Vollmilch')],
      );
      addTearDown(repository.dispose);

      await serviceOn(repository).add('Vollmilch', stock: link);

      final item = repository.savedItems.single;
      expect((item.quantity, item.stock), (2, link));
    });

    test('add on an open entry with an image keeps that image', () async {
      const kept = (itemId: 'v2', imageUrl: 'https://x.test/old.jpg');
      final repository = FakeShoppingListRepository(
        initialItems: [_entry('Vollmilch').copyWith(stock: kept)],
      );
      addTearDown(repository.dispose);

      await serviceOn(repository).add('Vollmilch', stock: link);

      expect(repository.savedItems.single.stock, kept);
    });
  });

  group('the drawn icon a line takes along (#967)', () {
    const milchIcon = ItemIcon(name: 'milch', generation: 1);
    const butterIcon = ItemIcon(name: 'butter', generation: 1);

    ShoppingListItem withIcon(String name, ItemIcon icon) => ShoppingListItem(
      id: name,
      name: name,
      normalizedName: name.toLowerCase(),
      normalizedBrand: '',
      quantity: 1,
      estimatedUnitPrice: 0,
      icon: icon,
    );

    Future<FakeShoppingListRepository> run(
      List<ShoppingListItem> initial,
      Iterable<String> names,
      Map<String, ItemIcon> icons,
    ) async {
      final repository = FakeShoppingListRepository(initialItems: initial);
      addTearDown(repository.dispose);
      await ShoppingListNamesService(
        repository,
        ShoppingListWriter(repository, iconOfItem: (_) => null),
        now: () => _now,
      ).addMissing(names, icons: icons);
      return repository;
    }

    test('a new entry takes the icon given for its text', () async {
      final repository = await run(
        const [],
        ['200 g Karotten', 'Salz'],
        {'200 g Karotten': milchIcon},
      );

      expect(
        {for (final item in repository.savedItems) item.name: item.icon},
        {'Karotten': milchIcon, 'Salz': null},
      );
    });

    test('an open entry that has a named icon keeps it', () async {
      final repository = await run(
        [withIcon('Mehl', milchIcon)],
        ['200 g Mehl'],
        {'200 g Mehl': butterIcon},
      );

      expect(repository.savedItems.single.icon, milchIcon);
      expect(repository.savedItems.single.quantity, 2);
    });

    test('an open entry with "nothing fits" takes the new icon', () async {
      final repository = await run(
        [withIcon('Mehl', const ItemIcon(name: null, generation: 1))],
        ['200 g Mehl'],
        {'200 g Mehl': butterIcon},
      );

      expect(repository.savedItems.single.icon, butterIcon);
    });

    test('an open entry without an icon takes the new icon', () async {
      final repository = await run([_flour], ['200 g Mehl'], {
        '200 g Mehl': butterIcon,
      });

      expect(repository.savedItems.single.icon, butterIcon);
    });

    test(
      'an entry with a named icon keeps it when the line brings none',
      () async {
        final repository = await run(
          [withIcon('Mehl', milchIcon)],
          ['200 g Mehl'],
          const {},
        );

        expect(repository.savedItems.single.icon, milchIcon);
      },
    );

    test(
      'addMissingLines: a line with pieces takes its icon by its text',
      () async {
        final repository = FakeShoppingListRepository();
        addTearDown(repository.dispose);

        await ShoppingListNamesService(
          repository,
          ShoppingListWriter(repository, iconOfItem: (_) => null),
          now: () => _now,
        ).addMissingLines(
          [(text: '1 mittlere Zwiebel', pieces: 1)],
          icons: {'1 mittlere Zwiebel': milchIcon},
        );

        expect(repository.savedItems.single.name, 'Zwiebeln');
        expect(repository.savedItems.single.icon, milchIcon);
      },
    );
  });
}
