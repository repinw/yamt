import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_sections.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_shelf.dart';

ShoppingListItem _item(
  String id, {
  bool isDone = false,
  bool isArchived = false,
  bool isFavorite = false,
  int repeatEveryDays = 0,
}) => ShoppingListItem(
  id: id,
  name: id,
  normalizedName: id,
  normalizedBrand: '',
  quantity: 1,
  estimatedUnitPrice: 0,
  isDone: isDone,
  isArchived: isArchived,
  isFavorite: isFavorite,
  repeatEveryDays: repeatEveryDays,
);

List<String> _ids(List<ShoppingListItem> items) => [
  for (final item in items) item.id,
];

List<ShoppingListItem> _tiles(ShoppingListSections sections) => [
  for (final group in sections.tileGroups)
    for (final tile in group.tiles) tile.item,
];

List<ShoppingListItem> _favorites(ShoppingListSections sections) => [
  for (final group in sections.favoriteGroups)
    for (final tile in group.tiles) tile.item,
];

List<ShoppingListItem> _groupItems(ShoppingListTileGroup group) => [
  for (final tile in group.tiles) tile.item,
];

void main() {
  test('an empty list has empty sections and zero counts', () {
    final sections = ShoppingListSections(const []);

    expect(_tiles(sections), isEmpty);
    expect(sections.cart, isEmpty);
    expect(sections.favoriteGroups, isEmpty);
    expect((sections.favoriteCount, sections.openCount), (0, 0));
    expect((sections.entryCount, sections.doneCount), (0, 0));
  });

  test('open entries are tiles and done entries are in the cart', () {
    final sections = ShoppingListSections([
      _item('a'),
      _item('b', isDone: true),
      _item('c'),
      _item('d', isDone: true),
    ]);

    expect(_ids(_tiles(sections)), ['a', 'c']);
    expect(_ids(sections.cart), ['b', 'd']);
    expect((sections.entryCount, sections.doneCount), (4, 2));
  });

  test('archived entries are on no list and count nowhere', () {
    final sections = ShoppingListSections([
      _item('a'),
      _item('b', isArchived: true),
      _item('c', isArchived: true, isDone: true),
    ]);

    expect(_ids(_tiles(sections)), ['a']);
    expect(sections.cart, isEmpty);
    expect((sections.entryCount, sections.doneCount), (1, 0));
  });

  test('favorites are the saved entries that are not on the list (K64, '
      'K66)', () {
    final sections = ShoppingListSections([
      _item('plain'),
      _item('fav', isFavorite: true),
      _item('repeat', repeatEveryDays: 7, isArchived: true),
      _item('both', isDone: true, isFavorite: true, repeatEveryDays: 3),
      _item('gone', isFavorite: true, isArchived: true),
      _item('goneDone', isFavorite: true, isArchived: true, isDone: true),
    ]);

    expect(_ids(_favorites(sections)), ['gone', 'goneDone']);
    expect(sections.favoriteCount, 2);
    expect(_ids(_tiles(sections)), ['plain', 'fav']);
    expect(_ids(sections.cart), ['both']);
    expect((sections.entryCount, sections.doneCount), (3, 1));
    expect(sections.openCount, 2);
  });

  test('a favorite tile forgets the note and the meal of its last time', () {
    final sections = ShoppingListSections([
      _item('gone', isFavorite: true, isArchived: true).copyWith(
        note: '500 g',
        plannedFor: (day: DateTime(2026, 11, 17), mealType: MealType.dinner),
      ),
    ]);

    final item = _favorites(sections).single;
    expect((item.note, item.plannedFor), (null, null));
  });

  test('favorites stand under their shelves, or by name', () {
    final items = [
      _item('Milch', isFavorite: true, isArchived: true),
      _item('Apfel', isFavorite: true, isArchived: true),
    ];

    final byShelf = ShoppingListSections(items);
    final byName = ShoppingListSections(items, byShelf: false);

    expect(
      [for (final group in byShelf.favoriteGroups) group.shelf?.name],
      ['produce', 'chilled'],
    );
    expect(byName.favoriteGroups.single.shelf, isNull);
    expect(_ids(_favorites(byName)), ['Apfel', 'Milch']);
  });

  test('a just ticked entry stays a tile but counts as done', () {
    final sections = ShoppingListSections(
      [_item('a', isDone: true), _item('b', isDone: true), _item('c')],
      justTicked: {'a'},
    );

    expect(_ids(_tiles(sections)), ['a', 'c']);
    expect(_ids(sections.cart), ['b']);
    expect((sections.entryCount, sections.doneCount), (3, 2));
  });

  test('a just ticked id of an open or missing entry changes nothing', () {
    final sections = ShoppingListSections(
      [_item('a'), _item('b', isDone: true)],
      justTicked: {'a', 'gone'},
    );

    expect(_ids(_tiles(sections)), ['a']);
    expect(_ids(sections.cart), ['b']);
    expect((sections.entryCount, sections.doneCount), (2, 1));
  });

  test('a just ticked archived entry does not come back', () {
    final sections = ShoppingListSections(
      [_item('a', isDone: true, isArchived: true)],
      justTicked: {'a'},
    );

    expect(_tiles(sections), isEmpty);
    expect(sections.cart, isEmpty);
    expect(sections.entryCount, 0);
  });

  test('a pending done state wins over the stored one', () {
    final sections = ShoppingListSections(
      [_item('a'), _item('b', isDone: true), _item('c')],
      pendingDone: const {'a': true, 'b': false},
    );

    expect(_ids(_tiles(sections)), ['b', 'c']);
    expect(_ids(sections.cart), ['a']);
    expect(_tiles(sections).first.isDone, isFalse);
    expect((sections.entryCount, sections.doneCount), (3, 1));
  });

  test('an entry ticked a moment ago shows as a ticked tile before its save '
      'reached the list', () {
    final sections = ShoppingListSections(
      [_item('a')],
      justTicked: const {'a'},
      pendingDone: const {'a': true},
    );

    expect(_tiles(sections).single.isDone, isTrue);
    expect(sections.cart, isEmpty);
    expect(sections.doneCount, 1);
  });

  test('by shelf the tiles stand under their shelves in shop order, with '
      'the household choice', () {
    final sections = ShoppingListSections(
      [_item('Milch'), _item('Qwrtz'), _item('Äpfel')],
      choices: const {'qwrtz': ShoppingShelf.frozen},
    );

    expect(
      [
        for (final group in sections.tileGroups)
          '${group.shelf?.name}: ${_ids(_groupItems(group))}',
      ],
      ['produce: [Äpfel]', 'chilled: [Milch]', 'frozen: [Qwrtz]'],
    );
  });

  test('by name the tiles stand in one group without a shelf', () {
    final sections = ShoppingListSections([
      _item('b'),
      _item('a'),
    ], byShelf: false);

    expect(sections.tileGroups.single.shelf, isNull);
    expect(_ids(_tiles(sections)), ['a', 'b']);
  });
}
