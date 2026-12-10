import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Size;
import 'package:yamt/features/scanner/presentation/widgets/receipt_analysis_bar.dart';

import 'draft_harness.dart';

void main() {
  Future<DraftHarness> start(WidgetTester tester) async {
    final h = DraftHarness()..useScriptedAi = true;
    await h.pump(tester);
    return h;
  }

  Future<String> scan(WidgetTester tester, DraftHarness h) async {
    h.cameraResult = ['/p/rewe.jpg'];
    await h.tapKey(tester, DraftHarness.cameraButtonKey);
    return h.onlyCurrent.id;
  }

  testWidgets(
    'E20/E15: a bar is shown and I sign out: the bar is gone at once and '
    'Beleg öffnen cannot be reached',
    (tester) async {
      final h = await start(tester);
      await scan(tester, h);
      h.aiSucceeds(sampleReceipt());
      await h.settle(tester);
      h.expectDoneBar();

      await h.auth.signOut();
      await h.settle(tester);

      expect(h.bar, findsNothing);
      expect(find.byKey(ReceiptAnalysisBar.primaryActionKey), findsNothing);
    },
  );

  testWidgets(
    'E20/E15: a bar is shown and another account signs in: the bar is gone, '
    'the other account sees no hint, signing in again brings no bar but the '
    'hint of E6',
    (tester) async {
      final h = await start(tester);
      final id = await scan(tester, h);
      h.aiSucceeds(sampleReceipt());
      await h.settle(tester);
      h.expectDoneBar();

      h.auth.signIn('someone-else');
      await h.settle(tester);
      expect(h.bar, findsNothing);
      expect(find.byKey(hintKey), findsNothing);
      expect(h.drafts.current('u1'), hasLength(1));

      h.auth.signIn('u1');
      await h.settle(tester);
      expect(h.bar, findsNothing);
      expect(
        h.textInRow(id, 'Beleg von REWE, 08.12. noch nicht fertig'),
        findsOneWidget,
      );
      expect(find.byKey(resumeKey(id)), findsOneWidget);
    },
  );

  testWidgets(
    'E20/E15: my analysis ends after I signed out: no bar, the draft stays '
    'with me; signing in again shows no bar and the hint with Fortsetzen',
    (tester) async {
      final h = await start(tester);
      final id = await scan(tester, h);

      await h.auth.signOut();
      await h.settle(tester);
      h.aiSucceeds(sampleReceipt());
      await h.settle(tester);
      expect(h.bar, findsNothing);
      expect(h.drafts.current('u1'), hasLength(1));

      h.auth.signIn('u1');
      await h.settle(tester);
      expect(h.bar, findsNothing);
      expect(h.anyRowLoading, findsNothing);
      expect(
        h.textInRow(id, 'Beleg von REWE, 08.12. noch nicht fertig'),
        findsOneWidget,
      );
      expect(find.byKey(resumeKey(id)), findsOneWidget);
    },
  );

  testWidgets(
    'E20/E15: my analysis fails after another account signed in: that '
    'account sees no bar and no hint; my draft is noch nicht analysiert when '
    'I am back',
    (tester) async {
      final h = await start(tester);
      final id = await scan(tester, h);

      h.auth.signIn('someone-else');
      await h.settle(tester);
      h.aiFails();
      await h.settle(tester);
      expect(h.bar, findsNothing);
      expect(find.byKey(hintKey), findsNothing);
      expect(h.drafts.current('u1'), hasLength(1));

      h.auth.signIn('u1');
      await h.settle(tester);
      expect(h.bar, findsNothing);
      expect(
        h.textInRow(id, 'noch nicht analysiert'),
        findsOneWidget,
      );
      expect(find.byKey(reanalyzeKey(id)), findsOneWidget);
    },
  );

  testWidgets(
    'E20: the bar at text scale 2 on a 320 dp wide screen does not overflow',
    (tester) async {
      tester.view.physicalSize = const Size(320, 1600);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);

      final h = await start(tester);
      await scan(tester, h);
      h.aiSucceeds(sampleReceipt());
      await h.settle(tester);
      h.expectDoneBar();
      expect(tester.takeException(), isNull);

      // The failed bar too.
      await h.tapBarLater(tester);
      h.cameraResult = ['/p/edeka.jpg'];
      await h.tapKey(tester, DraftHarness.cameraButtonKey);
      h.aiFails(call: 1);
      await h.settle(tester);
      h.expectFailedBar();
      expect(tester.takeException(), isNull);
    },
  );
}
