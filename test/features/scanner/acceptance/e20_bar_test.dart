import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/scanner/presentation/receipt_review_page.dart';

import 'draft_harness.dart';

void main() {
  Future<DraftHarness> start(WidgetTester tester) async {
    final h = DraftHarness()..useScriptedAi = true;
    await h.pump(tester);
    return h;
  }

  /// Starts a scan from the Vorrat and returns the id of its draft.
  Future<String> scan(
    WidgetTester tester,
    DraftHarness h, {
    String path = '/p/rewe.jpg',
    Key? button,
  }) async {
    final before = h.drafts.current(h.uid).map((d) => d.id).toSet();
    h.cameraResult = [path];
    await h.tapKey(tester, button ?? DraftHarness.cameraButtonKey);
    return h.drafts.current(h.uid).firstWhere((d) => !before.contains(d.id)).id;
  }

  /// A scan whose analysis has succeeded; the bar shows.
  Future<String> scanDone(WidgetTester tester, DraftHarness h) async {
    final id = await scan(tester, h);
    h.aiSucceeds(sampleReceipt());
    await h.settle(tester);
    return id;
  }

  /// A scan whose analysis has failed; the bar shows.
  Future<String> scanFailed(WidgetTester tester, DraftHarness h) async {
    final id = await scan(tester, h);
    h.aiFails();
    await h.settle(tester);
    return id;
  }

  testWidgets(
    'E20: the analysis succeeds: Analyse ist fertig with Beleg öffnen and '
    'Später, the review step does not open by itself',
    (tester) async {
      final h = await start(tester);
      await scanDone(tester, h);

      h.expectDoneBar();
      expect(find.byType(ReceiptReviewPage), findsNothing);
      expect(find.byType(Dialog), findsNothing);
    },
  );

  testWidgets(
    'E20: Beleg öffnen opens the review step of that draft; the bar is gone',
    (tester) async {
      final h = await start(tester);
      await scanDone(tester, h);

      await h.openFromBar(tester);

      expect(h.bar, findsNothing);
      expect(h.base.lines(tester).map((l) => l.id), ['l1', 'l2', 'l3']);
      expect(find.textContaining('REWE'), findsWidgets);
    },
  );

  testWidgets(
    'E20: going back from the review step lands on the page where I tapped '
    'Beleg öffnen, unchanged',
    (tester) async {
      final h = await start(tester);
      await h.tapKey(tester, DraftHarness.openSecondKey);
      await tester.enterText(
        find.byKey(DraftHarness.secondFieldKey),
        'Einkaufsliste',
      );
      await scan(tester, h, button: DraftHarness.secondCameraKey);
      h.aiSucceeds(sampleReceipt());
      await h.settle(tester);
      await h.openFromBar(tester);

      await tester.tap(find.byType(BackButton));
      await h.settle(tester);

      expect(find.byType(ReceiptReviewPage), findsNothing);
      expect(find.text(DraftHarness.secondPageText), findsOneWidget);
      expect(find.text('Einkaufsliste'), findsOneWidget);
      expect(h.bar, findsNothing);
    },
  );

  testWidgets(
    'E20: going back from the review step lands in the dialog where I tapped '
    'Beleg öffnen',
    (tester) async {
      final h = await start(tester);
      await scan(tester, h);
      await h.tapKey(tester, DraftHarness.openDialogKey);
      h.aiSucceeds(sampleReceipt());
      await h.settle(tester);
      // The dialog does not hide the bar and the bar does not close it.
      expect(find.text(DraftHarness.dialogText), findsOneWidget);
      h.expectDoneBar();

      await h.openFromBar(tester);
      await tester.tap(find.byType(BackButton));
      await h.settle(tester);

      expect(find.byType(ReceiptReviewPage), findsNothing);
      expect(find.text(DraftHarness.dialogText), findsOneWidget);
      await h.tapKey(tester, DraftHarness.closeDialogKey);
      expect(find.text(DraftHarness.dialogText), findsNothing);
    },
  );

  testWidgets(
    'E20: going back from the review step lands in the sheet where I tapped '
    'Beleg öffnen',
    (tester) async {
      final h = await start(tester);
      h.drafts.seed(
        draftOf(id: 'd-old', receipt: sampleReceipt(draftId: 'd-old')),
      );
      await h.pump(tester);
      await scan(tester, h);
      await h.tapKey(tester, countLineKey);
      expect(find.byKey(rowKey('d-old')), findsOneWidget);
      h.aiSucceeds(sampleReceipt(store: 'Edeka'));
      await h.settle(tester);
      h.expectDoneBar();

      await h.openFromBar(tester);
      await tester.tap(find.byType(BackButton));
      await h.settle(tester);

      expect(find.byType(ReceiptReviewPage), findsNothing);
      expect(find.byKey(rowKey('d-old')), findsOneWidget);
    },
  );

  testWidgets('E20: Später: the bar is gone, the draft stays in the hint with '
      'Fortsetzen', (tester) async {
    final h = await start(tester);
    final id = await scanDone(tester, h);

    await h.tapBarLater(tester);

    expect(h.bar, findsNothing);
    expect(find.byType(ReceiptReviewPage), findsNothing);
    expect(find.byKey(resumeKey(id)), findsOneWidget);
    expect(h.drafts.current(h.uid), hasLength(1));
  });

  testWidgets(
    'E20: the analysis fails: Analyse fehlgeschlagen with Erneut '
    'analysieren and Später',
    (tester) async {
      final h = await start(tester);
      await scanFailed(tester, h);

      h.expectFailedBar();
      expect(find.byType(ReceiptReviewPage), findsNothing);
      expect(find.byType(Dialog), findsNothing);
    },
  );

  testWidgets(
    'E20: Erneut analysieren in the failed bar: the bar is gone, the '
    'analysis runs again without a dialog, the hint shows it',
    (tester) async {
      final h = await start(tester);
      final id = await scanFailed(tester, h);

      await h.tapBarPrimary(tester);

      expect(h.bar, findsNothing);
      expect(h.scripted.calls, hasLength(2));
      expect(h.scripted.calls.last.paths, h.onlyCurrent.filePaths);
      h.expectNoBlockingDialog();
      expect(h.rowLoading(id), findsOneWidget);
      expect(find.byKey(resumeKey(id)), findsNothing);

      // And it ends with its own bar.
      h.scripted.calls.last.succeed(sampleReceipt());
      await h.settle(tester);
      h.expectDoneBar();
    },
  );

  testWidgets(
    'E20: Später in the failed bar: the bar is gone, the draft stays as '
    'noch nicht analysiert',
    (tester) async {
      final h = await start(tester);
      final id = await scanFailed(tester, h);

      await h.tapBarLater(tester);

      expect(h.bar, findsNothing);
      expect(h.textInRow(id, 'noch nicht analysiert'), findsOneWidget);
      expect(find.byKey(reanalyzeKey(id)), findsOneWidget);
    },
  );

  testWidgets(
    'E20: Fortsetzen for that draft in the Vorrat hint: the bar is gone, the '
    'review step opens',
    (tester) async {
      final h = await start(tester);
      final id = await scanDone(tester, h);
      h.expectDoneBar();

      await h.tapKey(tester, resumeKey(id));

      expect(h.bar, findsNothing);
      expect(find.byType(ReceiptReviewPage), findsOneWidget);
    },
  );

  testWidgets(
    'E20: Erneut analysieren for that draft in the Vorrat hint: the bar is '
    'gone, the analysis runs again',
    (tester) async {
      final h = await start(tester);
      final id = await scanFailed(tester, h);
      h.expectFailedBar();

      await h.tapKey(tester, reanalyzeKey(id));

      expect(h.bar, findsNothing);
      expect(h.scripted.calls, hasLength(2));
      expect(h.rowLoading(id), findsOneWidget);
    },
  );

  testWidgets(
    'E20: Verwerfen for that draft in the Vorrat hint, confirmed: the bar is '
    'gone, the draft is gone',
    (tester) async {
      final h = await start(tester);
      final id = await scanDone(tester, h);
      h.expectDoneBar();

      await h.discardAndConfirm(tester, id);

      expect(h.bar, findsNothing);
      expect(h.drafts.current(h.uid), isEmpty);
    },
  );

  testWidgets('E20: Verwerfen cancelled: the bar stays', (tester) async {
    final h = await start(tester);
    final id = await scanDone(tester, h);

    await h.tapKey(tester, discardKey(id));
    await h.tapKey(tester, discardCancelKey);

    h.expectDoneBar();
    expect(h.drafts.current(h.uid), hasLength(1));
  });

  testWidgets(
    'E20: I do nothing, switch pages, wait: the bar stays and the app around '
    'it can be used',
    (tester) async {
      final h = await start(tester);
      await scanDone(tester, h);

      await tester.pump(const Duration(minutes: 2));
      h.expectDoneBar();

      await h.tapKey(tester, DraftHarness.openSecondKey);
      expect(find.text(DraftHarness.secondPageText), findsOneWidget);
      h.expectDoneBar();
      await h.tapKey(tester, DraftHarness.secondBackKey);
      h.expectDoneBar();
      await tester.pump(const Duration(minutes: 2));
      h.expectDoneBar();
      expect(find.byType(Dialog), findsNothing);
    },
  );

  testWidgets(
    'E20: I left the page where I started the scan before the analysis '
    'ended: the bar still shows when it ends',
    (tester) async {
      final h = await start(tester);
      await h.tapKey(tester, DraftHarness.openSecondKey);
      await scan(tester, h, button: DraftHarness.secondCameraKey);
      expect(find.text(DraftHarness.secondPageText), findsOneWidget);

      // The page where the scan started is closed while the analysis runs.
      await h.tapKey(tester, DraftHarness.secondBackKey);
      expect(find.text(DraftHarness.secondPageText), findsNothing);
      expect(h.bar, findsNothing);

      h.aiSucceeds(sampleReceipt());
      await h.settle(tester);

      expect(tester.takeException(), isNull);
      h.expectDoneBar();
      await h.openFromBar(tester);
      expect(h.base.lines(tester).map((l) => l.id), ['l1', 'l2', 'l3']);
    },
  );

  testWidgets(
    'E20: the same for a failed analysis: the page was closed, the failed '
    'bar still shows',
    (tester) async {
      final h = await start(tester);
      await h.tapKey(tester, DraftHarness.openSecondKey);
      await scan(tester, h, button: DraftHarness.secondCameraKey);
      await h.tapKey(tester, DraftHarness.secondBackKey);

      h.aiFails();
      await h.settle(tester);

      expect(tester.takeException(), isNull);
      h.expectFailedBar();
    },
  );

  testWidgets(
    'E20: I am on another page when the analysis ends: the bar shows there',
    (tester) async {
      final h = await start(tester);
      await scan(tester, h);
      await h.tapKey(tester, DraftHarness.openSecondKey);

      h.aiSucceeds(sampleReceipt());
      await h.settle(tester);

      expect(find.text(DraftHarness.secondPageText), findsOneWidget);
      h.expectDoneBar();
    },
  );

  testWidgets(
    'E20: the analysis ends while yamt is in the background: the bar is '
    'there when I come back',
    (tester) async {
      final h = await start(tester);
      await scan(tester, h);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      h.aiSucceeds(sampleReceipt());
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await h.settle(tester);

      h.expectDoneBar();
    },
  );

  testWidgets(
    'E20: the app was closed during the analysis: no bar at the next start, '
    'only the hint noch nicht analysiert',
    (tester) async {
      final h = await start(tester);
      final id = await scan(tester, h);

      await h.pump(tester);

      expect(h.bar, findsNothing);
      expect(h.textInRow(id, 'noch nicht analysiert'), findsOneWidget);
    },
  );

  testWidgets(
    'E20: two analyses end close together: their bars come one after the '
    'other, the second once the first is closed',
    (tester) async {
      final h = await start(tester);
      await scan(tester, h);
      await scan(tester, h, path: '/p/edeka.jpg');

      h.scripted.of('/p/rewe.jpg').succeed(sampleReceipt());
      h.scripted.of('/p/edeka.jpg').succeed(
        sampleReceipt(id: 'receipt-2', store: 'Edeka'),
      );
      await h.settle(tester);

      expect(h.bar, findsOneWidget);
      h.expectDoneBar();
      await h.tapBarLater(tester);

      expect(h.bar, findsOneWidget);
      h.expectDoneBar();
      await h.tapBarLater(tester);

      expect(h.bar, findsNothing);
      expect(h.drafts.current(h.uid), hasLength(2));
    },
  );

  testWidgets(
    'E20: the draft was discarded during the analysis: no bar for it',
    (tester) async {
      final h = await start(tester);
      final id = await scan(tester, h);
      await h.discardAndConfirm(tester, id);

      h.aiSucceeds(sampleReceipt());
      await h.settle(tester);
      expect(h.bar, findsNothing);

      // The same for a failure.
      final second = await scan(tester, h, path: '/p/b.jpg');
      await h.discardAndConfirm(tester, second);
      h.scripted.of('/p/b.jpg').fail();
      await h.settle(tester);
      expect(h.bar, findsNothing);
    },
  );

  testWidgets(
    'E20: the bar of another draft is shown and I act on this draft in the '
    'Vorrat: the other bar stays',
    (tester) async {
      final h = await start(tester);
      final rewe = await scan(tester, h);
      final edeka = await scan(tester, h, path: '/p/edeka.jpg');
      h.scripted.of('/p/rewe.jpg').succeed(sampleReceipt());
      await h.settle(tester);
      h.expectDoneBar();

      // Discard the Edeka draft, which is still being analysed.
      await h.tapKey(tester, countLineKey);
      await h.discardAndConfirm(tester, edeka);

      expect(h.drafts.current(h.uid).map((d) => d.id), [rewe]);
      h.expectDoneBar();
    },
  );

  testWidgets('E20: the bar is not a dialog: the Vorrat stays tappable', (
    tester,
  ) async {
    final h = await start(tester);
    await scanDone(tester, h);

    expect(find.byType(Dialog), findsNothing);
    await h.tapKey(tester, DraftHarness.openDialogKey);
    expect(find.text(DraftHarness.dialogText), findsOneWidget);
    h.expectDoneBar();
  });
}
