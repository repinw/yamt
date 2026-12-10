import 'package:flutter/widgets.dart' show Key;
import 'package:flutter_test/flutter_test.dart';

import '../../acceptance/draft_harness.dart';

void main() {
  testWidgets(
    'an unreadable draft reads with the text of receiptDraftUnreadable',
    (tester) async {
      final h = DraftHarness();
      h.drafts.seed(
        draftOf(
          id: 'd-old',
          takenAt: DateTime(2026, 12, 9, 14, 30),
          unreadable: true,
        ),
      );
      await h.pump(tester);

      expect(
        h.textInRow(
          'd-old',
          'Den Beleg vom 09.12., 14:30 können wir nicht mehr lesen',
        ),
        findsOneWidget,
      );
      expect(find.byKey(resumeKey('d-old')), findsNothing);
      expect(find.byKey(reanalyzeKey('d-old')), findsOneWidget);
      expect(find.byKey(discardKey('d-old')), findsOneWidget);
    },
  );

  testWidgets(
    'a draft list that cannot be loaded says so instead of showing no drafts',
    (tester) async {
      final h = DraftHarness();
      h.drafts
        ..seed(draftOf(receipt: sampleReceipt(draftId: 'd1')))
        ..failList = true;
      await h.pump(tester);

      expect(
        find.byKey(const Key('receipt_draft_load_failed')),
        findsOneWidget,
      );
      expect(
        find.text('Wir konnten deine angefangenen Belege nicht laden.'),
        findsOneWidget,
      );
      expect(find.byKey(hintKey), findsNothing);
    },
  );
}
