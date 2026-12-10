import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/scanner/presentation/receipt_review_page.dart';

import 'draft_harness.dart';

void main() {
  /// Scan (first analysis, call 0), sign out and in again, tap "Erneut
  /// analysieren" (second analysis, call 1). Both run now.
  Future<({DraftHarness h, String id})> twoRuns(WidgetTester tester) async {
    final h = DraftHarness()..useScriptedAi = true;
    await h.pump(tester);
    h.cameraResult = ['/p/rewe.jpg'];
    await h.tapKey(tester, DraftHarness.cameraButtonKey);
    final id = h.onlyCurrent.id;

    await h.auth.signOut();
    await h.settle(tester);
    h.auth.signIn('u1');
    await h.settle(tester);
    expect(find.byKey(reanalyzeKey(id)), findsOneWidget);

    await h.tapKey(tester, reanalyzeKey(id));
    expect(h.scripted.calls, hasLength(2));
    expect(h.rowLoading(id), findsOneWidget);
    return (h: h, id: id);
  }

  testWidgets(
    'E4/E20: the older analysis succeeds first: no bar, no result from it, '
    'the loading circle stays; the newer one brings the bar and Beleg öffnen '
    'opens the newer result',
    (tester) async {
      final (:h, :id) = await twoRuns(tester);

      h.aiSucceeds(sampleReceipt(draftId: id, store: 'ALT-LADEN'));
      await h.settle(tester);

      expect(h.bar, findsNothing);
      expect(h.rowLoading(id), findsOneWidget);
      expect(find.byType(ReceiptReviewPage), findsNothing);

      h.aiSucceeds(sampleReceipt(draftId: id, store: 'NEU-LADEN'), call: 1);
      await h.settle(tester);

      h.expectDoneBar();
      expect(h.rowLoading(id), findsNothing);
      await h.openFromBar(tester);
      expect(find.textContaining('NEU-LADEN'), findsWidgets);
      expect(find.textContaining('ALT-LADEN'), findsNothing);
    },
  );

  testWidgets(
    'E4/E20: the older analysis fails first: no Analyse fehlgeschlagen bar, '
    'the newer one goes on; its end brings the bar',
    (tester) async {
      final (:h, :id) = await twoRuns(tester);

      h.aiFails();
      await h.settle(tester);

      expect(h.bar, findsNothing);
      expect(h.rowLoading(id), findsOneWidget);
      expect(find.byKey(reanalyzeKey(id)), findsNothing);

      h.aiSucceeds(sampleReceipt(draftId: id, store: 'NEU-LADEN'), call: 1);
      await h.settle(tester);

      h.expectDoneBar();
      await h.openFromBar(tester);
      expect(find.textContaining('NEU-LADEN'), findsWidgets);
    },
  );

  testWidgets(
    'E4/E20: the older analysis ends first, then the newer one fails: only '
    'the failed bar of the newer one shows',
    (tester) async {
      final (:h, :id) = await twoRuns(tester);

      h.aiSucceeds(sampleReceipt(draftId: id, store: 'ALT-LADEN'));
      await h.settle(tester);
      expect(h.bar, findsNothing);

      h.aiFails(call: 1);
      await h.settle(tester);

      h.expectFailedBar();
    },
  );
}
