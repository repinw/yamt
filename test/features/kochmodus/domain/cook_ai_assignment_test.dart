import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/recipe_ai_assignment.dart';
import 'package:yamt/features/kochmodus/domain/cook_ai_assignment.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';

import '../../recipes/cook_run_fixtures.dart';
import '../kochmodus_fixtures.dart';

const _lines = ['200 g Nudeln', '1 Zwiebel'];
const _steps = ['Wasser aufsetzen.', 'Alles verrühren.'];

RecipeAiAssignment _assignment({
  List<String> lines = _lines,
  List<String> steps = _steps,
}) => RecipeAiAssignment(
  key: recipeAssignmentKey(lines, steps),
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

    test('is null when the run lacks a line of the assignment', () {
      expect(
        cookAssignmentOf(_run(lines: _lines.sublist(0, 1)), _assignment()),
        isNull,
      );
    });

    test('is null when the run has more recipe lines than the assignment '
        'was made for', () {
      final run = _run(lines: [..._lines, '1 Dose Mais']);

      expect(cookAssignmentOf(run, _assignment()), isNull);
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
}
