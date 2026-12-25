// E4 on the edit page: the step field's hint names the first or the next
// step. T10: the edit page shows no progress bar.
import 'package:flutter_test/flutter_test.dart';

import 'edit_harness.dart';

const _first = 'Erster Schritt, z. B. Nudeln kochen';
const _next = 'Nächster Schritt';

void main() {
  for (final (steps, hint) in [(0, _first), (1, _next), (2, _next)]) {
    testWidgets('E4: the edit page with $steps step(s) hints "$hint"', (
      tester,
    ) async {
      final edit = await openEditor(
        tester,
        recipes: [pageOriginal(stepCount: steps)],
      );

      expect(find.text('Wie machst du es?'), findsOneWidget);
      expect(edit.fieldWith(hint), findsOneWidget);
      expect(edit.fieldWith(hint == _first ? _next : _first), findsNothing);
    });
  }

  testWidgets('T10: the edit page shows no progress bar', (tester) async {
    await openEditor(tester);

    expect(find.byKey(key('recipe-guided-progress')), findsNothing);
    expect(txtHas('von 3'), findsNothing);
  });
}
