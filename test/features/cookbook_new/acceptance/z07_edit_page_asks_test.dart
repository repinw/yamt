// Z7 on "Bearbeiten": what a saved Fassung asks the AI, one test per row of
// the table. "Once" means one call of each kind for the whole saving. Z6: a
// failed call still saves the Fassung, with a notice.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';

import 'edit_harness.dart';

typedef _Move = Future<void> Function(EditApp edit);

Future<void> _addStep(EditApp edit, String text) async {
  final field = edit.fieldWith('Nächster Schritt').evaluate().isNotEmpty
      ? edit.fieldWith('Nächster Schritt')
      : edit.fieldWith('Erster Schritt, z. B. Nudeln kochen');
  await edit.tester.enterText(field, text);
  await edit.tester.testTextInput.receiveAction(TextInputAction.done);
  await edit.pump();
}

void main() {
  final idea = pageOriginal();
  final hand = pageOriginal(hasLineValues: false);

  /// (what I did, the recipe, the moves, estimate asked, assignment asked)
  final rows = <(String, PreparedMeal, _Move, int, int)>[
    ('only the portions', idea, (e) => e.setPortions(6), 0, 0),
    (
      'one amount, a saved Rezeptidee',
      idea,
      (e) => e.setAmount(0, '400'),
      0,
      0,
    ),
    ('one amount, typed by hand', hand, (e) => e.setAmount(0, '400'), 1, 0),
    ('a line removed, a saved Rezeptidee', idea, (e) => e.remove(4), 0, 0),
    ('a line removed, typed by hand', hand, (e) => e.remove(4), 1, 0),
    ('a line swapped', idea, (e) => e.swap(1, 'Chinakohl'), 1, 1),
    ('a line added', idea, (e) => e.addLine('50 g Sahne'), 1, 1),
    ('a step added', idea, (e) => _addStep(e, 'Reis garen.'), 0, 1),
    (
      'a swap, an added line, two amounts',
      idea,
      (e) async {
        await e.swap(1, 'Chinakohl');
        await e.addLine('50 g Sahne');
        await e.setAmount(0, '400');
        await e.setAmount(2, '100');
      },
      1,
      1,
    ),
  ];

  for (final (what, recipe, move, estimate, assignment) in rows) {
    testWidgets('Z7: $what: estimate asked $estimate, assignment asked '
        '$assignment', (tester) async {
      final edit = await openEditor(tester, recipes: [recipe]);
      await move(edit);

      await edit.next();
      await edit.tapLabel('Als neue Fassung');

      expect(await edit.stored(), hasLength(1));
      expect(edit.app.estimates.calls, estimate);
      expect(edit.app.assignments.calls, assignment);
    });
  }

  testWidgets('Z7: only the name or nothing: nothing is asked', (tester) async {
    final edit = await openEditor(tester);
    await edit.setName('Kohlpfanne');

    await edit.next();

    expect(edit.app.estimates.calls, 0);
    expect(edit.app.assignments.calls, 0);
  });

  testWidgets('Z7: the other Fassungen and the Original keep their own '
      'estimate and assignment', (tester) async {
    final edit = await openEditor(tester, versions: [haehnchen()]);
    final before = (await edit.stored()).single;

    await edit.swap(1, 'Chinakohl');
    await edit.next();
    await edit.tapLabel('Als neue Fassung');

    final stored = await edit.stored();
    expect(stored.firstWhere((v) => v.id == 'v-haehnchen'), before);
    expect(edit.original.recipeEstimate, idea.recipeEstimate);
    expect(edit.original.recipeAiAssignment, idea.recipeAiAssignment);
  });

  group('without steps (core widgets E57)', () {
    final bare = pageOriginal(stepCount: 0);

    testWidgets('Z7: a line swapped: estimate asked, assignment not', (
      tester,
    ) async {
      final edit = await openEditor(tester, recipes: [bare]);
      await edit.swap(1, 'Chinakohl');

      await edit.next();
      await edit.tapLabel('Als neue Fassung');
      await edit.stored();

      expect(edit.app.estimates.calls, 1);
      expect(edit.app.assignments.calls, 0);
    });

    testWidgets('Z7: the first step added: the assignment is asked', (
      tester,
    ) async {
      final edit = await openEditor(tester, recipes: [bare]);
      await _addStep(edit, 'Nudeln kochen');

      await edit.next();
      await edit.tapLabel('Als neue Fassung');
      await edit.stored();

      expect(edit.app.assignments.calls, 1);
      expect(edit.app.estimates.calls, 0);
    });
  });

  testWidgets('Z7: the last step removed: nothing is asked, the Fassung has '
      'no step assignment', (tester) async {
    final edit = await openEditor(
      tester,
      recipes: [pageOriginal(stepCount: 1)],
    );

    await edit.tapLabel(
      'Entfernen',
      within: find.byKey(key('recipe-editor-step-0')),
    );
    await edit.next();
    await edit.tapLabel('Als neue Fassung');

    final saved = (await edit.stored()).single;
    expect(saved.steps, isEmpty);
    expect(saved.assignment, isNull);
    expect(edit.app.assignments.calls, 0);
  });

  testWidgets('Z6: the AI fails at saving a swapped line: the Fassung is '
      'saved anyway', (tester) async {
    final edit = await openEditor(tester);
    edit.app.estimates.failure = Exception('offline');
    edit.app.assignments.failure = Exception('offline');
    await edit.swap(1, 'Chinakohl');

    await edit.next();
    await edit.tapLabel('Als neue Fassung');
    await tester.runAsync(edit.app.settle);
    await edit.pump();

    final saved = (await edit.stored()).single;
    expect(saved.ingredients[1], contains('Chinakohl'));
    expect(
      txt('Fassung 1', within: find.byKey(key('recipe-version'))),
      findsOneWidget,
    );
    expect(
      txt('Wir konnten die Nährwerte noch nicht schätzen.'),
      findsOneWidget,
    );
  });
}
