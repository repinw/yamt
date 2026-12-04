// T9: "Weiter" stays locked until the page has what it asks for (one test
// per row of the table).
//
// Red for the right reason: the guided pages do not exist yet, so every row
// stops at the missing text of page 1 or 2.
import 'package:flutter_test/flutter_test.dart';

import 'acceptance_harness.dart';

Future<void> _tapLocked(WidgetTester tester, String label) async {
  await tester.tap(find.text(label), warnIfMissed: false);
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  Future<CookbookAcceptance> onPage1(WidgetTester tester) async {
    final app = await CookbookAcceptance.open();
    await app.start(tester);
    await app.startTyping(tester);
    expect(find.text('Neues Rezept · 1 von 3'), findsOneWidget);
    return app;
  }

  Future<CookbookAcceptance> onPage2(WidgetTester tester) async {
    final app = await onPage1(tester);
    await app.typeInto(tester, 'z. B. Nudelsalat', 'Nudelsalat');
    await app.tapText(tester, 'Weiter zu den Zutaten');
    expect(find.text('Nudelsalat · 2 von 3'), findsOneWidget);
    return app;
  }

  testWidgets('T9: page 1 without a name is locked', (tester) async {
    await onPage1(tester);

    expect(isEnabled(tester, 'Weiter zu den Zutaten'), isFalse);
    await _tapLocked(tester, 'Weiter zu den Zutaten');
    expect(find.text('Neues Rezept · 1 von 3'), findsOneWidget);
  });

  testWidgets('T9: page 1 with only spaces as name is locked', (tester) async {
    final app = await onPage1(tester);

    await app.typeInto(tester, 'z. B. Nudelsalat', '   ');

    expect(isEnabled(tester, 'Weiter zu den Zutaten'), isFalse);
    await _tapLocked(tester, 'Weiter zu den Zutaten');
    expect(find.text('Neues Rezept · 1 von 3'), findsOneWidget);
  });

  testWidgets('T9: page 1 with the name "Nudelsalat" works', (tester) async {
    final app = await onPage1(tester);

    await app.typeInto(tester, 'z. B. Nudelsalat', 'Nudelsalat');

    expect(isEnabled(tester, 'Weiter zu den Zutaten'), isTrue);
  });

  testWidgets('T9: page 2 without a line is locked', (tester) async {
    await onPage2(tester);

    expect(isEnabled(tester, 'Weiter zur Zubereitung'), isFalse);
    await _tapLocked(tester, 'Weiter zur Zubereitung');
    expect(find.text('Nudelsalat · 2 von 3'), findsOneWidget);
  });

  testWidgets('T9: page 2 with text typed but not added is locked', (
    tester,
  ) async {
    final app = await onPage2(tester);

    await app.typeInto(tester, 'z. B. 1 Zwiebel', '1 Zwiebel');

    expect(isEnabled(tester, 'Weiter zur Zubereitung'), isFalse);
    await _tapLocked(tester, 'Weiter zur Zubereitung');
    expect(find.text('Nudelsalat · 2 von 3'), findsOneWidget);
  });

  testWidgets('T9: page 2 with one line in the list works', (tester) async {
    final app = await onPage2(tester);

    await app.typeInto(tester, 'z. B. 1 Zwiebel', '1 Zwiebel');
    await app.tapLabel(tester, 'Zutat hinzufügen');

    expect(isEnabled(tester, 'Weiter zur Zubereitung'), isTrue);
  });

  testWidgets('T9: page 2 with the only line removed again is locked', (
    tester,
  ) async {
    final app = await onPage2(tester);
    await app.typeInto(tester, 'z. B. 1 Zwiebel', '1 Zwiebel');
    await app.tapLabel(tester, 'Zutat hinzufügen');
    expect(find.text('1 Zwiebel'), findsOneWidget);

    await app.tapLabel(tester, 'Entfernen');

    expect(find.text('1 Zwiebel'), findsNothing);
    expect(isEnabled(tester, 'Weiter zur Zubereitung'), isFalse);
    await _tapLocked(tester, 'Weiter zur Zubereitung');
    expect(find.text('Nudelsalat · 2 von 3'), findsOneWidget);
  });
}
