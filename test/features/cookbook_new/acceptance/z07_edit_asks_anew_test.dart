// Z7: after an edit the AI assigns anew only when lines or steps changed (one
// test per row of the table).
//
// Red because the types of the AI assignment do not exist yet: this file
// does not compile until the builder adds the plan's names (allowed for Z
// files). Once they exist, the "yes" rows are red for behaviour (no new
// assignment) and the "no" rows guard against asking needlessly.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'assignment_harness.dart';

const _lines = ['200 g Nudeln', '1 Dose Mais'];
const _steps = ['Nudeln kochen'];

/// The AI's answer when it is asked anew: the first step uses line 0. (The
/// AI no longer gives symbols; the `symbols` here are only what the type
/// still takes.)
Map<String, Object?> Function(Map<String, Object?>) get _newAnswer =>
    (inputs) => {
      'lines': [
        for (final _ in inputs['lines']! as List) {'symbol': 'fish'},
      ],
      'steps': [
        for (final (i, _) in (inputs['steps']! as List).indexed)
          {
            'lines': [
              if (i == 0) {'line': 0, 'mention': 'Nudeln'},
            ],
          },
      ],
    };

/// Puts [oldText] (a line or a step on the edit page) into [newText].
Future<void> _editText(
  WidgetTester tester,
  CookbookAcceptance app,
  String oldText,
  String newText,
) async {
  var field = find.widgetWithText(TextField, oldText);
  if (field.evaluate().isEmpty) {
    await tester.tap(find.text(oldText));
    await app.settle(tester);
    field = find.widgetWithText(TextField, oldText);
  }
  expect(field, findsOneWidget, reason: 'A field holding "$oldText".');
  await tester.enterText(field, newText);
  await tester.pump();
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await app.settle(tester);
}

