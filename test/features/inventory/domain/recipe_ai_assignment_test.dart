import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/recipe_ai_assignment.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_shelf.dart';

/// The symbol names the server's template knows, from the build plan.
const _serverSymbols = [
  'fruit',
  'vegetable',
  'herb',
  'bread',
  'pastry',
  'cake',
  'meat',
  'fish',
  'milk',
  'egg',
  'dairy',
  'frozen',
  'iceCream',
  'pizza',
  'pasta',
  'grain',
  'can',
  'spice',
  'coffee',
  'tea',
  'water',
  'juice',
  'beer',
  'wine',
  'sweets',
  'snack',
  'care',
  'medicine',
  'baby',
  'cleaning',
  'laundry',
  'pet',
  'flower',
  'other',
];

const _lines = ['1 Zwiebel', '200 g Mehl'];
const _steps = ['Die Zwiebel schneiden.', 'Alles mischen.'];

RecipeAiAssignment _assignment({
  List<String> lines = _lines,
  List<String> steps = _steps,
  List<String> symbols = const ['vegetable', 'grain'],
}) => RecipeAiAssignment(
  key: recipeAssignmentKey(lines, steps),
  lines: [for (final symbol in symbols) RecipeLineSymbol(symbol: symbol)],
  steps: const [
    RecipeStepAssignment(lines: [RecipeStepLine(line: 0, mention: 'Zwiebel')]),
    RecipeStepAssignment(
      lines: [
        RecipeStepLine(line: 0, mention: ''),
        RecipeStepLine(line: 1, mention: ''),
      ],
    ),
  ],
);

PreparedMeal _recipe({RecipeAiAssignment? assignment}) => PreparedMeal(
  id: 'r',
  name: 'Brot',
  totalPortions: 2,
  remainingPortions: 2,
  totalKcal: 0,
  totalProtein: 0,
  totalCarbs: 0,
  totalFat: 0,
  createdAt: DateTime.utc(2026, 11),
  updatedAt: DateTime.utc(2026, 11),
  components: const [],
  recipeIngredients: _lines,
  recipeInstructions: _steps,
  recipeAiAssignment: assignment,
);

void main() {
  group('RecipeAiAssignment', () {
    test('survives a JSON round trip', () {
      final assignment = _assignment();

      final back = RecipeAiAssignment.fromJson(assignment.toJson());

      expect(back, assignment);
      expect(back.hashCode, assignment.hashCode);
    });

    test('writes the plan shape', () {
      expect(_assignment().toJson(), {
        'key': recipeAssignmentKey(_lines, _steps),
        'lines': [
          {'symbol': 'vegetable'},
          {'symbol': 'grain'},
        ],
        'steps': [
          {
            'lines': [
              {'line': 0, 'mention': 'Zwiebel'},
            ],
          },
          {
            'lines': [
              {'line': 0, 'mention': ''},
              {'line': 1, 'mention': ''},
            ],
          },
        ],
      });
    });

    test('ignores keys it does not know', () {
      final json = _assignment().toJson()..['future'] = 1;

      expect(RecipeAiAssignment.fromJson(json), _assignment());
    });

    test('a recipe survives a round trip with its assignment', () {
      final recipe = _recipe(assignment: _assignment());

      final back = PreparedMeal.fromJson(recipe.toJson());

      expect(back.recipeAiAssignment, _assignment());
    });

    test('an old document without the key reads as no assignment, and a '
        'recipe without one writes no key', () {
      final json = _recipe(assignment: _assignment()).toJson()
        ..remove('recipe_ai_assignment');

      expect(PreparedMeal.fromJson(json).recipeAiAssignment, isNull);
      expect(_recipe().toJson().containsKey('recipe_ai_assignment'), isFalse);
    });

    test('copyWith keeps the assignment and can set it', () {
      final recipe = _recipe(assignment: _assignment());

      expect(recipe.copyWith(name: 'Brötchen').recipeAiAssignment, isNotNull);
      expect(_recipe().copyWith(recipeAiAssignment: _assignment()), recipe);
    });

    group('isFor', () {
      test('is true for the lines and steps it was made from', () {
        expect(_assignment().isFor(_lines, _steps), isTrue);
      });

      test('is false when a line, a step, or their order changed', () {
        final assignment = _assignment();

        expect(assignment.isFor(['2 Zwiebeln', '200 g Mehl'], _steps), isFalse);
        expect(
          assignment.isFor(_lines, ['Die Zwiebel hacken.', _steps[1]]),
          isFalse,
        );
        expect(assignment.isFor(_lines.reversed.toList(), _steps), isFalse);
        expect(assignment.isFor(_lines, [..._steps, 'Backen.']), isFalse);
      });

      test('does not mix a line into a step', () {
        expect(
          recipeAssignmentKey(['a', 'b'], const []),
          isNot(recipeAssignmentKey(['a'], ['b'])),
        );
      });
    });

    group('symbolOf', () {
      test('gives the symbol of the line', () {
        final assignment = _assignment();

        expect(assignment.symbolOf(0), ShoppingItemIcon.vegetable);
        expect(assignment.symbolOf(1), ShoppingItemIcon.grain);
      });

      test('falls back to other for a name that is no symbol', () {
        final assignment = _assignment(symbols: ['spaceship', '']);

        expect(assignment.symbolOf(0), ShoppingItemIcon.other);
        expect(assignment.symbolOf(1), ShoppingItemIcon.other);
      });
    });

    test('linesOfStep gives the lines of that step', () {
      final assignment = _assignment();

      expect(assignment.linesOfStep(0), [
        const RecipeStepLine(line: 0, mention: 'Zwiebel'),
      ]);
      expect(assignment.linesOfStep(1), hasLength(2));
    });

    test('the symbol names of the server template are exactly the '
        'ShoppingItemIcon values', () {
      expect(_serverSymbols, hasLength(34));
      expect(
        ShoppingItemIcon.values.map((icon) => icon.name).toList(),
        _serverSymbols,
      );
    });
  });
}
