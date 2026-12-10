import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/scanner/domain/models/receipt_draft.dart';

import 'draft_harness.dart';
import 'gateway_harness.dart';

void main() {
  /// A partial save wrote 3 of 5 items; then the stored state of the draft can
  /// no longer be read (unreadable, but the saved lines are still known).
  Future<({DraftHarness h, SaveRig rig, ReceiptDraft draft})> partial(
    WidgetTester tester, {
    bool withSecondDraft = false,
  }) async {
    final h = DraftHarness();
    final rig = SaveRig();
    late ReceiptDraft readable;
    await tester.runAsync(() async {
      await rig.start();
      rig.inventory
        ..items = [
          InventoryItem.create(
            id: 'old-1',
            name: 'Reis',
            storeName: 'Edeka',
            entryDate: DateTime(2026, 11),
            quantity: 1,
            unitPrice: 1,
          ),
        ]
        ..itemLimit = 4; // the unrelated item plus 3 of the 5
      expect(await rig.save(), isTrue);
      readable = await rig.draft();
    });
    expect(readable.savedLineIds, hasLength(3));
    expect(rig.inventory.items, hasLength(4));
    final unreadable = ReceiptDraft(
      id: readable.id,
      takenAt: readable.takenAt,
      filePaths: readable.filePaths,
      savedLineIds: readable.savedLineIds,
      aliasLineIds: readable.aliasLineIds,
      unreadable: true,
    );
    h.drafts.seed(unreadable);
    if (withSecondDraft) {
      h.drafts.seed(draftOf(id: 'd-other', paths: const ['/draft/o.jpg']));
    }
    h
      ..inventoryOverride = rig.inventory
      ..catalogOverride = rig.catalog
      ..aliasOverride = rig.aliases;
    await h.pump(tester);
    return (h: h, rig: rig, draft: unreadable);
  }

  testWidgets(
    'E14: unreadable draft after a partial save: the hint offers only '
    'Verwerfen, no Erneut analysieren',
    (tester) async {
      final (:h, :rig, :draft) = await partial(tester);

      expect(h.drafts.current('u1'), hasLength(1));
      expect(find.byKey(hintKey), findsOneWidget);
      expect(find.byKey(discardKey(draft.id)), findsOneWidget);
      expect(find.byKey(reanalyzeKey(draft.id)), findsNothing);
      expect(find.byKey(resumeKey(draft.id)), findsNothing);
      expect(find.text('Erneut analysieren'), findsNothing);
    },
  );

  testWidgets(
    'E14: unreadable draft after a partial save: its list entry offers only '
    'Verwerfen, no Erneut analysieren',
    (tester) async {
      final (:h, :rig, :draft) = await partial(tester, withSecondDraft: true);

      await h.tapKey(tester, countLineKey);

      expect(find.byKey(rowKey(draft.id)), findsOneWidget);
      expect(find.byKey(discardKey(draft.id)), findsOneWidget);
      expect(find.byKey(reanalyzeKey(draft.id)), findsNothing);
      // The other draft keeps its own actions.
      expect(find.byKey(reanalyzeKey('d-other')), findsOneWidget);
    },
  );

  testWidgets(
    'E14: Verwerfen asks about the 3 saved items as in E7 and deletes '
    'nothing yet',
    (tester) async {
      final (:h, :rig, :draft) = await partial(tester);

      await h.tapKey(tester, discardKey(draft.id));

      expect(find.byKey(keepSavedKey), findsOneWidget);
      expect(find.byKey(removeSavedKey), findsOneWidget);
      expect(h.drafts.current('u1'), hasLength(1));
      expect(rig.inventory.items, hasLength(4));
    },
  );

  testWidgets(
    'E14: the saved items stay: 3 items stay, draft gone',
    (tester) async {
      final (:h, :rig, :draft) = await partial(tester);

      await h.discardAndConfirm(tester, draft.id);

      expect(h.drafts.current('u1'), isEmpty);
      expect(h.drafts.discarded, [draft.id]);
      expect(rig.inventory.items, hasLength(4));
    },
  );

  testWidgets(
    'E14: the saved items go: only the 3 are removed, draft gone',
    (tester) async {
      final (:h, :rig, :draft) = await partial(tester);

      await h.discardAndConfirm(tester, draft.id, keepSaved: false);

      expect(h.drafts.current('u1'), isEmpty);
      expect(h.drafts.discarded, [draft.id]);
      expect(rig.inventory.items.map((i) => i.name), ['Reis']);
    },
  );
}
