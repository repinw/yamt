import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/recipe_ai_assignment.dart';
import 'package:yamt/features/kochmodus/domain/cook_ai_assignment.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_shelf.dart';

import '../../recipes/cook_run_fixtures.dart';
import '../kochmodus_fixtures.dart';

const _lines = ['200 g Nudeln', '1 Zwiebel'];
const _steps = ['Wasser aufsetzen.', 'Alles verrühren.'];

RecipeAiAssignment _assignment({
  List<String> lines = _lines,
  List<String> steps = _steps,
  List<String> symbols = const ['pasta', 'vegetable'],
}) => RecipeAiAssignment(
  key: recipeAssignmentKey(lines, steps),
  lines: [for (final symbol in symbols) RecipeLineSymbol(symbol: symbol)],
  steps: [for (final _ in steps) const RecipeStepAssignment(lines: [])],
);

CookRun _run({List<String> lines = _lines, List<String> steps = _steps}) =>
    buildCookRun(
      steps: steps,
      lines: [
        for (final (index, text) in lines.indexed)
          textLine(cookRecipeLineId(index), text),
      ],
    );

void main() {
  group('cookAssignmentOf', () {
    test('is the assignment while it was made for the lines and steps of the '
        'run', () {
      final assignment = _assignment();

      expect(cookAssignmentOf(_run(), assignment), assignment);
    });

    test('is null without an assignment', () {
      expect(cookAssignmentOf(_run(), null), isNull);
    });

    test('is null when a line text of the run changed (stale key)', () {
      expect(
        cookAssignmentOf(
          _run(lines: ['250 g Nudeln', '1 Zwiebel']),
          _assignment(),
        ),
        isNull,
      );
    });

    test('is null when a step of the run changed', () {
      expect(
        cookAssignmentOf(
          _run(steps: const ['Anders.', 'Alles']),
          _assignment(),
        ),
        isNull,
      );
    });

    test('is null when the run lacks a line the assignment has a symbol '
        'for', () {
      expect(
        cookAssignmentOf(_run(lines: _lines.sublist(0, 1)), _assignment()),
        isNull,
      );
    });

    test('is null when the run has more recipe lines than the assignment '
        'has symbols for: the symbols would sit on the wrong lines', () {
      final run = _run(lines: [..._lines, '1 Dose Mais']);

      expect(cookAssignmentOf(run, _assignment()), isNull);
      expect(
        cookLineSymbol(cookAssignmentOf(run, _assignment()), 'line-2'),
        ShoppingItemIcon.other,
      );
    });

    test('ignores lines that are no recipe lines', () {
      final run = buildCookRun(
        steps: _steps,
        lines: [
          for (final (index, text) in _lines.indexed)
            textLine(cookRecipeLineId(index), text),
          textLine('added-1', '1 Dose Mais', origin: CookLineOrigin.added),
        ],
      );

      expect(cookAssignmentOf(run, _assignment()), _assignment());
    });
  });

  group('cookLineSymbol', () {
    test('is the symbol of the recipe line the id names', () {
      final assignment = _assignment();

      expect(cookLineSymbol(assignment, 'line-0'), ShoppingItemIcon.pasta);
      expect(cookLineSymbol(assignment, 'line-1'), ShoppingItemIcon.vegetable);
    });

    test('is the general symbol without an assignment', () {
      expect(cookLineSymbol(null, 'line-0'), ShoppingItemIcon.other);
    });

    test('is the general symbol for a line that is no recipe line', () {
      expect(cookLineSymbol(_assignment(), 'added-1'), ShoppingItemIcon.other);
      expect(cookLineSymbol(_assignment(), 'line-x'), ShoppingItemIcon.other);
    });

    test('is the general symbol for an index past the assignment', () {
      expect(cookLineSymbol(_assignment(), 'line-2'), ShoppingItemIcon.other);
    });
  });

  group('cookRecipeLineIndex', () {
    test('reads the index of a recipe line id', () {
      expect(cookRecipeLineIndex(cookRecipeLineId(3)), 3);
      expect(cookRecipeLineIndex('line-0'), 0);
    });

    test('is null for any other id', () {
      expect(cookRecipeLineIndex('added-3'), isNull);
      expect(cookRecipeLineIndex('line-'), isNull);
      expect(cookRecipeLineIndex('line-a'), isNull);
    });
  });
}
