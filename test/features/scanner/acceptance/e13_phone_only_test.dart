import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'draft_harness.dart';

void main() {
  testWidgets(
    'E13: while it is a draft, nothing is written to the account or server',
    (tester) async {
      final h = DraftHarness();
      h.base.aiReads(
        lines: [(id: 'l1', raw: 'Bananen Lose MT', name: 'Bananen')],
      );
      await h.pump(tester);
      h.cameraResult = ['/photos/a.jpg'];
      await tester.tap(find.byKey(DraftHarness.cameraButtonKey));
      await tester.pumpAndSettle();
      await h.openFromBar(tester);
      h.base.controller(tester)
        ..updateQuantity('l1', 3)
        ..updateStoreName('Edeka')
        ..toggleIgnore('l1');
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      expect(h.base.inventory.items, isEmpty);
      expect(h.base.aliases.appended, isEmpty);
      expect(h.base.feedbackBodies, isEmpty);
      // The analysis itself still sends the photos to the AI.
      expect(h.base.ai.parsedPathsHistory, hasLength(1));
      // Only the search the review step makes for its lines may go out.
      expect(h.drafts.current('u1'), hasLength(1));
    },
  );
}
