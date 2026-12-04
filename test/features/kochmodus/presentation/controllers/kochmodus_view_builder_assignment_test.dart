import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/recipe_ai_assignment.dart';
import 'package:yamt/features/kochmodus/application/cook_ai_assignment.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_view_builder.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_view.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_shelf.dart';

import '../../../recipes/cook_run_fixtures.dart';
import '../../kochmodus_fixtures.dart';

const _lines = ['200 g Nudeln', '1 Zwiebel', '2 EL Mayonnaise'];
const _steps = ['Wasser aufsetzen.', 'Zwiebel und Mayonnaise mischen.'];

RecipeAiAssignment _assignment({
  List<String> lines = _lines,
  List<String> steps = _steps,
}) => RecipeAiAssignment(
  key: recipeAssignmentKey(lines, steps),
  lines: const [
    RecipeLineSymbol(symbol: 'pasta'),
    RecipeLineSymbol(symbol: 'vegetable'),
    RecipeLineSymbol(symbol: 'spice'),
  ],
  steps: const [
    RecipeStepAssignment(lines: []),
    RecipeStepAssignment(
      lines: [
        RecipeStepLine(line: 2, mention: 'Mayonnaise'),
        RecipeStepLine(line: 1, mention: 'Zwiebel'),
      ],
    ),
  ],
);

CookRun _run({List<String> lines = _lines, List<String> steps = _steps}) =>
    buildCookRun(
      step: CookRunStep.cook,
      pots: CookPotsChosen(pots: const [cookPotA], inCans: false),
      steps: steps,
      lines: [
        for (final (index, text) in lines.indexed)
          textLine(cookRecipeLineId(index), text),
      ],
    ).useGuide(on: true);

KochmodusView _view(CookRun run, {RecipeAiAssignment? assignment}) =>
    buildKochmodusView(
      run: run,
      saved: true,
      ended: false,
      busy: false,
      reopened: false,
      finished: null,
      tab: null,
      items: const [],
      otherReservations: const {},
      utensils: const [],
      parser: const TemplateIngredientParser(),
      assignment: assignment,
    );

void main() {
  group('the symbols of the lines', () {
    test('come from a usable assignment', () {
      final view = _view(_run(), assignment: _assignment());

      expect(view.lines.map((line) => line.symbol), [
        ShoppingItemIcon.pasta,
        ShoppingItemIcon.vegetable,
        ShoppingItemIcon.spice,
      ]);
    });

    test('are the general symbol without an assignment', () {
      final view = _view(_run());

      expect(
        view.lines.map((line) => line.symbol),
        everyElement(ShoppingItemIcon.other),
      );
    });

    test('are the general symbol when the run holds other lines than the '
        'assignment was made for', () {
      final run = _run(lines: ['250 g Nudeln', _lines[1], _lines[2]]);

      final view = _view(run, assignment: _assignment());

      expect(
        view.lines.map((line) => line.symbol),
        everyElement(ShoppingItemIcon.other),
      );
    });

    test('a line that is no recipe line has the general symbol', () {
      final run = _run().addLine(textLine('added-1', '1 Dose Mais'));

      final view = _view(run, assignment: _assignment());

      expect(
        view.lines.firstWhere((line) => line.id == 'added-1').symbol,
        ShoppingItemIcon.other,
      );
    });
  });

  group('the lines of a guide step', () {
    test('are those the assignment gives it, in its order, with the words '
        'that name them', () {
      final view = _view(_run(), assignment: _assignment());

      expect(view.guide[0].uses, isEmpty);
      expect(
        [for (final use in view.guide[1].uses) (use.line.id, use.mention)],
        [('line-2', 'Mayonnaise'), ('line-1', 'Zwiebel')],
      );
    });

    test('are none without an assignment', () {
      final view = _view(_run());

      expect(view.guide.expand((step) => step.uses), isEmpty);
    });

    test('are none when the assignment is stale', () {
      final view = _view(
        _run(steps: const ['Wasser aufsetzen.', 'Anders mischen.']),
        assignment: _assignment(),
      );

      expect(view.guide.expand((step) => step.uses), isEmpty);
    });

    test('leave out a line the run no longer has', () {
      final run = _run().removeLine('line-1');

      final view = _view(run, assignment: _assignment());

      // The assignment no longer fits the run's lines: no step names one.
      expect(view.guide.expand((step) => step.uses), isEmpty);
    });
  });
}
