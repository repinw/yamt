import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/domain/global_food_item.dart';
import 'package:yamt/features/scanner/domain/models/product_candidate.dart';

import 'acceptance_harness.dart';
import 'draft_harness.dart';

/// The hint of B10, found by its words; case does not count. The ARB key does
/// not exist yet, so the test looks for the text on screen.
Finder get suggestionsFailedHint => find.byWidgetPredicate(
  (w) =>
      w is Text &&
      (w.data ?? w.textSpan?.toPlainText() ?? '').toLowerCase().contains(
        'vorschläge konnten nicht geladen werden',
      ),
  description: 'text "Vorschläge konnten nicht geladen werden."',
);

typedef _Row = ({
  String label,
  bool catalogFails,
  bool searchFails,
  String? catalogHit,
  String? serverHit,
  bool hint,
});

void main() {
  const printed = 'Bananen Lose MT';

  Future<AcceptanceHarness> scanned(
    WidgetTester tester, {
    bool catalogFails = false,
    bool searchFails = false,
    String? catalogHit,
    String? serverHit,
    List<AiLine>? lines,
  }) async {
    final h = AcceptanceHarness();
    h.catalog.fails = catalogFails;
    h.searchFails = searchFails;
    if (serverHit != null) h.serverHits = [AcceptanceHarness.hit(serverHit)];
    if (catalogHit != null) {
      h.catalog.catalog = [
        GlobalFoodItem.create(
          id: 'cat-1',
          name: catalogHit,
          storeName: 'REWE',
          now: DateTime(2026, 11),
        ),
      ];
    }
    h.aiReads(lines: lines ?? [(id: 'l1', raw: printed, name: 'Bananen lose')]);
    await h.pump(tester);
    await h.scan(tester);
    return h;
  }

  final rows = <_Row>[
    (
      label: 'catalog and search failed, no candidate: hint',
      catalogFails: true,
      searchFails: true,
      catalogHit: null,
      serverHit: null,
      hint: true,
    ),
    (
      label: 'catalog failed, search answered, no candidate: hint',
      catalogFails: true,
      searchFails: false,
      catalogHit: null,
      serverHit: null,
      hint: true,
    ),
    (
      label: 'catalog answered, search failed, no candidate: hint',
      catalogFails: false,
      searchFails: true,
      catalogHit: null,
      serverHit: null,
      hint: true,
    ),
    (
      label: 'catalog failed, but the search gave "Bananen lose": no hint',
      catalogFails: true,
      searchFails: false,
      catalogHit: null,
      serverHit: 'Bananen lose',
      hint: false,
    ),
    (
      label: 'search failed, but the catalog gave "Bananen": no hint',
      catalogFails: false,
      searchFails: true,
      catalogHit: 'Bananen',
      serverHit: null,
      hint: false,
    ),
    (
      label: 'both answered with nothing: no hint, line simply open',
      catalogFails: false,
      searchFails: false,
      catalogHit: null,
      serverHit: null,
      hint: false,
    ),
    (
      label: 'both answered with a hit: suggestion, no hint',
      catalogFails: false,
      searchFails: false,
      catalogHit: 'Bananen',
      serverHit: 'Bananen lose',
      hint: false,
    ),
  ];

  for (final row in rows) {
    testWidgets('K10: ${row.label}', (tester) async {
      final h = await scanned(
        tester,
        catalogFails: row.catalogFails,
        searchFails: row.searchFails,
        catalogHit: row.catalogHit,
        serverHit: row.serverHit,
      );

      expect(suggestionsFailedHint, row.hint ? findsOneWidget : findsNothing);
      // The line is open in every row.
      expect(h.isSelected(h.line(tester, 'l1')), isFalse);
      if (row.catalogHit != null || row.serverHit != null) {
        expect(find.byKey(suggestionKey('l1')), findsOneWidget);
      } else {
        expect(find.byKey(suggestionKey('l1')), findsNothing);
      }
      // No error dialog, no snackbar, no raw error text.
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
      expect(find.textContaining('Exception'), findsNothing);
      expect(find.textContaining('unreachable'), findsNothing);
    });
  }

  testWidgets('K10: failed sources do not fail the analysis: the review '
      'opens with all lines', (tester) async {
    final h = await scanned(
      tester,
      catalogFails: true,
      searchFails: true,
      lines: [
        (id: 'l1', raw: printed, name: 'Bananen lose'),
        (id: 'l2', raw: 'Hafermilch', name: null),
      ],
    );

    expect(h.lines(tester).map((l) => l.id), ['l1', 'l2']);
    // One hint per line without a candidate.
    expect(suggestionsFailedHint, findsNWidgets(2));
  });

  testWidgets('K10: a line pre-filled by my own alias shows no hint', (
    tester,
  ) async {
    final h = AcceptanceHarness();
    h.catalog.fails = true;
    h.searchFails = true;
    h.aliases.seed(
      store: 'REWE',
      printedLine: printed,
      productId: 'alias-own',
      productName: 'Bananen',
      own: true,
    );
    h.aiReads(
      lines: [
        (id: 'l1', raw: printed, name: 'Bananen lose'),
        (id: 'l2', raw: 'Hafermilch', name: null),
      ],
    );
    await h.pump(tester);
    await h.scan(tester);

    expect(h.isSelected(h.line(tester, 'l1')), isTrue);
    // Only l2 shows the hint.
    expect(suggestionsFailedHint, findsOneWidget);
  });

  testWidgets('K10: the hint is gone when the line gets a product', (
    tester,
  ) async {
    final h = await scanned(tester, catalogFails: true, searchFails: true);
    expect(suggestionsFailedHint, findsOneWidget);

    h
        .controller(tester)
        .selectCandidate(
          'l1',
          const ProductCandidate(id: 'p-bananen', name: 'Bananen'),
        );
    await tester.pumpAndSettle();

    expect(h.isSelected(h.line(tester, 'l1')), isTrue);
    expect(suggestionsFailedHint, findsNothing);
  });

  testWidgets('K10: the hint is gone when the line is ignored', (tester) async {
    final h = await scanned(tester, catalogFails: true, searchFails: true);
    expect(suggestionsFailedHint, findsOneWidget);

    h.controller(tester).toggleIgnore('l1');
    await tester.pumpAndSettle();

    expect(suggestionsFailedHint, findsNothing);
  });

  testWidgets('K10: Fortsetzen: the hint survives the draft being stored and '
      'read again, and no source is asked again', (tester) async {
    final h = DraftHarness();
    h.base.catalog.fails = true;
    h.base.searchFails = true;
    h.base.aiReads(lines: [(id: 'l1', raw: printed, name: 'Bananen lose')]);
    await h.pump(tester);
    h.cameraResult = ['/photos/a.jpg'];
    await tester.tap(find.byKey(DraftHarness.cameraButtonKey));
    await tester.pumpAndSettle();
    final draftId = h.onlyCurrent.id;
    await h.tapBarLater(tester);

    // Leave the receipt; the sources work again when it is resumed.
    h.base.catalog.fails = false;
    h.base.searchFails = false;
    h.base.serverHits = [AcceptanceHarness.hit('Bananen lose')];
    final searchesBefore = h.base.searchRequests.length;
    await h.pump(tester);
    await h.tapKey(tester, resumeKey(draftId));

    expect(h.base.lines(tester).single.id, 'l1');
    expect(suggestionsFailedHint, findsOneWidget);
    expect(h.base.searchRequests.length, searchesBefore);
  });

  testWidgets('K10: Fortsetzen: a draft saved before this change shows no '
      'hint', (tester) async {
    final h = DraftHarness();
    h.drafts.seed(draftOf(receipt: sampleReceipt(draftId: 'd1')));
    await h.pump(tester);

    await h.tapKey(tester, resumeKey('d1'));

    expect(h.base.lines(tester), hasLength(3));
    expect(suggestionsFailedHint, findsNothing);
  });
}
