import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/scanner/domain/models/receipt_draft.dart';
import 'package:yamt/features/scanner/presentation/receipt_review_page.dart';

import 'draft_harness.dart';

void main() {
  Future<DraftHarness> start(
    WidgetTester tester,
    List<ReceiptDraft> drafts,
  ) async {
    final h = DraftHarness();
    drafts.forEach(h.drafts.seed);
    await h.pump(tester);
    return h;
  }

  final rewe = draftOf(
    id: 'd-rewe',
    receipt: sampleReceipt(draftId: 'd-rewe'),
  );
  final edeka = draftOf(
    id: 'd-edeka',
    receipt: sampleReceipt(
      draftId: 'd-edeka',
      id: 'receipt-2',
      store: 'Edeka',
      dateTime: DateTime(2026, 12, 9),
    ),
  );
  final third = draftOf(
    id: 'd-lidl',
    receipt: sampleReceipt(
      draftId: 'd-lidl',
      id: 'receipt-3',
      store: 'Lidl',
      dateTime: DateTime(2026, 12, 7),
    ),
  );

  testWidgets('E6: no draft: no hint', (tester) async {
    await start(tester, []);
    expect(find.byKey(hintKey), findsNothing);
    expect(find.byKey(countLineKey), findsNothing);
    expect(find.text('Fortsetzen'), findsNothing);
  });

  testWidgets('E6: 1 draft: store and date, Fortsetzen and Verwerfen', (
    tester,
  ) async {
    final h = await start(tester, [rewe]);
    expect(find.byKey(hintKey), findsOneWidget);
    expect(
      h.textInRow('d-rewe', 'Beleg von REWE, 08.12. noch nicht fertig'),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(resumeKey('d-rewe')),
        matching: find.text('Fortsetzen'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(discardKey('d-rewe')),
        matching: find.text('Verwerfen'),
      ),
      findsOneWidget,
    );
    expect(find.byKey(reanalyzeKey('d-rewe')), findsNothing);
  });

  testWidgets(
    'E6: 1 draft without analysis: taken time, Erneut analysieren and '
    'Verwerfen',
    (tester) async {
      final h = await start(tester, [
        draftOf(id: 'd-raw', takenAt: DateTime(2026, 12, 9, 14, 30)),
      ]);
      expect(
        h.textInRow('d-raw', 'Beleg vom 09.12., 14:30 noch nicht analysiert'),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(reanalyzeKey('d-raw')),
          matching: find.text('Erneut analysieren'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(discardKey('d-raw')),
          matching: find.text('Verwerfen'),
        ),
        findsOneWidget,
      );
      expect(find.byKey(resumeKey('d-raw')), findsNothing);
    },
  );

  testWidgets('E6: 2 drafts: one line, tapping it opens a list of both', (
    tester,
  ) async {
    final h = await start(tester, [rewe, edeka]);
    expect(find.text('2 Belege noch nicht fertig'), findsOneWidget);
    expect(find.byKey(hintKey), findsNothing);

    await h.tapKey(tester, countLineKey);

    expect(
      h.textInRow('d-rewe', 'Beleg von REWE, 08.12. noch nicht fertig'),
      findsOneWidget,
    );
    expect(
      h.textInRow('d-edeka', 'Beleg von Edeka, 09.12. noch nicht fertig'),
      findsOneWidget,
    );
    for (final id in ['d-rewe', 'd-edeka']) {
      expect(find.byKey(resumeKey(id)), findsOneWidget);
      expect(find.byKey(discardKey(id)), findsOneWidget);
    }
  });

  testWidgets('E6: 3 drafts: one line, the list shows all 3', (tester) async {
    final h = await start(tester, [rewe, edeka, third]);
    expect(find.text('3 Belege noch nicht fertig'), findsOneWidget);

    await h.tapKey(tester, countLineKey);

    for (final id in ['d-rewe', 'd-edeka', 'd-lidl']) {
      expect(find.byKey(rowKey(id)), findsOneWidget);
    }
  });

  testWidgets(
    'E6: in the list an unanalyzed draft reads as the single hint would',
    (tester) async {
      final h = await start(tester, [
        rewe,
        draftOf(id: 'd-raw', takenAt: DateTime(2026, 12, 9, 14, 30)),
      ]);
      await h.tapKey(tester, countLineKey);

      expect(
        h.textInRow('d-raw', 'Beleg vom 09.12., 14:30 noch nicht analysiert'),
        findsOneWidget,
      );
      expect(find.byKey(reanalyzeKey('d-raw')), findsOneWidget);
    },
  );

  testWidgets(
    'E6: Fortsetzen from the list opens the review step of that draft',
    (tester) async {
      final h = await start(tester, [rewe, edeka]);
      await h.tapKey(tester, countLineKey);
      await h.tapKey(tester, resumeKey('d-edeka'));

      expect(find.byType(ReceiptReviewPage), findsOneWidget);
      expect(h.base.lines(tester), edeka.receipt!.items);
      expect(find.textContaining('Edeka'), findsWidgets);
    },
  );
}
