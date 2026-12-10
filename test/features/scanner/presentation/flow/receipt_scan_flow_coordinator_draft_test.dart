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

  testWidgets('a draft that cannot keep the analysis still opens the review '
      'from the bar', (tester) async {
    final h = await start(tester);
    h.drafts.failSaveAnalysis = true;

    await h.tapKey(tester, reanalyzeKey('d1'));

    expect(find.byType(ReceiptReviewPage), findsNothing);
    h.expectDoneBar();
    await h.openFromBar(tester);
    expect(h.base.lines(tester).single.id, 'l1');
  });
}
