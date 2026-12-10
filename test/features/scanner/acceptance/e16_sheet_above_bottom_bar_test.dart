import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/scanner/presentation/receipt_review_page.dart';

import 'draft_harness.dart';

void main() {
  Future<DraftHarness> openList(WidgetTester tester, int count) async {
    // A phone-sized screen, so that 10 entries do not fit.
    tester.view.physicalSize = const Size(400, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final h = DraftHarness()..bottomBar = true;
    for (var i = 1; i <= count; i++) {
      h.drafts.seed(
        draftOf(
          id: 'd$i',
          takenAt: DateTime(2026, 12, 1 + i),
          receipt: sampleReceipt(draftId: 'd$i', store: 'Laden $i'),
        ),
      );
    }
    await h.pump(tester);
    await h.tapKey(tester, countLineKey);
    return h;
  }

  /// Taps "Fortsetzen" of [id]; the review step opens only if the tap reached
  /// the button, that is if nothing (the bottom bar) lies on top of it.
  Future<void> expectReachable(
    WidgetTester tester,
    DraftHarness h,
    String id,
  ) async {
    await tester.scrollUntilVisible(
      find.byKey(resumeKey(id)),
      100,
      scrollable: find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(resumeKey(id)));
    await tester.pumpAndSettle();
    expect(find.byType(ReceiptReviewPage), findsOneWidget);
    expect(find.textContaining('Laden ${id.substring(1)}'), findsWidgets);
  }

  testWidgets('E16: 2 drafts: the sheet covers the bottom bar, handle shown', (
    tester,
  ) async {
    final h = await openList(tester, 2);

    final sheet = tester.getRect(find.byType(BottomSheet));
    final bar = tester.getRect(find.byKey(bottomBarKey));
    expect(
      sheet.bottom,
      greaterThanOrEqualTo(bar.bottom),
      reason: 'the sheet reaches over the bottom bar to the screen edge',
    );
    expect(
      find.byWidgetPredicate((w) => w.runtimeType.toString() == '_DragHandle'),
      findsOneWidget,
      reason: 'the sheet shows the drag handle',
    );
    for (final id in ['d1', 'd2']) {
      expect(find.byKey(resumeKey(id)), findsOneWidget);
      expect(find.byKey(discardKey(id)), findsOneWidget);
    }
    await expectReachable(tester, h, 'd2');
  });

  testWidgets('E16: 3 drafts: all 3 entries reachable', (tester) async {
    final h = await openList(tester, 3);
    for (final id in ['d1', 'd2', 'd3']) {
      expect(find.byKey(rowKey(id)), findsOneWidget);
    }
    await expectReachable(tester, h, 'd3');
  });

  testWidgets('E16: 10 drafts: the list scrolls, the last entry is reachable', (
    tester,
  ) async {
    final h = await openList(tester, 10);
    expect(
      find.byWidgetPredicate((w) => w.runtimeType.toString() == '_DragHandle'),
      findsOneWidget,
    );
    await expectReachable(tester, h, 'd10');
  });
}