void main() {
  late AssignmentAcceptance z;
  late CookbookAcceptance app;

  Future<void> openEdit(WidgetTester tester) async {
    z = await AssignmentAcceptance.open(
      recipes: [
        savedRecipe(
          steps: _steps,
          assignment: assignmentOf(
            _lines,
            _steps,
            // The stored step uses line 1; the answer of an asking anew
            // (_newAnswer) uses line 0, so the two tell apart.
            stepLines: [
              [(1, 'Mais')],
            ],
          ),
        ),
      ],
    );
    app = z.app;
    await app.start(tester);
    expect(z.ai.calls, 0);
    await openEditPage(tester, app, 'recipe-1');
    expect(find.text('Wie heißt dein Gericht?'), findsOneWidget);
  }

  Future<void> save(WidgetTester tester) async {
    await app.tapText(tester, 'Rezept speichern');
  }

  void expectNotAsked() {
    expect(z.ai.calls, 0, reason: 'The AI is not asked anew.');
    final assignment = z.assignment('recipe-1');
    expect(assignment, isNotNull);
    expect(assignment!.linesOfStep(0).map((use) => use.line), [
      1,
    ], reason: 'It keeps the step assignment it had.');
  }

  void expectAskedAnew({
    required List<String> lines,
    required List<String> steps,
  }) {
    expect(z.ai.calls, 1, reason: 'The AI is asked anew.');
    final recipe = z.recipe('recipe-1');
    expect(recipe.recipeIngredients, lines);
    expect(recipe.recipeInstructions, steps);
    final assignment = recipe.recipeAiAssignment;
    expect(assignment, isNotNull);
    expect(
      assignment!.isFor(lines, steps),
      isTrue,
      reason: 'The new assignment belongs to the new lines and steps.',
    );
    if (steps.isNotEmpty) {
      expect(assignment.linesOfStep(0).map((use) => use.line), [
        0,
      ], reason: 'The recipe shows the new step assignment.');
    }
  }

  testWidgets('Z7: only the name: the AI is not asked', (tester) async {
    await openEdit(tester);
    await tester.enterText(
      find.widgetWithText(TextField, 'Nudelsalat'),
      'Nudelsalat mit Mais',
    );
    await tester.pump();

    await save(tester);

    expect(z.recipe('recipe-1').name, 'Nudelsalat mit Mais');
    expectNotAsked();
  });

  testWidgets('Z7: only the portions: the AI is not asked', (tester) async {
    await openEdit(tester);
    await app.tapLabel(tester, 'Mehr');

    await save(tester);

    expect(z.recipe('recipe-1').totalPortions, 3);
    expectNotAsked();
  });

  testWidgets('Z7: only the photo: the AI is not asked', (tester) async {
    await openEdit(tester);
    await app.tapLabel(tester, 'Foto');
    await app.tapText(tester, 'Bild hinzufügen');

    await save(tester);

    expect(z.recipe('recipe-1').imageAssetId, isNotNull);
    expectNotAsked();
  });

  testWidgets('Z7: nothing changed: the AI is not asked', (tester) async {
    await openEdit(tester);

    await save(tester);

    expectNotAsked();
  });

  testWidgets('Z7: one line text changed: the AI is asked anew', (
    tester,
  ) async {
    await openEdit(tester);
    z.ai.answer = _newAnswer;
    await _editText(tester, app, '1 Dose Mais', '2 Dosen Mais');

    await save(tester);

    expectAskedAnew(lines: ['200 g Nudeln', '2 Dosen Mais'], steps: _steps);
  });

  testWidgets('Z7: a line added: the AI is asked anew', (tester) async {
    await openEdit(tester);
    z.ai.answer = _newAnswer;
    await app.typeInto(tester, 'Nächste Zutat, z. B. 1 Zwiebel', '1 Zwiebel');
    await app.tapLabel(tester, 'Zutat hinzufügen');

    await save(tester);

    expectAskedAnew(lines: [..._lines, '1 Zwiebel'], steps: _steps);
  });

  testWidgets('Z7: a line removed: the AI is asked anew', (tester) async {
    await openEdit(tester);
    z.ai.answer = _newAnswer;
    // The first "Entfernen" on the page belongs to the first line.
    await tester.tap(labelled('Entfernen').first);
    await app.settle(tester);

    await save(tester);

    expectAskedAnew(lines: ['1 Dose Mais'], steps: _steps);
  });

  testWidgets('Z7: a step text changed: the AI is asked anew', (tester) async {
    await openEdit(tester);
    z.ai.answer = _newAnswer;
    await _editText(tester, app, 'Nudeln kochen', 'Nudeln 10 Minuten kochen');

    await save(tester);

    expectAskedAnew(lines: _lines, steps: ['Nudeln 10 Minuten kochen']);
  });

  testWidgets('Z7: a step added: the AI is asked anew', (tester) async {
    await openEdit(tester);
    z.ai.answer = _newAnswer;
    final step = emptyFieldBelow(tester, 'Wie machst du es?');
    await tester.enterText(step, 'Alles verrühren');
    await tester.pump();
    await app.tapLabel(tester, 'Schritt hinzufügen');

    await save(tester);

    expectAskedAnew(lines: _lines, steps: [..._steps, 'Alles verrühren']);
  });

  testWidgets('Z7: the last step removed: the AI is not asked, no step '
      'assignment is left', (tester) async {
    await openEdit(tester);
    z.ai.answer = _newAnswer;
    // The step is the lowest row with a remove button on the page.
    final removes = labelled('Entfernen').evaluate().toList()
      ..sort((a, b) {
        double top(Element e) =>
            tester.getTopLeft(find.byElementPredicate((x) => x == e)).dy;
        return top(a).compareTo(top(b));
      });
    await tester.tap(find.byElementPredicate((e) => e == removes.last));
    await app.settle(tester);

    await save(tester);

    final recipe = z.recipe('recipe-1');
    expect(recipe.recipeInstructions, isEmpty);
    expect(z.ai.calls, 0, reason: 'A recipe without steps is not asked.');
    expect(
      recipe.recipeAiAssignment,
      isNull,
      reason: 'No step assignment is left.',
    );
  });

  testWidgets('Z7: a first step added to a recipe without steps: the AI is '
      'asked', (tester) async {
    z = await AssignmentAcceptance.open(recipes: [savedRecipe()]);
    app = z.app;
    await app.start(tester);
    expect(z.ai.calls, 0);
    await openEditPage(tester, app, 'recipe-1');
    z.ai.answer = _newAnswer;
    final step = emptyFieldBelow(tester, 'Wie machst du es?');
    await tester.enterText(step, 'Nudeln kochen');
    await tester.pump();
    await app.tapLabel(tester, 'Schritt hinzufügen');

    await save(tester);

    expectAskedAnew(lines: _lines, steps: ['Nudeln kochen']);
  });

  testWidgets('Z7: a line changed in a recipe without steps: the AI is not '
      'asked', (tester) async {
    z = await AssignmentAcceptance.open(recipes: [savedRecipe()]);
    app = z.app;
    await app.start(tester);
    await openEditPage(tester, app, 'recipe-1');
    await _editText(tester, app, '1 Dose Mais', '2 Dosen Mais');

    await save(tester);

    expect(z.recipe('recipe-1').recipeIngredients, [
      '200 g Nudeln',
      '2 Dosen Mais',
    ]);
    expect(z.ai.calls, 0);
  });

  testWidgets('Z7: the name and one line changed: the AI is asked anew', (
    tester,
  ) async {
    await openEdit(tester);
    z.ai.answer = _newAnswer;
    await tester.enterText(
      find.widgetWithText(TextField, 'Nudelsalat'),
      'Nudelsalat mit Mais',
    );
    await tester.pump();
    await _editText(tester, app, '1 Dose Mais', '2 Dosen Mais');

    await save(tester);

    expect(z.recipe('recipe-1').name, 'Nudelsalat mit Mais');
    expectAskedAnew(lines: ['200 g Nudeln', '2 Dosen Mais'], steps: _steps);
  });
}
