import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/scanner/data/receipt_draft_repository.dart';

import 'draft_harness.dart';

void main() {
  test(
    'E15: each account sees only its own drafts; mine is back in the state I '
    'left it',
    () async {
      final root = await tempRoot();
      final a = await writePhoto('a.jpg', 'A');
      final b = await writePhoto('b.jpg', 'B');
      final store = ReceiptDraftRepository(root: root);
      final mine = await store.create(
        uid: 'me',
        sourcePaths: [a],
        takenAt: DateTime(2026, 12, 9),
      );
      await keepAnalysis(store, mine.id, sampleReceipt(draftId: mine.id));
      await store.saveReview(
        mine.id,
        sampleReceipt(draftId: mine.id).copyWith(storeName: 'Edeka'),
      );

      // Another account on the same phone.
      final other = ReceiptDraftRepository(root: root);
      expect(await draftsOf(other, 'someone-else'), isEmpty);
      final theirs = await other.create(
        uid: 'someone-else',
        sourcePaths: [b],
        takenAt: DateTime(2026, 12, 9),
      );

      final mineAgain = await onlyDraft(
        ReceiptDraftRepository(root: root),
        'me',
      );
      expect(mineAgain.id, mine.id);
      expect(mineAgain.receipt!.storeName, 'Edeka');
      expect(readText(mineAgain.filePaths.single), 'A');
      final theirsRead = await onlyDraft(
        ReceiptDraftRepository(root: root),
        'someone-else',
      );
      expect(theirsRead.id, theirs.id);
      expect(theirsRead.receipt, isNull);
    },
  );

  test('E15: watch shows only the drafts of that account', () async {
    final root = await tempRoot();
    final a = await writePhoto('a.jpg', 'A');
    final store = ReceiptDraftRepository(root: root);
    await store.create(
      uid: 'me',
      sourcePaths: [a],
      takenAt: DateTime(2026, 12, 9),
    );

    final first = await store.watch('someone-else').first;
    expect(first, isEmpty);
    expect(await store.watch('me').first, hasLength(1));
  });

  testWidgets('E15: another account gets no hint; mine does', (tester) async {
    final other = DraftHarness(uid: 'someone-else');
    other.drafts.seed(
      draftOf(receipt: sampleReceipt(draftId: 'd1')),
      uid: 'me',
    );
    await other.pump(tester);
    expect(find.byKey(hintKey), findsNothing);
    expect(find.byKey(countLineKey), findsNothing);
    expect(find.byKey(rowKey('d1')), findsNothing);
  });

  testWidgets('E15: my account sees its draft', (tester) async {
    final mine = DraftHarness(uid: 'me');
    mine.drafts.seed(
      draftOf(receipt: sampleReceipt(draftId: 'd1')),
      uid: 'me',
    );
    await mine.pump(tester);
    expect(find.byKey(rowKey('d1')), findsOneWidget);
  });

  testWidgets('E15: both accounts have drafts; each sees only its own', (
    tester,
  ) async {
    final mine = DraftHarness(uid: 'me');
    mine.drafts
      ..seed(
        draftOf(
          id: 'mine',
          receipt: sampleReceipt(draftId: 'mine'),
        ),
        uid: 'me',
      )
      ..seed(
        draftOf(
          id: 'theirs',
          receipt: sampleReceipt(draftId: 'theirs'),
        ),
        uid: 'someone-else',
      );
    await mine.pump(tester);
    expect(find.byKey(rowKey('mine')), findsOneWidget);
    expect(find.byKey(rowKey('theirs')), findsNothing);
    expect(find.byKey(countLineKey), findsNothing);
  });

  testWidgets(
    'E15: sign out, another account, sign in again: the hint follows',
    (tester) async {
      final h = DraftHarness(uid: 'me');
      h.drafts.seed(
        draftOf(
          id: 'mine',
          receipt: sampleReceipt(draftId: 'mine'),
        ),
        uid: 'me',
      );
      await h.pump(tester);
      expect(find.byKey(rowKey('mine')), findsOneWidget);

      await h.auth.signOut();
      await tester.pumpAndSettle();
      expect(find.byKey(hintKey), findsNothing);

      h.auth.signIn('someone-else');
      await tester.pumpAndSettle();
      expect(find.byKey(hintKey), findsNothing);
      expect(find.byKey(rowKey('mine')), findsNothing);

      h.auth.signIn('me');
      await tester.pumpAndSettle();
      expect(find.byKey(rowKey('mine')), findsOneWidget);
      expect(
        h.textInRow('mine', 'Beleg von REWE, 08.12. noch nicht fertig'),
        findsOneWidget,
      );
    },
  );
}
