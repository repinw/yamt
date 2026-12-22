import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/core/domain/known_item_icons.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/recipe_line_icon.dart';

import '../../../support/prepared_meal_test_data.dart';

const _zwiebel = ItemIcon(name: 'zwiebel', generation: 1);
const _none = ItemIcon(name: null, generation: 1);

PreparedMeal _recipe({
  List<String> lines = const ['1 Zwiebel', '2 EL Olivenöl'],
  Map<String, ItemIcon> icons = const {},
}) =>
    preparedMealTestData(id: 'r')
        .copyWith(recipeIngredients: lines, recipeLineIcons: icons);

void main() {
  group('the key of a line', () {
    test('is its food: another amount keeps the icon of the food', () {
      expect(recipeLineIconKey('2 Zwiebel'), recipeLineIconKey('1 Zwiebel'));
    });

    test('ignores case and spaces at the ends', () {
      expect(recipeLineIconKey(' 1 zwiebel '), recipeLineIconKey('1 Zwiebel'));
    });

    test('is named by recipe in the id of a known icon', () {
      expect(
        recipeLineIconId('r', '1 Zwiebel'),
        endsWith(recipeLineIconKey('1 Zwiebel')),
      );
      expect(recipeLineIconId('r', '1 Zwiebel'), startsWith('r/'));
    });
  });

  group('recipeWithLineIcons', () {
    test('stores the icon of a food that a line still names', () {
      final stored = recipeWithLineIcons(
        _recipe(),
        const ['1 Zwiebel'],
        {recipeLineIconKey('1 Zwiebel'): (name: 'Zwiebel', icon: _zwiebel)},
      );

      expect(stored!.recipeLineIcons[recipeLineIconKey('1 Zwiebel')], _zwiebel);
    });

    test('drops the icon of a food that no line names any more', () {
      final stored = recipeWithLineIcons(
        _recipe(),
        const ['1 Zwiebel'],
        {recipeLineIconKey('Knoblauch'): (name: 'Knoblauch', icon: _zwiebel)},
      );

      expect(stored, isNull);
    });

    test('changes nothing when nothing is new', () {
      final key = recipeLineIconKey('1 Zwiebel');
      final recipe = _recipe(icons: {key: _zwiebel});

      expect(
        recipeWithLineIcons(
          recipe,
          const ['1 Zwiebel'],
          {key: (name: 'Zwiebel', icon: _zwiebel)},
        ),
        isNull,
      );
    });

    test('never replaces a named icon, but replaces "nothing fits"', () {
      final key = recipeLineIconKey('1 Zwiebel');
      const other = ItemIcon(name: 'paprika', generation: 2);

      expect(
        recipeWithLineIcons(
          _recipe(icons: {key: _zwiebel}),
          const ['1 Zwiebel'],
          {key: (name: 'Zwiebel', icon: other)},
        ),
        isNull,
      );
      final replaced = recipeWithLineIcons(
        _recipe(icons: {key: _none}),
        const ['1 Zwiebel'],
        {key: (name: 'Zwiebel', icon: other)},
      );
      expect(replaced!.recipeLineIcons[key], other);
    });

    test('changes nothing else of the recipe', () {
      final recipe = _recipe();
      final stored = recipeWithLineIcons(
        recipe,
        const ['1 Zwiebel'],
        {recipeLineIconKey('1 Zwiebel'): (name: 'Zwiebel', icon: _zwiebel)},
      )!;

      expect(
        stored.copyWith(recipeLineIcons: const {}),
        recipe,
        reason: 'Only the icons differ.',
      );
    });
  });

  group('recipeKnownIcons', () {
    test('reports the named icons of the recipes, not "nothing fits"', () {
      final key = recipeLineIconKey('1 Zwiebel');
      final known = recipeKnownIcons([
        _recipe(icons: {key: _zwiebel, 'knoblauch': _none}),
      ]);

      expect(known, hasLength(1));
      expect(known.single.icon, _zwiebel);
      expect(known.single.itemId, recipeLineIconId('r', '1 Zwiebel'));
    });
  });

  group('shownRecipeLineIcon', () {
    test('shows the stored named icon first', () {
      final known = KnownItemIcons().answered({
        KnownItemIcons.keyOf('Zwiebel'): const ItemIcon(
          name: 'paprika',
          generation: 1,
        ),
      }, 1);

      expect(shownRecipeLineIcon('1 Zwiebel', _zwiebel, known), _zwiebel);
    });

    test('falls back to the household, else the letter (null)', () {
      final known = KnownItemIcons().answered({
        KnownItemIcons.keyOf('Zwiebel'): _zwiebel,
      }, 1);

      expect(shownRecipeLineIcon('1 Zwiebel', null, known), _zwiebel);
      expect(shownRecipeLineIcon('1 Zwiebel', _none, known), _zwiebel);
      expect(shownRecipeLineIcon('1 Kohl', null, known), isNull);
      expect(shownRecipeLineIcon('200 g', null, known), isNull);
    });
  });

  group('the stored form', () {
    test('round-trips recipe_line_icons', () {
      final recipe = _recipe(icons: {'zwiebel': _zwiebel, 'kohl': _none});

      final json = recipe.toJson();
      final back = PreparedMeal.fromJson(json);

      expect(json['recipe_line_icons'], isNotNull);
      expect(back.recipeLineIcons, recipe.recipeLineIcons);
    });

    test('is absent when empty', () {
      expect(_recipe().toJson().containsKey('recipe_line_icons'), isFalse);
    });
  });
}
