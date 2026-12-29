// E1, E2: "Bearbeiten" of a saved recipe is one page with visible fields, the
// lines as rows with amount, "Austauschen", and "Entfernen", and one button
// "Weiter". Board 2 of #1028 replaces the page of 2026-12-04.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/cookbook_new/presentation/recipe_editor_page.dart';

import 'edit_harness.dart';

void main() {
  testWidgets('E1: one page, "Bearbeiten" in the title, a close button, no '
      '"1 von 3"', (tester) async {
    final edit = await openEditor(tester);

    expect(edit.open, findsOneWidget);
    expect(txt('Bearbeiten'), findsWidgets);
    expect(txtHas('von 3'), findsNothing);
  });

  testWidgets('E1: from top to bottom: name, the line about every Fassung, '
      'Portionen, rows, "Zutat hinzufügen", steps, "Weiter"', (tester) async {
    final edit = await openEditor(tester);

    final name = find.byKey(key('recipe-editor-name'));
    expect(name, findsOneWidget);
    expect(find.text('Hack-Spitzkohl-Pfanne mit Reis'), findsWidgets);
    final order = <(String, Finder)>[
      ('name', name),
      ('the line', txt('Name und Foto gelten für alle Fassungen.')),
      ('Portionen', txt('Portionen')),
      ('first row', edit.row(0)),
      ('last row', edit.row(4)),
      ('Zutat hinzufügen', find.byKey(key('recipe-editor-add-line'))),
      ('Wie machst du es?', txt('Wie machst du es?')),
      ('step', find.byKey(key('recipe-editor-step-0'))),
      ('Weiter', find.text('Weiter')),
    ];
    var previous = -1.0;
    for (final (what, finder) in order) {
      final y = topOf(tester, finder, what: what);
      expect(y, greaterThan(previous), reason: '"$what" is out of order.');
      previous = y;
    }
    expect(txt('wenn du magst'), findsOneWidget);
    expect(
      txt('Original für 4', within: find.byKey(key('recipe-editor-portions'))),
      findsOneWidget,
    );
  });

  testWidgets('E1: a row shows its amount button, its food, "Austauschen" '
      'and "Entfernen"', (tester) async {
    final edit = await openEditor(tester);

    expect(edit.rowCount, 5);
    for (final (index, amount, food) in [
      (0, '500 g', 'Rinderhack'),
      (1, '800 g', 'Spitzkohl'),
      (2, '200 g', 'Möhren'),
    ]) {
      final row = edit.row(index);
      expect(
        txt(amount, within: find.byKey(key('ingredient_amount_edit-$index'))),
        findsOneWidget,
      );
      expect(txtHas(food, within: row), findsOneWidget);
      for (final label in ['Austauschen', 'Entfernen']) {
        final inside = find.descendant(
          of: row,
          matching: find.byTooltip(label),
        );
        final byText = txt(label, within: row);
        expect(
          inside.evaluate().isNotEmpty || byText.evaluate().isNotEmpty,
          isTrue,
          reason: 'Row $index lacks "$label".',
        );
      }
    }
  });

  testWidgets('E1: "Rezept speichern", "Scannen", and "Einfügen" are not on '
      'the page', (tester) async {
    await openEditor(tester);

    expect(find.text('Rezept speichern'), findsNothing);
    expect(find.text('Scannen'), findsNothing);
    expect(find.text('Einfügen'), findsNothing);
  });

  testWidgets('E1: the page starts with the lines and steps of the Fassung '
      'chosen on the recipe page, not of the Original', (tester) async {
    final edit = await openEditor(
      tester,
      versions: [haehnchen()],
      choose: 'v-haehnchen',
    );

    expect(edit.rowCount, 4);
    expect(edit.rowText(0), contains('Hähnchenhack'));
    expect(edit.rowText(0), contains('statt Rinderhack'));
    for (var i = 0; i < edit.rowCount; i++) {
      expect(edit.rowText(i), isNot(contains('Kümmel')));
    }
  });

  testWidgets('E1: leaving the page with a change asks first', (tester) async {
    final edit = await openEditor(tester);
    await edit.setAmount(0, '400');

    await tester.tap(find.byKey(RecipeEditorPage.closeKey));
    await edit.pump();

    expect(edit.open, findsOneWidget);
    expect(find.byType(Dialog), findsOneWidget);
  });

  testWidgets('E2: the name field and the step field take text at once; the '
      'ingredient field comes with the row "Zutat hinzufügen"', (tester) async {
    final edit = await openEditor(tester);

    final step = edit.fieldWith('Nächster Schritt');
    expect(step, findsOneWidget);
    expect(tester.widget<TextField>(step).readOnly, isFalse);
    await tester.enterText(step, 'Reis garen.');
    expect(find.text('Reis garen.'), findsOneWidget);

    await edit.setName('Kohlpfanne');
    expect(find.text('Kohlpfanne'), findsWidgets);

    expect(
      edit.fieldWith('Nächste Zutat, z. B. 1 Zwiebel'),
      findsNothing,
      reason: 'The ingredient field opens from "Zutat hinzufügen" (E2).',
    );
    await edit.tapKey('recipe-editor-add-line');
    final ingredient = edit.fieldWith('Nächste Zutat, z. B. 1 Zwiebel');
    expect(ingredient, findsOneWidget);
    expect(tester.testTextInput.isVisible, isTrue, reason: 'Keyboard is open.');
  });

  testWidgets('E1: a step is a text field; changing its text makes a Fassung '
      'and leaves the Original', (tester) async {
    final edit = await openEditor(tester);
    final field = find.byKey(key('recipe-editor-step-0'));
    expect(field, findsOneWidget);

    await tester.enterText(
      find
              .descendant(of: field, matching: find.byType(TextField))
              .evaluate()
              .isNotEmpty
          ? find.descendant(of: field, matching: find.byType(TextField))
          : field,
      'Das Hack scharf anbraten.',
    );
    await edit.pump();
    await edit.next();
    expect(edit.saveSheet, findsOneWidget);
    await edit.tapLabel('Als neue Fassung');

    final saved = (await edit.stored()).single;
    expect(saved.steps.first, 'Das Hack scharf anbraten.');
    expect(saved.steps.length, originalSteps.length);
    expect(edit.original.recipeInstructions, originalSteps);
    expect(edit.original.recipeIngredients, originalLines);
  });
}
