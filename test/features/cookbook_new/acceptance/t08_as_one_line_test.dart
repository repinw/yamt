// T8: "Als eine Zeile" takes a split back.
//
// Red for the right reason: the guided page 2 does not exist yet, so the
// walk stops at the missing text "Neues Rezept · 1 von 3".
import 'package:flutter_test/flutter_test.dart';

import 'acceptance_harness.dart';

void main() {
  Future<CookbookAcceptance> onPage2(WidgetTester tester) async {
    final app = await CookbookAcceptance.open();
    await app.start(tester);
    await app.startTyping(tester);
    await app.typeInto(tester, 'z. B. Nudelsalat', 'Nudelsalat');
    await app.tapText(tester, 'Weiter zu den Zutaten');
    expect(find.text('Nudelsalat · 2 von 3'), findsOneWidget);
    return app;
  }

  testWidgets('T8: a split shows the note and "Als eine Zeile" takes it back', (
    tester,
  ) async {
    final app = await onPage2(tester);
    await app.typeInto(
      tester,
      'z. B. 1 Zwiebel',
      '200 g Nudeln, Dose Mais, 1 Zwiebel',
    );
    await app.tapLabel(tester, 'Zutat hinzufügen');

    expect(find.text('200 g Nudeln'), findsOneWidget);
    expect(find.text('Dose Mais'), findsOneWidget);
    expect(find.text('1 Zwiebel'), findsOneWidget);
    expect(
      find.text('Aus deiner Zeile haben wir 3 Zutaten gemacht.'),
      findsOneWidget,
    );

    await app.tapText(tester, 'Als eine Zeile');

    expect(find.text('200 g Nudeln, Dose Mais, 1 Zwiebel'), findsOneWidget);
    expect(find.text('200 g Nudeln'), findsNothing);
    expect(find.text('Dose Mais'), findsNothing);
    expect(labelled('Entfernen'), findsOneWidget);
  });

  testWidgets('T8: a line added without a split shows no such note', (
    tester,
  ) async {
    final app = await onPage2(tester);
    await app.typeInto(tester, 'z. B. 1 Zwiebel', '1 Zwiebel');
    await app.tapLabel(tester, 'Zutat hinzufügen');

    expect(find.text('1 Zwiebel'), findsOneWidget);
    expect(find.textContaining('Aus deiner Zeile'), findsNothing);
    expect(find.text('Als eine Zeile'), findsNothing);
  });
}
