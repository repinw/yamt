import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'draft_harness.dart';

void main() {
  Future<DraftHarness> start(WidgetTester tester) async {
    final h = DraftHarness();
    h.base.aiReads(lines: [(id: 'l1', raw: 'Bananen Lose MT', name: null)]);
    await h.pump(tester);
    return h;
  }

  /// Holds the AI open so the test sees the state during the analysis.
  Completer<void> holdAnalysis(DraftHarness h) {
    final gate = Completer<void>();
    h.base.ai.gate = gate.future;
    return gate;
  }

  Future<void> release(WidgetTester tester, Completer<void> gate) async {
    gate.complete();
    await tester.pumpAndSettle();
  }

  testWidgets(
    'E1: camera, 1 page: a draft with that photo exists during the analysis',
    (tester) async {
      final h = await start(tester);
      h.cameraResult = ['/photos/a.jpg'];
      final gate = holdAnalysis(h);
      await tester.tap(find.byKey(DraftHarness.cameraButtonKey));
      await tester.pump();
      await tester.pump();

      expect(h.base.ai.parsedPathsHistory, isNotEmpty);
      expect(h.onlyCurrent.filePaths, ['/photos/a.jpg']);
      await release(tester, gate);
    },
  );

  testWidgets('E1: the analysis does not start before the draft exists', (
    tester,
  ) async {
    final h = await start(tester);
    h.cameraResult = ['/photos/a.jpg'];
    h.drafts.holdCreate = Completer<void>();
    await tester.tap(find.byKey(DraftHarness.cameraButtonKey));
    await tester.pump();
    await tester.pump();
    expect(h.base.ai.parsedPathsHistory, isEmpty);

    h.drafts.holdCreate!.complete();
    await tester.pumpAndSettle();
    expect(h.base.ai.parsedPathsHistory, hasLength(1));
    expect(h.onlyCurrent.filePaths, ['/photos/a.jpg']);
  });

  testWidgets('E1: camera, 3 pages: one draft with all 3 photos in order', (
    tester,
  ) async {
    final h = await start(tester);
    h.cameraResult = ['/p/1.jpg', '/p/2.jpg', '/p/3.jpg'];
    final gate = holdAnalysis(h);
    await tester.tap(find.byKey(DraftHarness.cameraButtonKey));
    await tester.pump();
    await tester.pump();

    expect(h.onlyCurrent.filePaths, ['/p/1.jpg', '/p/2.jpg', '/p/3.jpg']);
    await release(tester, gate);
  });

  testWidgets('E1: file picker, one PDF: a draft with that PDF exists', (
    tester,
  ) async {
    final h = await start(tester);
    h.filesResult = ['/docs/beleg.pdf'];
    final gate = holdAnalysis(h);
    await tester.tap(find.byKey(DraftHarness.filesButtonKey));
    await tester.pump();
    await tester.pump();

    expect(h.onlyCurrent.filePaths, ['/docs/beleg.pdf']);
    await release(tester, gate);
  });

  testWidgets('E1: file picker, 2 images: one draft with both images', (
    tester,
  ) async {
    final h = await start(tester);
    h.filesResult = ['/docs/a.png', '/docs/b.png'];
    final gate = holdAnalysis(h);
    await tester.tap(find.byKey(DraftHarness.filesButtonKey));
    await tester.pump();
    await tester.pump();

    expect(h.onlyCurrent.filePaths, ['/docs/a.png', '/docs/b.png']);
    await release(tester, gate);
  });

  testWidgets(
    'E1: shared from another app: a draft exists during the analysis',
    (tester) async {
      final h = await start(tester);
      h.sharedPaths = ['/shared/beleg.pdf'];
      final gate = holdAnalysis(h);
      await tester.tap(find.byKey(DraftHarness.sharedButtonKey));
      await tester.pump();
      await tester.pump();

      expect(h.onlyCurrent.filePaths, ['/shared/beleg.pdf']);
      // The app may be closed now: the draft is already in the store.
      expect(h.drafts.discarded, isEmpty);
      await release(tester, gate);
    },
  );

  testWidgets('E1: camera cancelled: no draft, no analysis', (tester) async {
    final h = await start(tester);
    h.cameraResult = null;
    await tester.tap(find.byKey(DraftHarness.cameraButtonKey));
    await tester.pumpAndSettle();

    expect(h.drafts.current(h.uid), isEmpty);
    expect(h.base.ai.parsedPathsHistory, isEmpty);
  });

  testWidgets('E1: file picker cancelled: no draft, no analysis', (
    tester,
  ) async {
    final h = await start(tester);
    h.filesResult = [];
    await tester.tap(find.byKey(DraftHarness.filesButtonKey));
    await tester.pumpAndSettle();

    expect(h.drafts.current(h.uid), isEmpty);
    expect(h.base.ai.parsedPathsHistory, isEmpty);
  });
}
