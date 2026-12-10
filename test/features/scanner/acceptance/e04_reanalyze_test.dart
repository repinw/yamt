import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/scanner/presentation/receipt_review_page.dart';

import 'draft_harness.dart';

void main() {
  const photos = ['/draft/a.jpg', '/draft/b.jpg'];

  Future<DraftHarness> start(WidgetTester tester) async {
    final h = DraftHarness();
    h.base.aiReads(lines: [(id: 'l1', raw: 'Bananen Lose MT', name: null)]);
    await h.pump(tester);
    return h;
  }

  Future<void> scanFromCamera(WidgetTester tester, DraftHarness h) async {
    h.cameraResult = [...photos];
    await tester.tap(find.byKey(DraftHarness.cameraButtonKey));
    await h.letSnackBarGo(tester);
  }

  testWidgets(
    'E4: the analysis fails: draft stays with its photos, Erneut analysieren '
    'is offered',
    (tester) async {
      final h = await start(tester);
      h.base.ai.shouldFail = true;
      await scanFromCamera(tester, h);

      final draft = h.onlyCurrent;
      expect(draft.filePaths, photos);
      expect(find.byKey(reanalyzeKey(draft.id)), findsOneWidget);
      expect(find.text('Erneut analysieren'), findsWidgets);
    },
  );

  testWidgets('E4: the app was closed during the analysis: hint offers Erneut '
      'analysieren', (tester) async {
    final h = await start(tester);
    final stuck = draftOf(id: 'd-seed', paths: photos);
    h.drafts.seed(stuck);
    await h.pump(tester);

    expect(find.byKey(reanalyzeKey(stuck.id)), findsOneWidget);
    expect(find.byKey(discardKey(stuck.id)), findsOneWidget);
  });

  testWidgets(
    'E4: Erneut analysieren runs again with the draft photos, no picker opens',
    (tester) async {
      final h = await start(tester);
      h.base.ai.shouldFail = true;
      await scanFromCamera(tester, h);
      final draft = h.onlyCurrent;
      h.base.ai.shouldFail = false;
      final camerasBefore = h.cameraCalls;
      final callsBefore = h.base.ai.parsedPathsHistory.length;

      await h.tapKey(tester, reanalyzeKey(draft.id));

      expect(h.base.ai.parsedPathsHistory, hasLength(callsBefore + 1));
      expect(h.base.ai.parsedPathsHistory.last, draft.filePaths);
      expect(h.cameraCalls, camerasBefore);
      expect(h.filesCalls, 0);
      expect(find.byType(ReceiptReviewPage), findsOneWidget);
    },
  );

  testWidgets('E4: cancelling the running analysis keeps the draft', (
    tester,
  ) async {
    final h = await start(tester);
    final gate = Completer<void>();
    h.base.ai.gate = gate.future;
    h.cameraResult = [...photos];
    await tester.tap(find.byKey(DraftHarness.cameraButtonKey));
    await tester.pump();
    await tester.pump();
    await tester.tap(find.byKey(cancelAnalysisKey));
    await tester.pumpAndSettle();

    expect(h.onlyCurrent.filePaths, photos);
    expect(h.drafts.discarded, isEmpty);
    gate.complete();
    await tester.pumpAndSettle();
  });

  testWidgets(
    'E4: Erneut analysieren fails again: draft stays, one can try again',
    (tester) async {
      final h = await start(tester);
      h.base.ai.shouldFail = true;
      await scanFromCamera(tester, h);
      final draft = h.onlyCurrent;

      await h.tapKey(tester, reanalyzeKey(draft.id));
      await h.letSnackBarGo(tester);
      expect(h.onlyCurrent.filePaths, photos);
      expect(find.byKey(reanalyzeKey(draft.id)), findsOneWidget);

      h.base.ai.shouldFail = false;
      await h.tapKey(tester, reanalyzeKey(draft.id));
      expect(find.byType(ReceiptReviewPage), findsOneWidget);
    },
  );
}
