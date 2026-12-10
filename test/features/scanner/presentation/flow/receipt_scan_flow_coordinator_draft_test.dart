import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/scanner/presentation/receipt_review_page.dart';

import '../../acceptance/draft_harness.dart';

void main() {
  Future<DraftHarness> start(WidgetTester tester) async {
    final h = DraftHarness();
    h.base.aiReads(lines: [(id: 'l1', raw: 'Bananen Lose MT', name: null)]);
    h.drafts.seed(draftOf());
    await h.pump(tester);
    return h;
  }

  testWidgets(
    'a cancelled analysis that finishes late cannot replace the later run',
    (tester) async {
      final h = await start(tester);
      final late = Completer<void>();
      h.base.ai.gate = late.future;
      h.base.aiReads(
        lines: [(id: 'a1', raw: 'Zeile aus Lauf A', name: null)],
        store: 'Lauf A',
      );
      await tester.tap(find.byKey(reanalyzeKey('d1')));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.tap(find.byKey(cancelAnalysisKey));
      await tester.pumpAndSettle();

      h.base.ai.gate = null;
      h.base.aiReads(
        lines: [(id: 'b1', raw: 'Zeile aus Lauf B', name: null)],
        store: 'Lauf B',
      );
      await h.tapKey(tester, reanalyzeKey('d1'));
      expect(find.byType(ReceiptReviewPage), findsOneWidget);
      h.base.controller(tester).updateStoreName('Lauf B geprüft');
      await tester.pumpAndSettle();

      late.complete();
      await tester.pumpAndSettle();

      final kept = h.drafts.current('u1').single.receipt!;
      expect(kept.storeName, 'Lauf B geprüft');
      expect(kept.items.single.id, 'b1');
    },
  );

  testWidgets('a draft that cannot keep the analysis still opens the review', (
    tester,
  ) async {
    final h = await start(tester);
    h.drafts.failSaveAnalysis = true;

    await h.tapKey(tester, reanalyzeKey('d1'));

    expect(find.byType(ReceiptReviewPage), findsOneWidget);
    expect(h.base.lines(tester).single.id, 'l1');
  });
}
