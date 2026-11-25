import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_sections.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_shelf.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_suggestion.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_suggestion_queue.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_suggestion_tiles.dart';

final ({DateTime day, MealType mealType}) _dinner = (
  day: DateTime(2026, 11, 17),
  mealType: MealType.dinner,
);

const _bananas = ShoppingSuggestion(name: 'Bananen', isOutOfStock: true);
const _skyr = ShoppingSuggestion(name: 'Skyr', isLowStock: true);
const _butter = ShoppingSuggestion(name: 'Butter', purchaseCount: 3);

List<String> _names(ShoppingListTileGroup group) => [
  for (final tile in group.tiles) tile.item.name,
];

List<ShoppingListTileGroup> _groups(
  List<ShoppingSuggestion> suggestions, {
  bool byShelf = true,
}) =>
    groupShoppingSuggestions(suggestions, byShelf: byShelf, choices: const {});

void main() {
  test('the plan comes first, then the shelves in shop order (K65)', () {
    final groups = _groups([
      _skyr,
      _bananas,
      ShoppingSuggestion(name: 'Lachs', plannedFor: _dinner),
    ]);

    expect(
      [
        for (final group in groups)
          '${group.label?.name}|${group.shelf?.name}|${_names(group)}',
      ],
      ['plan|null|[Lachs]', 'null|produce|[Bananen]', 'null|chilled|[Skyr]'],
    );
  });

  test('without a plan there is no plan group', () {
    final groups = _groups([_skyr, _bananas]);

    expect([for (final group in groups) group.label], [null, null]);
  });

  test('by name the rest is one group, labeled "more" after a plan group', () {
    final withPlan = _groups([
      _skyr,
      _bananas,
      ShoppingSuggestion(name: 'Lachs', plannedFor: _dinner),
    ], byShelf: false);
    final without = _groups([_skyr, _bananas], byShelf: false);

    expect(
      [
        for (final group in withPlan)
          '${group.label?.name}|${group.shelf?.name}|${_names(group)}',
      ],
      ['plan|null|[Lachs]', 'more|null|[Bananen, Skyr]'],
    );
    expect(
      [for (final group in without) '${group.label?.name}|${_names(group)}'],
      ['null|[Bananen, Skyr]'],
    );
  });

  test('no suggestion gives no group', () {
    expect(_groups(const []), isEmpty);
  });

  test('the household choice moves a suggestion to another shelf', () {
    final groups = groupShoppingSuggestions(
      [_butter],
      byShelf: true,
      choices: const {'butter': ShoppingShelf.frozen},
    );

    expect(groups.single.shelf, ShoppingShelf.frozen);
  });

  test('a suggestion shows as an archived entry, keyed by its key', () {
    final item = shoppingSuggestionAsItem(
      const ShoppingSuggestion(name: 'Milch', brand: 'Farm', isLowStock: true),
    );

    expect(
      item.id,
      shoppingSuggestionKey(
        const ShoppingSuggestion(name: 'Milch', brand: 'Farm'),
      ),
    );
    expect((item.name, item.brand, item.quantity), ('Milch', 'Farm', 1));
    expect(item.isArchived, isTrue);
    expect(item.isOpen, isFalse);
  });

  test('a suggestion keeps the planned meal on its tile', () {
    final item = shoppingSuggestionAsItem(
      ShoppingSuggestion(name: 'Lachs', plannedFor: _dinner),
    );

    expect(item.plannedFor, _dinner);
  });
}
