import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/features/cookbook_new/domain/cookbook_recipe_order.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

import '../../../support/prepared_meal_test_data.dart';

PreparedMeal _recipe(
  String id,
  String name, {
  DateTime? added,
  bool pinned = false,
  List<String> lines = const ['200 g Nudeln'],
}) {
  final meal = preparedMealTestData(id: id, name: name).copyWith(
    recipeIngredients: lines,
    createdAt: added ?? DateTime.utc(2026, 11, 1, 12),
    pinned: pinned,
  );
  return meal;
}

RecipeLastCook _cooked(
  String id,
  DateTime at, {
  double? kcal,
  double? protein,
}) => RecipeLastCook(
  recipeId: id,
  versionId: null,
  cookedAt: at,
  cookingId: 'c-$id',
  runPortions: 1,
  meals: [RecipeLastCookMeal(mealId: 'm-$id', portions: 1, inPieces: false)],
  total: NutritionFacts(kcal: kcal, protein: protein),
  lines: const [],
);

List<String> _ids(
  List<PreparedMeal> templates,
  CookbookSortOrder order, {
  Map<String, RecipeLastCook> lastCooks = const {},
}) => [
  for (final recipe in orderedCookbookRecipes(
    templates: templates,
    lastCooks: lastCooks,
    order: order,
  ))
    recipe.meal.id,
];

