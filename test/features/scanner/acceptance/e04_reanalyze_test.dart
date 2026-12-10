import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show SnackBar;
import 'package:yamt/features/scanner/presentation/receipt_review_page.dart';

import 'draft_harness.dart';

void main() {
  const photos = ['/draft/a.jpg', '/draft/b.jpg'];

  Future<DraftHarness> start(
    WidgetTester tester, {
    bool scripted = false,
  }) async {
    final h = DraftHarness()..useScriptedAi = scripted;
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
      h.expectFailedBar();
      expect(find.byType(SnackBar), findsNothing);
      expect(
        find.text('Beleg konnte nicht verarbeitet werden.'),
        findsNothing,
      );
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
    expect(h.bar, findsNothing);
    expect(h.anyRowLoading, findsNothing);
  });

  testWidgets(
    'E4: Erneut analysieren runs again with the draft photos, no picker and '
    'no dialog; the bar offers the result',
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
      h.expectNoBlockingDialog();
      expect(find.byType(ReceiptReviewPage), findsNothing);
      h.expectDoneBar();
      await h.openFromBar(tester);
    },
  );

  testWidgets(
    'E4: Erneut analysieren in the bar of a failed analysis runs again '
    'without a dialog; the hint shows it as analysed',
    (tester) async {
      final h = await start(tester, scripted: true);
      h.cameraResult = [...photos];
      await tester.tap(find.byKey(DraftHarness.cameraButtonKey));
      await h.settle(tester);
      final draft = h.onlyCurrent;
      h.aiFails();
      await h.settle(tester);
      h.expectFailedBar();

      await h.tapBarPrimary(tester);

      expect(h.scripted.calls, hasLength(2));
      expect(h.scripted.calls.last.paths, draft.filePaths);
      expect(h.cameraCalls, 1);
      expect(h.bar, findsNothing);
      h.expectNoBlockingDialog();
      expect(h.rowLoading(draft.id), findsOneWidget);
      expect(h.textInRow(draft.id, 'wird analysiert …'), findsOneWidget);
    },
  );

  testWidgets('E4: stopping the analysis by Verwerfen and confirming: it '
      'stops, draft and photos are gone, no bar', (tester) async {
    final h = await start(tester, scripted: true);
    h.cameraResult = [...photos];
    await tester.tap(find.byKey(DraftHarness.cameraButtonKey));
    await h.settle(tester);
    final draft = h.onlyCurrent;

    final asked = await h.discardAndConfirm(tester, draft.id);
    expect(asked, isTrue);
    expect(h.drafts.current(h.uid), isEmpty);
    expect(h.drafts.discarded, [draft.id]);

    // The late answer of the AI changes nothing.
    h.aiSucceeds(sampleReceipt());
    await h.settle(tester);
    expect(h.bar, findsNothing);
    expect(h.drafts.current(h.uid), isEmpty);
    expect(find.byKey(hintKey), findsNothing);
  });

  testWidgets('E4: cancelling the Verwerfen question: draft stays and its '
      'analysis goes on', (tester) async {
    final h = await start(tester, scripted: true);
    h.cameraResult = [...photos];
    await tester.tap(find.byKey(DraftHarness.cameraButtonKey));
    await h.settle(tester);
    final draft = h.onlyCurrent;

    await h.tapKey(tester, discardKey(draft.id));
    await h.tapKey(tester, discardCancelKey);

    expect(h.drafts.discarded, isEmpty);
    expect(h.onlyCurrent.filePaths, photos);
    expect(h.rowLoading(draft.id), findsOneWidget);
    h.aiSucceeds(sampleReceipt());
    await h.settle(tester);
    h.expectDoneBar();
  });

  testWidgets(
    'E4: Erneut analysieren fails again: draft stays, the failed bar shows '
    'again and one can try again',
    (tester) async {
      final h = await start(tester);
      h.base.ai.shouldFail = true;
      await scanFromCamera(tester, h);
      final draft = h.onlyCurrent;
      h.expectFailedBar();
      await h.tapBarLater(tester);

      await h.tapKey(tester, reanalyzeKey(draft.id));
      await h.letSnackBarGo(tester);
      expect(h.onlyCurrent.filePaths, photos);
      h.expectFailedBar();
      expect(find.byKey(reanalyzeKey(draft.id)), findsOneWidget);

      h.base.ai.shouldFail = false;
      await h.tapBarPrimary(tester);
      h.expectDoneBar();
      await h.openFromBar(tester);
    },
  );
}
