// T7: comma and semicolon split a typed line into lines (one test per row of
// the table). The clause "the split uses no list of words" is a rule about
// the code, not about a behaviour a widget test can see: the rows that no
// word list could solve ("Tomaten, gehackt" splits, "Salz. Pfeffer" does
// not) are the only evidence this file can give.
//
// Red for the right reason: the guided page 2 does not exist yet, so every
// row stops at the missing text "Neues Rezept · 1 von 3".
import 'package:flutter_test/flutter_test.dart';

import 'acceptance_harness.dart';

void main() {
  for (final (typed, lines) in splitRows) {
    testWidgets('T7: "$typed" becomes ${lines.length} line(s)', (tester) async {
      final app = await CookbookAcceptance.open();
      await app.start(tester);
      await app.startTyping(tester);
      await app.typeInto(tester, 'z. B. Nudelsalat', 'Nudelsalat');
      await app.tapText(tester, 'Weiter zu den Zutaten');
      expect(find.text('Nudelsalat · 2 von 3'), findsOneWidget);

      await app.typeInto(tester, 'z. B. 1 Zwiebel', typed);
      await app.tapLabel(tester, 'Zutat hinzufügen');

      for (final line in lines) {
        expect(find.text(line), findsOneWidget, reason: 'Line "$line".');
      }
      expect(labelled('Entfernen'), findsNWidgets(lines.length));
    });
  }
}
