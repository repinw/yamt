// T1-T4: the three pages of "Selbst tippen" and what each one shows.
//
// Red for the right reason: today "Selbst tippen" opens the one-page editor
// with the caption "Neues Rezept"; the texts "1 von 3", "Wie heißt dein
// Gericht?" and the others of the guided pages do not exist yet.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'acceptance_harness.dart';

void main() {
  testWidgets('T1: page 1 asks for the name and the portions', (tester) async {
    final app = await CookbookAcceptance.open();
    await app.start(tester);

    await app.startTyping(tester);

    expect(find.text('Neues Rezept · 1 von 3'), findsOneWidget);
    expect(labelled('Schließen'), findsOneWidget);
    expect(find.text('Wie heißt dein Gericht?'), findsOneWidget);
    expect(fieldWithHint('z. B. Nudelsalat'), findsOneWidget);
    expect(find.text('Für wie viele Portionen?'), findsOneWidget);
    expect(labelled('Weniger'), findsOneWidget);
    expect(labelled('Mehr'), findsOneWidget);
    expect(
      find.textContaining('Foto dazu', findRichText: true),
      findsOneWidget,
    );
    expect(
      find.textContaining('· geht auch später', findRichText: true),
      findsOneWidget,
    );
    expect(find.text('Weiter zu den Zutaten'), findsOneWidget);
    expect(fieldWithHint('z. B. 1 Zwiebel'), findsNothing);
    expect(fieldWithHint('Erster Schritt, z. B. Nudeln kochen'), findsNothing);
  });

  testWidgets('T2: page 2 asks for the ingredients', (tester) async {
    final app = await CookbookAcceptance.open();
    await app.start(tester);
    await app.startTyping(tester);
    await app.typeInto(tester, 'z. B. Nudelsalat', 'Nudelsalat');
    await app.tapText(tester, 'Weiter zu den Zutaten');

    expect(find.text('Nudelsalat · 2 von 3'), findsOneWidget);
    expect(labelled('Zurück'), findsOneWidget);
    expect(find.text('Was kommt rein?'), findsOneWidget);
    expect(
      find.text('Schreib eine Zutat mit Menge und tipp auf das Plus.'),
      findsOneWidget,
    );
    expect(fieldWithHint('z. B. 1 Zwiebel'), findsOneWidget);
    expect(labelled('Zutat hinzufügen'), findsOneWidget);
    expect(find.text('Liste abfotografieren'), findsOneWidget);
    expect(find.text('Einfügen'), findsOneWidget);
    expect(find.text('Weiter zur Zubereitung'), findsOneWidget);

    await app.typeInto(tester, 'z. B. 1 Zwiebel', '200 g Nudeln');
    await app.tapLabel(tester, 'Zutat hinzufügen');
    await app.typeInto(tester, 'z. B. 1 Zwiebel', '1 Dose Mais');
    await app.tapLabel(tester, 'Zutat hinzufügen');

    expect(find.text('200 g Nudeln'), findsOneWidget);
    expect(find.text('1 Dose Mais'), findsOneWidget);
    expect(labelled('Entfernen'), findsNWidgets(2));
    expect(
      find.text('2 Zutaten. Mehrere auf einmal? Trenn sie mit Komma.'),
      findsOneWidget,
    );
  });

  group('T3: adding a line', () {
    Future<CookbookAcceptance> onPage2(WidgetTester tester) async {
      final app = await CookbookAcceptance.open();
      await app.start(tester);
      await app.startTyping(tester);
      await app.typeInto(tester, 'z. B. Nudelsalat', 'Nudelsalat');
      await app.tapText(tester, 'Weiter zu den Zutaten');
      expect(find.text('Nudelsalat · 2 von 3'), findsOneWidget);
      await app.typeInto(tester, 'z. B. 1 Zwiebel', '1 Zwiebel');
      return app;
    }

    void expectLineAdded(WidgetTester tester) {
      expect(find.text('1 Zwiebel'), findsOneWidget);
      final field = tester.widget<TextField>(fieldWithHint('z. B. 1 Zwiebel'));
      expect(field.controller!.text, isEmpty);
    }

    testWidgets('T3: the plus adds the line and empties the field', (
      tester,
    ) async {
      final app = await onPage2(tester);

      await app.tapLabel(tester, 'Zutat hinzufügen');

      expectLineAdded(tester);
    });

    testWidgets('T3: Enter adds the line and empties the field', (
      tester,
    ) async {
      final app = await onPage2(tester);

      await app.pressEnter(tester);

      expectLineAdded(tester);
    });
  });

  group('T4: page 3', () {
    Future<CookbookAcceptance> onPage3(WidgetTester tester) async {
      final app = await CookbookAcceptance.open();
      await app.start(tester);
      await app.typeNameAndLines(tester);
      await app.tapText(tester, 'Weiter zur Zubereitung');
      return app;
    }

    testWidgets('T4: page 3 is optional and says what saving does', (
      tester,
    ) async {
      await onPage3(tester);

      expect(find.text('Nudelsalat · 3 von 3 · freiwillig'), findsOneWidget);
      expect(find.text('Wie machst du es?'), findsOneWidget);
      expect(
        find.text(
          'Freiwillig. Mit Schritten führen wir dich später beim Kochen '
          'durch das Rezept.',
        ),
        findsOneWidget,
      );
      expect(
        fieldWithHint('Erster Schritt, z. B. Nudeln kochen'),
        findsOneWidget,
      );
      expect(labelled('Schritt hinzufügen'), findsOneWidget);
      expect(
        find.text('Nach dem Speichern schätzen wir die Nährwerte pro Portion.'),
        findsOneWidget,
      );
    });

    testWidgets('T4: without a step the main button is "Ohne Anleitung '
        'speichern"', (tester) async {
      await onPage3(tester);

      expect(find.text('Ohne Anleitung speichern'), findsOneWidget);
      expect(find.text('Rezept speichern'), findsNothing);
    });

    testWidgets('T4: with one step the main button is "Rezept speichern"', (
      tester,
    ) async {
      final app = await onPage3(tester);

      await app.typeInto(
        tester,
        'Erster Schritt, z. B. Nudeln kochen',
        'Nudeln kochen',
      );
      await app.tapLabel(tester, 'Schritt hinzufügen');

      expect(find.text('Rezept speichern'), findsOneWidget);
      expect(find.text('Ohne Anleitung speichern'), findsNothing);
    });
  });
}