void main() {
  group('newest first', () {
    test('goes by the day, across September, December and a year', () {
      final templates = [
        _recipe('sep', 'B', added: DateTime.utc(2026, 9, 15, 12)),
        _recipe('old', 'A', added: DateTime.utc(2025, 12, 20, 12)),
        _recipe('dec', 'C', added: DateTime.utc(2026, 12, 1, 12)),
      ];
      expect(_ids(templates, CookbookSortOrder.newest), ['dec', 'sep', 'old']);
    });

    test('one day, any time of it: by name', () {
      final templates = [
        _recipe('b', 'Bravo', added: DateTime.utc(2026, 12, 1, 12)),
        _recipe('a', 'Alpha', added: DateTime.utc(2026, 12, 1, 12, 30)),
      ];
      expect(_ids(templates, CookbookSortOrder.newest), ['a', 'b']);
    });
  });

  group('name', () {
    test('"ß" counts as "ss", "Ä" as "A"', () {
      final templates = [
        _recipe('u', 'Strauss'),
        _recipe('e', 'Strasse'),
        _recipe('b', 'Straßb'),
        _recipe('br', 'Brot'),
        _recipe('ae', 'Äpfel'),
      ];
      expect(_ids(templates, CookbookSortOrder.name), [
        'ae',
        'br',
        'b',
        'e',
        'u',
      ]);
    });
  });

  group('last cooked', () {
    test('cooked ones first by day, never cooked ones below, newest first', () {
      final templates = [
        _recipe('never-old', 'A', added: DateTime.utc(2026, 1, 1, 12)),
        _recipe('never-new', 'B', added: DateTime.utc(2026, 10, 1, 12)),
        _recipe('cooked-early', 'C'),
        _recipe('cooked-late', 'D'),
      ];
      final lastCooks = {
        'cooked-early': _cooked('cooked-early', DateTime.utc(2026, 12, 5)),
        'cooked-late': _cooked('cooked-late', DateTime.utc(2026, 12, 20)),
      };
      expect(
        _ids(templates, CookbookSortOrder.lastCooked, lastCooks: lastCooks),
        ['cooked-late', 'cooked-early', 'never-new', 'never-old'],
      );
    });

    test('without any last cooking every recipe counts as never cooked', () {
      final templates = [
        _recipe('old', 'A', added: DateTime.utc(2026, 1, 1, 12)),
        _recipe('new', 'B', added: DateTime.utc(2026, 10, 1, 12)),
      ];
      expect(_ids(templates, CookbookSortOrder.lastCooked), ['new', 'old']);
    });
  });

  group('fewest kcal', () {
    test('recipes without kcal come last, equal kcal go by name', () {
      final templates = [
        _recipe('none', 'Aaa'),
        _recipe('high', 'Bbb'),
        _recipe('low-z', 'Zzz'),
        _recipe('low-a', 'Ccc'),
      ];
      final lastCooks = {
        'high': _cooked('high', DateTime.utc(2026, 12, 5), kcal: 600),
        'low-z': _cooked('low-z', DateTime.utc(2026, 12, 5), kcal: 200.4),
        'low-a': _cooked('low-a', DateTime.utc(2026, 12, 5), kcal: 199.6),
      };
      expect(
        _ids(templates, CookbookSortOrder.fewestKcal, lastCooks: lastCooks),
        ['low-a', 'low-z', 'high', 'none'],
      );
    });
  });

  group('favourites', () {
    for (final order in CookbookSortOrder.values) {
      test(
        'a favourite stands in its place of "${order.name}", not on top',
        () {
          final templates = [
            _recipe('free', 'Aaa', added: DateTime.utc(2026, 12, 20, 12)),
            _recipe('fav-z', 'Zzz', pinned: true),
            _recipe('fav-b', 'Bbb', pinned: true),
          ];
          final lastCooks = {
            'free': _cooked('free', DateTime.utc(2026, 12, 22), kcal: 10),
            'fav-z': _cooked('fav-z', DateTime.utc(2026, 12, 5), kcal: 900),
            'fav-b': _cooked('fav-b', DateTime.utc(2026, 12, 6), kcal: 800),
          };
          final expected = switch (order) {
            // Cooked last first: free (22.12.), fav-b (6.12.), fav-z (5.12.).
            CookbookSortOrder.lastCooked => ['free', 'fav-b', 'fav-z'],
            // The day it came in: free 20.12., the others 1.11. (by name).
            CookbookSortOrder.newest => ['free', 'fav-b', 'fav-z'],
            CookbookSortOrder.name => ['free', 'fav-b', 'fav-z'],
            // Fewest kcal first: free 10, fav-b 800, fav-z 900.
            CookbookSortOrder.fewestKcal => ['free', 'fav-b', 'fav-z'],
          };
          expect(_ids(templates, order, lastCooks: lastCooks), expected);
        },
      );
    }

    test('a favourite that sorts last stands last', () {
      final templates = [
        _recipe('fav', 'Zzz', pinned: true),
        _recipe('a', 'Aaa'),
        _recipe('b', 'Bbb'),
      ];
      expect(_ids(templates, CookbookSortOrder.name), ['a', 'b', 'fav']);
    });
  });

  group('values', () {
    test('no last cooking and no estimate: no values, not estimated', () {
      final recipe = orderedCookbookRecipes(
        templates: [_recipe('r', 'R')],
        lastCooks: const {},
        order: CookbookSortOrder.name,
      ).single;
      expect(recipe.portionValues, isNull);
      expect(recipe.isEstimated, isFalse);
    });

    test('a last cooking gives the values and no guess', () {
      final recipe = orderedCookbookRecipes(
        templates: [_recipe('r', 'R')],
        lastCooks: {'r': _cooked('r', DateTime.utc(2026, 12, 5), kcal: 351)},
        order: CookbookSortOrder.name,
      ).single;
      expect(recipe.portionValues?.kcal, 351);
      expect(recipe.isEstimated, isFalse);
    });
  });

  // B28 "Zuletzt gekocht". What each cooking path writes (LK1 "Frei kochen"
  // with "Ins Kochbuch", the "Gekocht" page, discarded run, "Anders teilen",
  // discarded meal LK8, LK5 refusal, LK7 unreadable) is proven by the LK
  // tests of test/features/recipes/last_cook; here the row is built from
  // what those leave: a recipe with a last cooking, or without one.
  group('B28 recentlyCookedRecipes', () {
    List<String> recent(Map<String, RecipeLastCook> cooks, int recipes) => [
      for (final recipe in recentlyCookedRecipes([
        for (var i = 1; i <= recipes; i++)
          CookbookRecipe(
            meal: _recipe('r$i', 'Rezept ${i.toString().padLeft(2, '0')}'),
            lastCook: cooks['r$i'],
          ),
      ]))
        recipe.meal.id,
    ];

    test('holds the ten cooked last, newest first', () {
      final cooks = {
        for (var i = 1; i <= 12; i++)
          'r$i': _cooked('r$i', DateTime.utc(2026, 12, i, 12)),
      };
      expect(recent(cooks, 12), [for (var i = 12; i >= 3; i--) 'r$i']);
    });

    test('a recipe without a readable or recorded last cooking is left '
        'out', () {
      final cooks = {'r2': _cooked('r2', DateTime.utc(2026, 12, 2))};
      expect(recent(cooks, 3), ['r2']);
    });

    test('nothing cooked: empty', () {
      expect(recent(const {}, 3), isEmpty);
    });

    test('the same minute: by name', () {
      final at = DateTime.utc(2026, 12, 22, 18, 40);
      expect(recent({'r1': _cooked('r1', at), 'r2': _cooked('r2', at)}, 2), [
        'r1',
        'r2',
      ]);
    });

    test('the cooking decides, not the day a recipe was added', () {
      final cooks = {
        'r1': _cooked('r1', DateTime.utc(2026, 12, 3)),
        'r2': _cooked('r2', DateTime.utc(2026, 12, 9)),
      };
      expect(recent(cooks, 2), ['r2', 'r1']);
    });
  });

  test('a template without recipe lines is no recipe', () {
    expect(
      _ids([_recipe('vorlage', 'V', lines: const [])], CookbookSortOrder.name),
      isEmpty,
    );
  });
}
