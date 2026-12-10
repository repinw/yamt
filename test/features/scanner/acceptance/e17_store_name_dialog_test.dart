import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/scanner/presentation/receipt_review_page.dart';

import 'draft_harness.dart';

void main() {
  /// The review step of a receipt of the store "REWE" (resumed draft).
  Future<DraftHarness> reviewOfRewe(WidgetTester tester) async {
    final h = DraftHarness();
    h.drafts.seed(draftOf(receipt: sampleReceipt(draftId: 'd1')));
    await h.pump(tester);
    await h.tapKey(tester, resumeKey('d1'));
    expect(find.byType(ReceiptReviewPage), findsOneWidget);
    return h;
  }

  Future<void> openDialog(WidgetTester tester) async {
    await tester.tap(find.text('REWE'));
    await tester.pumpAndSettle();
    expect(find.text('Händler anpassen'), findsOneWidget);
  }

  /// The dialog is gone, the review step is intact and the store is [store].
  void expectBack(WidgetTester tester, DraftHarness h, String store) {
    expect(tester.takeException(), isNull);
    expect(find.text('Händler anpassen'), findsNothing);
    expect(find.byType(ReceiptReviewPage), findsOneWidget);
    expect(find.text(store), findsOneWidget);
    expect(h.base.lines(tester), hasLength(3));
  }

  testWidgets('E17: Abbrechen closes the dialog, the store stays REWE', (
    tester,
  ) async {
    final h = await reviewOfRewe(tester);
    await openDialog(tester);
    await tester.tap(find.text('Abbrechen'));
    await tester.pumpAndSettle();
    expectBack(tester, h, 'REWE');
  });

  testWidgets('E17: typing Edeka, then Abbrechen: the store stays REWE', (
    tester,
  ) async {
    final h = await reviewOfRewe(tester);
    await openDialog(tester);
    await tester.enterText(find.byType(TextField), 'Edeka');
    await tester.pump();
    await tester.tap(find.text('Abbrechen'));
    await tester.pumpAndSettle();
    expectBack(tester, h, 'REWE');
    expect(find.text('Edeka'), findsNothing);
  });

  testWidgets('E17: tapping outside the dialog closes it', (tester) async {
    final h = await reviewOfRewe(tester);
    await openDialog(tester);
    await tester.tapAt(const Offset(2, 2));
    await tester.pumpAndSettle();
    expectBack(tester, h, 'REWE');
  });

  testWidgets('E17: the system back gesture closes the dialog only', (
    tester,
  ) async {
    final h = await reviewOfRewe(tester);
    await openDialog(tester);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expectBack(tester, h, 'REWE');
  });

  testWidgets('E17: typing Edeka and Speichern: the store is Edeka, kept', (
    tester,
  ) async {
    final h = await reviewOfRewe(tester);
    await openDialog(tester);
    await tester.enterText(find.byType(TextField), 'Edeka');
    await tester.pump();
    await tester.tap(find.text('Speichern'));
    await tester.pumpAndSettle();
    expectBack(tester, h, 'Edeka');
    expect(find.text('REWE'), findsNothing);
    await tester.pumpAndSettle();
    expect(h.drafts.current('u1').single.receipt!.storeName, 'Edeka');
  });

  testWidgets('E17: opening again after closing, then closing: no error', (
    tester,
  ) async {
    final h = await reviewOfRewe(tester);
    await openDialog(tester);
    await tester.tap(find.text('Abbrechen'));
    await tester.pumpAndSettle();
    expectBack(tester, h, 'REWE');

    await openDialog(tester);
    await tester.tap(find.text('Abbrechen'));
    await tester.pumpAndSettle();
    expectBack(tester, h, 'REWE');
  });
}
