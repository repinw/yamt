import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show CircularProgressIndicator;
import 'package:yamt/features/scanner/presentation/receipt_review_page.dart';

import 'draft_harness.dart';

void main() {
  Future<DraftHarness> start(WidgetTester tester) async {
    final h = DraftHarness()..useScriptedAi = true;
    await h.pump(tester);
    return h;
  }

  /// While the analysis runs: no dialog, the app is usable (I leave the page
  /// and come back), and when the analysis ends the review step does not open
  /// by itself.
  Future<void> expectUsableAndNoAutoOpen(
    WidgetTester tester,
    DraftHarness h,
  ) async {
    h.expectNoBlockingDialog();
    expect(find.byType(ReceiptReviewPage), findsNothing);

    // Keep using the app: leave the page, open another one, come back.
    await h.tapKey(tester, DraftHarness.secondBackKey);
    expect(find.text(DraftHarness.secondPageText), findsNothing);
    await h.tapKey(tester, DraftHarness.openSecondKey);
    expect(find.text(DraftHarness.secondPageText), findsOneWidget);
    h
      ..expectNoBlockingDialog()
      ..aiSucceeds(sampleReceipt());
    await h.settle(tester);
    expect(find.byType(ReceiptReviewPage), findsNothing);
    h.expectNoBlockingDialog();
  }

  testWidgets(
    'E18: camera, 1 page: back on the page where I started the scan, no '
    'blocking dialog',
    (tester) async {
      final h = await start(tester);
      await h.tapKey(tester, DraftHarness.openSecondKey);
      h.cameraResult = ['/photos/a.jpg'];
      await h.tapKey(tester, DraftHarness.secondCameraKey);

      expect(h.scripted.calls, hasLength(1));
      expect(find.text(DraftHarness.secondPageText), findsOneWidget);
      await expectUsableAndNoAutoOpen(tester, h);
    },
  );

  testWidgets('E18: camera, 3 pages: same', (tester) async {
    final h = await start(tester);
    await h.tapKey(tester, DraftHarness.openSecondKey);
    h.cameraResult = ['/p/1.jpg', '/p/2.jpg', '/p/3.jpg'];
    await h.tapKey(tester, DraftHarness.secondCameraKey);

    expect(h.scripted.calls.single.paths, ['/p/1.jpg', '/p/2.jpg', '/p/3.jpg']);
    expect(find.text(DraftHarness.secondPageText), findsOneWidget);
    await expectUsableAndNoAutoOpen(tester, h);
  });

  testWidgets('E18: file picker, one PDF: same', (tester) async {
    final h = await start(tester);
    await h.tapKey(tester, DraftHarness.openSecondKey);
    h.filesResult = ['/docs/beleg.pdf'];
    await h.tapKey(tester, DraftHarness.secondFilesKey);

    expect(h.scripted.calls.single.paths, ['/docs/beleg.pdf']);
    expect(find.text(DraftHarness.secondPageText), findsOneWidget);
    await expectUsableAndNoAutoOpen(tester, h);
  });

  testWidgets(
    'E18: shared from another app: I am in the Vorrat, the hint shows the '
    'draft as being analysed, no blocking dialog',
    (tester) async {
      final h = await start(tester);
      // The share arrives while I am on another page.
      await h.tapKey(tester, DraftHarness.openSecondKey);
      h.sharedPaths = ['/shared/beleg.pdf'];
      await h.tapKey(tester, DraftHarness.secondSharedKey);

      expect(find.text(DraftHarness.secondPageText), findsNothing);
      expect(find.byKey(hintKey), findsOneWidget);
      expect(
        h.textInRow(
          h.onlyCurrent.id,
          'Beleg vom 09.12., 14:30 wird analysiert …',
        ),
        findsOneWidget,
      );
      expect(h.rowLoading(h.onlyCurrent.id), findsOneWidget);
      h.expectNoBlockingDialog();
      expect(find.byType(ReceiptReviewPage), findsNothing);

      h.aiSucceeds(sampleReceipt());
      await h.settle(tester);
      expect(find.byType(ReceiptReviewPage), findsNothing);
      h.expectDoneBar();
    },
  );

  testWidgets(
    'E18: the app keeps working while it runs: a dialog of my own opens and '
    'closes',
    (tester) async {
      final h = await start(tester);
      h.cameraResult = ['/photos/a.jpg'];
      await h.tapKey(tester, DraftHarness.cameraButtonKey);
      h.expectNoBlockingDialog();

      await h.tapKey(tester, DraftHarness.openDialogKey);
      expect(find.text(DraftHarness.dialogText), findsOneWidget);
      await h.tapKey(tester, DraftHarness.closeDialogKey);
      expect(find.text(DraftHarness.dialogText), findsNothing);

      h.aiFails();
      await h.settle(tester);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    },
  );
}
