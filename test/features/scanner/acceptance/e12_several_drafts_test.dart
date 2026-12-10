import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/scanner/data/receipt_draft_repository.dart';
import 'package:yamt/features/scanner/presentation/receipt_review_page.dart';

import 'draft_harness.dart';

void main() {
  test('E12: two drafts exist side by side and stay apart', () async {
    final root = await tempRoot();
    final a = await writePhoto('a.jpg', 'A');
    final b = await writePhoto('b.jpg', 'B');
    final store = ReceiptDraftRepository(root: root);
    final rewe = await store.create(
      uid: 'u1',
      sourcePaths: [a],
      takenAt: DateTime(2026, 12, 8),
    );
    final edeka = await store.create(
      uid: 'u1',
      sourcePaths: [b],
      takenAt: DateTime(2026, 12, 9),
    );
    await keepAnalysis(store, rewe.id, sampleReceipt(draftId: rewe.id));
    await keepAnalysis(
      store,
      edeka.id,
      sampleReceipt(
        draftId: edeka.id,
        id: 'receipt-2',
        store: 'Edeka',
        dateTime: DateTime(2026, 12, 9),
      ),
    );
    await store.saveReview(
      edeka.id,
      sampleReceipt(
        draftId: edeka.id,
        id: 'receipt-2',
        store: 'Edeka',
      ).copyWith(storeName: 'Edeka Center'),
    );

    final reopened = ReceiptDraftRepository(root: root);
    final drafts = await draftsOf(reopened, 'u1');
    expect(drafts, hasLength(2));
    final byId = {for (final d in drafts) d.id: d};
    expect(byId[rewe.id]!.receipt!.storeName, 'REWE');
    expect(byId[edeka.id]!.receipt!.storeName, 'Edeka Center');

    await reopened.discard(edeka.id);
    final left = await onlyDraft(ReceiptDraftRepository(root: root), 'u1');
    expect(left.id, rewe.id);
    expect(left.receipt!.storeName, 'REWE');
    expect(readText(left.filePaths.single), 'A');

    await reopened.finish(rewe.id);
    expect(await draftsOf(reopened, 'u1'), isEmpty);
  });

  testWidgets(
    'E12: a second scan leaves two drafts; the hint reads 2 Belege noch '
    'nicht fertig',
    (tester) async {
      final h = DraftHarness();
      h.drafts.seed(
        draftOf(
          id: 'd-rewe',
          receipt: sampleReceipt(draftId: 'd-rewe'),
        ),
      );
      h.base.aiReads(
        lines: [(id: 'e1', raw: 'Joghurt', name: null)],
        store: 'Edeka',
      );
      await h.pump(tester);
      expect(find.byKey(hintKey), findsOneWidget);

      h.cameraResult = ['/photos/edeka.jpg'];
      await tester.tap(find.byKey(DraftHarness.cameraButtonKey));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      expect(h.drafts.current('u1'), hasLength(2));
      expect(find.text('2 Belege noch nicht fertig'), findsOneWidget);
    },
  );

  testWidgets(
    'E12: resuming one draft shows only its own lines; discarding it leaves '
    'the other',
    (tester) async {
      final h = DraftHarness();
      h.drafts
        ..seed(
          draftOf(
            id: 'd-rewe',
            receipt: sampleReceipt(draftId: 'd-rewe'),
          ),
        )
        ..seed(
          draftOf(
            id: 'd-edeka',
            receipt: sampleReceipt(
              draftId: 'd-edeka',
              id: 'receipt-2',
              store: 'Edeka',
            ).copyWith(items: const []),
          ),
        );
      await h.pump(tester);
      await h.tapKey(tester, countLineKey);
      await h.tapKey(tester, resumeKey('d-rewe'));

      expect(find.byType(ReceiptReviewPage), findsOneWidget);
      expect(h.base.lines(tester).map((l) => l.id), ['l1', 'l2', 'l3']);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await h.tapKey(tester, countLineKey);
      await h.discardAndConfirm(tester, 'd-edeka');

      expect(h.drafts.current('u1').map((d) => d.id), ['d-rewe']);
      expect(h.drafts.current('u1').single.receipt!.items, hasLength(3));
    },
  );
}
