import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/scanner/presentation/receipt_review_page.dart';

import 'acceptance_harness.dart';
import 'draft_harness.dart';
import 'gateway_harness.dart';

void main() {
  /// The review step of a 5-line receipt (barcode on line 1), opened from
  /// its draft with "Fortsetzen"; the Vorrat refuses writes.
  Future<DraftHarness> reviewWithFailingSave(WidgetTester tester) async {
    final h = DraftHarness();
    final base = e11Receipt('d1');
    final first = base.items.first;
    final receipt = base.updateItem(
      first.copyWith(
        matchedProduct: first.matchedProduct!.copyWith(
          barcode: '4000000000011',
        ),
      ),
    );
    h.drafts.seed(draftOf(receipt: receipt));
    h.base.inventory.saves = false;
    await h.pump(tester);
    await h.tapKey(tester, resumeKey('d1'));
    expect(find.byType(ReceiptReviewPage), findsOneWidget);
    return h;
  }

  testWidgets(
    'E10: a failed save keeps the review open with all changes, shows a '
    'retry, keeps the draft',
    (tester) async {
      final h = await reviewWithFailingSave(tester);
      h.base.controller(tester).updateQuantity('l1', 3);
      await tester.pumpAndSettle();
      final before = h.base.lines(tester);

      await h.tapKey(tester, saveButtonKey);

      expect(find.byType(ReceiptReviewPage), findsOneWidget);
      expect(h.base.lines(tester), before);
      expect(find.byKey(saveRetryKey), findsOneWidget);
      expect(h.drafts.current('u1'), hasLength(1));
      expect(h.drafts.finished, isEmpty);
      expect(h.base.feedbackBodies, isEmpty);
    },
  );

  testWidgets('E10: trying again saves the receipt once and ends the draft', (
    tester,
  ) async {
    final h = await reviewWithFailingSave(tester);
    await h.tapKey(tester, saveButtonKey);
    expect(find.byKey(saveRetryKey), findsOneWidget);

    h.base.inventory.saves = true;
    await h.tapKey(tester, saveRetryKey);

    expect(h.base.inventory.items, hasLength(5));
    expect(h.base.inventory.items.map((i) => i.name).toSet(), hasLength(5));
    expect(h.drafts.current('u1'), isEmpty);
    expect(h.base.feedbackBodies, hasLength(1));
  });

  testWidgets(
    'E10: closing the app after the failure: the hint shows and Fortsetzen '
    'brings all changes back',
    (tester) async {
      final h = await reviewWithFailingSave(tester);
      h.base.controller(tester).updateQuantity('l1', 3);
      await tester.pumpAndSettle();
      await h.tapKey(tester, saveButtonKey);
      final before = h.base.lines(tester);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byKey(hintKey), findsOneWidget);

      await h.tapKey(tester, resumeKey('d1'));
      expect(find.byType(ReceiptReviewPage), findsOneWidget);
      expect(h.base.lines(tester), before);
      expect(h.base.line(tester, 'l1').quantity, 3);

      h.base.inventory.saves = true;
      await h.tapKey(tester, saveButtonKey);
      expect(h.base.inventory.items, hasLength(5));
    },
  );
}
