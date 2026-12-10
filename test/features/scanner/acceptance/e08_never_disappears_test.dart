import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/scanner/data/receipt_draft_repository.dart';
import 'package:yamt/features/scanner/presentation/receipt_review_page.dart';

import 'draft_harness.dart';

void main() {
  testWidgets(
    'E8: leaving the review step by back keeps the draft and shows the hint',
    (tester) async {
      final h = DraftHarness();
      h.drafts.seed(draftOf(receipt: sampleReceipt(draftId: 'd1')));
      await h.pump(tester);
      await h.tapKey(tester, resumeKey('d1'));
      expect(find.byType(ReceiptReviewPage), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      expect(h.drafts.current('u1'), hasLength(1));
      expect(h.drafts.discarded, isEmpty);
      expect(find.byKey(hintKey), findsOneWidget);
      expect(find.byKey(resumeKey('d1')), findsOneWidget);
    },
  );

  testWidgets('E8: a failed analysis, then leaving: draft and hint stay', (
    tester,
  ) async {
    final h = DraftHarness();
    h.base.ai.shouldFail = true;
    await h.pump(tester);
    h.cameraResult = ['/photos/a.jpg'];
    await tester.tap(find.byKey(DraftHarness.cameraButtonKey));
    await tester.pumpAndSettle();

    expect(h.drafts.current('u1'), hasLength(1));
    expect(find.byKey(hintKey), findsOneWidget);
  });

  test(
    'E8: restart, app update and 30 days: the draft is still there',
    () async {
      final root = await tempRoot();
      final photo = await writePhoto('a.jpg', 'A');
      final store = ReceiptDraftRepository(root: root);
      final old = DateTime.now().subtract(const Duration(days: 45));
      final draft = await store.create(
        uid: 'u1',
        sourcePaths: [photo],
        takenAt: old,
      );
      await keepAnalysis(store, draft.id, sampleReceipt(draftId: draft.id));

      // A new store instance over the same directory is what a restart or an
      // app update sees.
      for (var i = 0; i < 3; i++) {
        final read = await onlyDraft(ReceiptDraftRepository(root: root), 'u1');
        expect(read.id, draft.id);
        expect(read.takenAt, old);
        expect(read.receipt!.storeName, 'REWE');
        expect(readText(read.filePaths.single), 'A');
      }
    },
  );
}
