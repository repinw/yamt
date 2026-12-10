import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/scanner/data/receipt_draft_repository.dart';
import 'package:yamt/features/scanner/presentation/receipt_review_page.dart';

import 'draft_harness.dart';

void main() {
  test('E3: the analysis result survives a restart with the same lines, store '
      'and date', () async {
    final root = await tempRoot();
    final photo = await writePhoto('a.jpg', 'A');
    final store = ReceiptDraftRepository(root: root);
    final draft = await store.create(
      uid: 'u1',
      sourcePaths: [photo],
      takenAt: DateTime(2026, 12, 9, 14, 30),
    );
    final receipt = sampleReceipt(draftId: draft.id);
    await keepAnalysis(store, draft.id, receipt);

    final read = await onlyDraft(ReceiptDraftRepository(root: root), 'u1');
    expect(read.receipt, isNotNull);
    expect(read.receipt!.storeName, 'REWE');
    expect(read.receipt!.dateTime, DateTime(2026, 12, 8));
    expect(read.receipt!.items, receipt.items);
  });

  testWidgets('E3: the analysis result lands in the draft after the analysis', (
    tester,
  ) async {
    final h = DraftHarness();
    h.base.aiReads(lines: [(id: 'l1', raw: 'Bananen Lose MT', name: null)]);
    await h.pump(tester);
    h.cameraResult = ['/photos/a.jpg'];
    await tester.tap(find.byKey(DraftHarness.cameraButtonKey));
    await tester.pumpAndSettle();

    final receipt = h.onlyCurrent.receipt;
    expect(receipt, isNotNull);
    expect(receipt!.storeName, 'REWE');
    expect(receipt.items.single.id, 'l1');
  });

  testWidgets(
    'E3: Fortsetzen opens the review step with the same lines and requests '
    'no analysis',
    (tester) async {
      final h = DraftHarness();
      final receipt = sampleReceipt(draftId: 'd1');
      h.drafts.seed(draftOf(receipt: receipt));
      await h.pump(tester);

      await h.tapKey(tester, resumeKey('d1'));

      expect(find.byType(ReceiptReviewPage), findsOneWidget);
      expect(h.base.lines(tester), receipt.items);
      expect(h.base.ai.parsedPathsHistory, isEmpty);
      expect(find.textContaining('REWE'), findsWidgets);
    },
  );
}
