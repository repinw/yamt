import 'package:flutter_test/flutter_test.dart';

import 'draft_harness.dart';

void main() {
  Future<DraftHarness> start(WidgetTester tester) async {
    final h = DraftHarness()..useScriptedAi = true;
    await h.pump(tester);
    return h;
  }

  Future<String> scan(
    WidgetTester tester,
    DraftHarness h,
    String path,
  ) async {
    final before = h.drafts.current(h.uid).map((d) => d.id).toSet();
    h.cameraResult = [path];
    await h.tapKey(tester, DraftHarness.cameraButtonKey);
    return h.drafts.current(h.uid).firstWhere((d) => !before.contains(d.id)).id;
  }

  testWidgets(
    'E21: a second receipt can be scanned while one is analysed: its own '
    'draft, analysed on its own, both shown as in E19',
    (tester) async {
      final h = await start(tester);
      final rewe = await scan(tester, h, '/p/rewe.jpg');
      final edeka = await scan(tester, h, '/p/edeka.jpg');

      // The second scan did not wait for the first analysis.
      expect(h.cameraCalls, 2);
      expect(h.scripted.calls, hasLength(2));
      expect(h.scripted.running, hasLength(2));
      expect(rewe, isNot(edeka));
      final drafts = {for (final d in h.drafts.current(h.uid)) d.id: d};
      expect(drafts[rewe]!.filePaths, ['/p/rewe.jpg']);
      expect(drafts[edeka]!.filePaths, ['/p/edeka.jpg']);
      expect(h.scripted.of('/p/rewe.jpg').paths, ['/p/rewe.jpg']);
      expect(h.scripted.of('/p/edeka.jpg').paths, ['/p/edeka.jpg']);

      expect(find.text('2 Belege noch nicht fertig'), findsOneWidget);
      expect(h.hintLoading, findsOneWidget);
      h.expectNoBlockingDialog();
      await h.tapKey(tester, countLineKey);
      expect(h.textInRow(rewe, 'wird analysiert …'), findsOneWidget);
      expect(h.textInRow(edeka, 'wird analysiert …'), findsOneWidget);
    },
  );

  testWidgets(
    'E21: the REWE analysis fails, the Edeka analysis succeeds: Analyse '
    'fehlgeschlagen first, Analyse ist fertig after it, one after the other',
    (tester) async {
      final h = await start(tester);
      await scan(tester, h, '/p/rewe.jpg');
      final edeka = await scan(tester, h, '/p/edeka.jpg');

      h.scripted.of('/p/rewe.jpg').fail();
      h.scripted
          .of('/p/edeka.jpg')
          .succeed(sampleReceipt(id: 'receipt-2', store: 'Edeka'));
      await h.settle(tester);

      expect(h.bar, findsOneWidget);
      h.expectFailedBar();
      await h.tapBarLater(tester);

      expect(h.bar, findsOneWidget);
      h.expectDoneBar();
      await h.openFromBar(tester);
      expect(find.textContaining('Edeka'), findsWidgets);
      expect(h.drafts.current(h.uid).map((d) => d.id), contains(edeka));
    },
  );

  testWidgets(
    'E21: I discard the REWE draft while both run: only the REWE analysis '
    'stops, the Edeka analysis goes on and ends with its bar',
    (tester) async {
      final h = await start(tester);
      final rewe = await scan(tester, h, '/p/rewe.jpg');
      final edeka = await scan(tester, h, '/p/edeka.jpg');

      await h.tapKey(tester, countLineKey);
      await h.discardAndConfirm(tester, rewe);

      expect(h.drafts.discarded, [rewe]);
      expect(h.drafts.current(h.uid).map((d) => d.id), [edeka]);
      expect(h.rowLoading(edeka), findsOneWidget);

      // The stopped analysis brings nothing back and shows no bar.
      h.scripted.of('/p/rewe.jpg').succeed(sampleReceipt());
      await h.settle(tester);
      expect(h.bar, findsNothing);
      expect(h.drafts.current(h.uid).map((d) => d.id), [edeka]);

      h.scripted
          .of('/p/edeka.jpg')
          .succeed(sampleReceipt(id: 'receipt-2', store: 'Edeka'));
      await h.settle(tester);
      h.expectDoneBar();
      await h.openFromBar(tester);
      expect(find.textContaining('Edeka'), findsWidgets);
    },
  );
}
