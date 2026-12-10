import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/scanner/data/receipt_draft_repository.dart';
import 'package:yamt/features/scanner/presentation/receipt_review_page.dart';

import 'draft_harness.dart';

void main() {
  test(
    'E14: a draft whose stored state cannot be read is listed as unreadable, '
    'photos kept',
    () async {
      final root = await tempRoot();
      final photo = await writePhoto('a.jpg', 'PHOTO-BYTES');
      final store = ReceiptDraftRepository(root: root);
      final draft = await store.create(
        uid: 'u1',
        sourcePaths: [photo],
        takenAt: DateTime(2026, 12, 9, 14, 30),
      );
      await keepAnalysis(store, draft.id, sampleReceipt(draftId: draft.id));

      // Simulate a state written by an older version: every file of the draft
      // that is not a photo copy becomes unreadable.
      for (final file in root.listSync(recursive: true).whereType<File>()) {
        if (file.readAsStringSync() != 'PHOTO-BYTES') {
          file.writeAsStringSync('{ not a draft of this version');
        }
      }

      final read = await onlyDraft(ReceiptDraftRepository(root: root), 'u1');
      expect(read.unreadable, isTrue);
      expect(read.receipt, isNull, reason: 'no partly read state as complete');
      expect(read.filePaths, hasLength(1));
      expect(readText(read.filePaths.single), 'PHOTO-BYTES');
    },
  );

  Future<DraftHarness> start(WidgetTester tester) async {
    final h = DraftHarness();
    h.base.aiReads(lines: [(id: 'l1', raw: 'Bananen Lose MT', name: null)]);
    h.drafts.seed(
      draftOf(id: 'd-old', paths: const ['/draft/old.jpg'], unreadable: true),
    );
    await h.pump(tester);
    return h;
  }

  testWidgets(
    'E14: the hint offers Erneut analysieren and Verwerfen, not Fortsetzen',
    (tester) async {
      await start(tester);
      expect(find.byKey(reanalyzeKey('d-old')), findsOneWidget);
      expect(find.byKey(discardKey('d-old')), findsOneWidget);
      expect(find.byKey(resumeKey('d-old')), findsNothing);
    },
  );

  testWidgets('E14: Erneut analysieren runs with the kept photo', (
    tester,
  ) async {
    final h = await start(tester);
    await h.tapKey(tester, reanalyzeKey('d-old'));

    expect(h.base.ai.parsedPathsHistory.single, ['/draft/old.jpg']);
    expect(find.byType(ReceiptReviewPage), findsNothing);
    h.expectDoneBar();
    await h.openFromBar(tester);
  });

  testWidgets('E14: Verwerfen deletes it after the question', (tester) async {
    final h = await start(tester);
    await h.discardAndConfirm(tester, 'd-old');

    expect(h.drafts.current('u1'), isEmpty);
  });
}
