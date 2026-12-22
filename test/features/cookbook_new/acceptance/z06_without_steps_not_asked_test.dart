// Z6 (decided 2026-12-22): a recipe or Vorlage without steps is not asked
// at all, so no notice shows for it, also while the AI is offline.
import 'package:flutter_test/flutter_test.dart';

import 'assignment_harness.dart';

void main() {
  testWidgets(
    'Z6: a recipe without steps is not asked, so no notice shows, also while '
    'the AI is offline',
    (tester) async {
      final z = await AssignmentAcceptance.open();
      z.ai.failure = Exception('offline');
      await z.app.start(tester);
      await z.app.typeWholeRecipe(tester);

      await z.app.tapText(tester, 'Ohne Anleitung speichern');

      expect(z.app.saved('Nudelsalat'), isNotNull);
      expect(z.ai.calls, 0);
      expect(
        z.notice,
        findsNothing,
        reason: 'Nothing was asked, nothing failed.',
      );

      await z.app.start(tester);

      expect(z.ai.calls, 0, reason: 'Not asked at the next start either.');
      expect(z.notice, findsNothing);
    },
  );
}
