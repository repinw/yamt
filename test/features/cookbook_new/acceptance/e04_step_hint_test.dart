// E4: the step field's hint names the first or the next step (guided page 3;
// the edit page is in e04_edit_page_hint_test.dart).
//
// Red for the right reason: after a step exists the field still carries the
// hint "Erster Schritt, z. B. Nudeln kochen" instead of "Nächster Schritt".
import 'package:flutter_test/flutter_test.dart';

import 'acceptance_harness.dart';

const _first = 'Erster Schritt, z. B. Nudeln kochen';
const _next = 'Nächster Schritt';

void main() {
  testWidgets('E4: guided page 3 without a step hints the first step', (
    tester,
  ) async {
    final app = await CookbookAcceptance.open();
    await app.start(tester);
    await app.typeNameAndLines(tester);
    await app.tapText(tester, 'Weiter zur Zubereitung');

    expect(fieldWithHint(_first), findsOneWidget);
    expect(fieldWithHint(_next), findsNothing);
  });

  testWidgets('E4: guided page 3 with a step hints the next step', (
    tester,
  ) async {
    final app = await CookbookAcceptance.open();
    await app.start(tester);
    await app.typeNameAndLines(tester);
    await app.tapText(tester, 'Weiter zur Zubereitung');
    await app.typeInto(tester, _first, 'Nudeln kochen');
    await app.tapLabel(tester, 'Schritt hinzufügen');

    expect(find.text('Nudeln kochen'), findsOneWidget);
    expect(fieldWithHint(_next), findsOneWidget);
    expect(fieldWithHint(_first), findsNothing);
  });
}
