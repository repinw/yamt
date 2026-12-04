// E1-E3: editing a saved recipe is one page with visible fields.
//
// Red for the right reason: today "Bearbeiten" opens the one-page editor
// whose lines are text until tapped and whose texts differ ("Zutaten (2)"
// instead of "Was kommt rein?", "Nächste Zutat" hints are missing).
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'acceptance_harness.dart';

void main() {
  final recipe = savedRecipe(steps: ['Nudeln kochen']);

  Future<CookbookAcceptance> onEditPage(WidgetTester tester) async {
    final app = await CookbookAcceptance.open(recipes: [recipe]);
    await app.start(tester);
    await openEditPage(tester, app, 'recipe-1');
    return app;
  }

  testWidgets('E1: one page, no "1 von 3", no "Weiter"', (tester) async {
    await onEditPage(tester);

    expect(find.text('Wie heißt dein Gericht?'), findsOneWidget);
    expect(find.textContaining('von 3'), findsNothing);
    expect(find.textContaining('Weiter'), findsNothing);
  });

  testWidgets('E1: the fields and lines stand on the page, top to bottom', (
    tester,
  ) async {
    await onEditPage(tester);

    expect(find.text('Wie heißt dein Gericht?'), findsOneWidget);
    expect(find.text('Nudelsalat'), findsOneWidget);
    expect(labelled('Foto'), findsOneWidget);
    expect(find.text('Für wie viele Portionen?'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('Was kommt rein?'), findsOneWidget);
    expect(find.text('200 g Nudeln'), findsOneWidget);
    expect(find.text('1 Dose Mais'), findsOneWidget);
    expect(labelled('Entfernen'), findsAtLeastNWidgets(2));
    expect(fieldWithHint('Nächste Zutat, z. B. 1 Zwiebel'), findsOneWidget);
    expect(labelled('Zutat hinzufügen'), findsOneWidget);
    expect(find.text('Wie machst du es?'), findsOneWidget);
    expect(find.text('wenn du magst'), findsOneWidget);
    expect(find.text('Nudeln kochen'), findsOneWidget);
    expect(labelled('Schritt hinzufügen'), findsOneWidget);
    expect(find.text('Scannen'), findsOneWidget);
    expect(find.text('Einfügen'), findsOneWidget);
    expect(find.text('Rezept speichern'), findsOneWidget);

    final order = [
      find.text('Wie heißt dein Gericht?'),
      find.text('Für wie viele Portionen?'),
      find.text('Was kommt rein?'),
      find.text('200 g Nudeln'),
      find.text('1 Dose Mais'),
      fieldWithHint('Nächste Zutat, z. B. 1 Zwiebel'),
      find.text('Wie machst du es?'),
      find.text('Nudeln kochen'),
      find.text('Rezept speichern'),
    ];
    var previous = -1.0;
    for (final finder in order) {
      final y = tester.getTopLeft(finder).dy;
      expect(y, greaterThan(previous), reason: 'Out of order: $finder');
      previous = y;
    }
  });

  testWidgets('E2: name, ingredient, and step field take text at once', (
    tester,
  ) async {
    await onEditPage(tester);
    expect(find.text('Wie heißt dein Gericht?'), findsOneWidget);

    final name = find.widgetWithText(TextField, 'Nudelsalat');
    final ingredient = fieldWithHint('Nächste Zutat, z. B. 1 Zwiebel');
    final step = emptyFieldBelow(tester, 'Wie machst du es?');
    for (final field in [name, ingredient, step]) {
      expect(field, findsOneWidget);
      final widget = tester.widget<TextField>(field);
      expect(widget.enabled ?? true, isTrue);
      expect(widget.readOnly, isFalse);
    }
    await tester.enterText(ingredient, 'x');
    expect(tester.widget<TextField>(ingredient).controller!.text, 'x');
    await tester.enterText(step, 'y');
    expect(tester.widget<TextField>(step).controller!.text, 'y');
    await tester.enterText(name, 'Nudelsalat 2');
    expect(find.text('Nudelsalat 2'), findsOneWidget);
  });

  group('E3: comma and semicolon split lines on the edit page too', () {
    final reisRecipe = savedRecipe(name: 'Reistopf', lines: ['500 g Reis']);

    Future<CookbookAcceptance> open(WidgetTester tester) async {
      final app = await CookbookAcceptance.open(recipes: [reisRecipe]);
      await app.start(tester);
      await openEditPage(tester, app, 'recipe-1');
      expect(find.text('Wie heißt dein Gericht?'), findsOneWidget);
      return app;
    }

    for (final (typed, lines) in splitRows) {
      testWidgets('E3: "$typed" becomes ${lines.length} line(s)', (
        tester,
      ) async {
        final app = await open(tester);

        await app.typeInto(tester, 'Nächste Zutat, z. B. 1 Zwiebel', typed);
        await app.tapLabel(tester, 'Zutat hinzufügen');

        for (final line in lines) {
          expect(find.text(line), findsOneWidget, reason: 'Line "$line".');
        }
        expect(labelled('Entfernen'), findsNWidgets(lines.length + 1));
      });
    }

    testWidgets('E3: Enter splits the same way', (tester) async {
      final app = await open(tester);

      await app.typeInto(
        tester,
        'Nächste Zutat, z. B. 1 Zwiebel',
        '1 Zwiebel, 2 Tomaten; 0,5 l Milch',
      );
      await app.pressEnter(tester);

      expect(find.text('1 Zwiebel'), findsOneWidget);
      expect(find.text('2 Tomaten'), findsOneWidget);
      expect(find.text('0,5 l Milch'), findsOneWidget);
    });

    testWidgets('E3: the note and "Als eine Zeile" take the split back', (
      tester,
    ) async {
      final app = await open(tester);
      await app.typeInto(
        tester,
        'Nächste Zutat, z. B. 1 Zwiebel',
        '1 Zwiebel, 2 Tomaten; 0,5 l Milch',
      );
      await app.tapLabel(tester, 'Zutat hinzufügen');
      expect(
        find.text('Aus deiner Zeile haben wir 3 Zutaten gemacht.'),
        findsOneWidget,
      );

      await app.tapText(tester, 'Als eine Zeile');

      expect(find.text('1 Zwiebel, 2 Tomaten; 0,5 l Milch'), findsOneWidget);
      expect(find.text('2 Tomaten'), findsNothing);
      expect(find.textContaining('Aus deiner Zeile'), findsNothing);
    });
  });
}
