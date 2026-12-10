import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/scanner/data/receipt_draft_repository.dart';

import 'draft_harness.dart';
import 'gateway_harness.dart';

void main() {
  final analyzed = draftOf(
    paths: const ['/draft/a.jpg', '/draft/b.jpg'],
    receipt: sampleReceipt(draftId: 'd1'),
  );

  Future<DraftHarness> start(WidgetTester tester) async {
    final h = DraftHarness();
    h.drafts.seed(analyzed);
    await h.pump(tester);
    return h;
  }

  testWidgets('E7: Verwerfen asks first and deletes nothing yet', (
    tester,
  ) async {
    final h = await start(tester);
    await h.tapKey(tester, discardKey('d1'));

    expect(
      find.byKey(discardConfirmKey).evaluate().isNotEmpty ||
          find.byKey(keepSavedKey).evaluate().isNotEmpty,
      isTrue,
      reason: 'the app must ask before it deletes',
    );
    expect(h.drafts.current('u1'), hasLength(1));
    expect(h.drafts.discarded, isEmpty);
  });

  testWidgets(
    'E7: confirming deletes the draft; its hint does not show again',
    (tester) async {
      final h = await start(tester);
      final asked = await h.discardAndConfirm(tester, 'd1');

      expect(asked, isTrue);
      expect(h.drafts.discarded, ['d1']);
      expect(h.drafts.current('u1'), isEmpty);
      expect(find.byKey(hintKey), findsNothing);
      expect(find.byKey(rowKey('d1')), findsNothing);
    },
  );

  testWidgets('E7: cancelling the question keeps the draft and its hint', (
    tester,
  ) async {
    final h = await start(tester);
    await h.tapKey(tester, discardKey('d1'));
    final cancel = find.byKey(discardCancelKey);
    expect(cancel, findsOneWidget);
    await h.tapKey(tester, discardCancelKey);

    expect(h.drafts.current('u1'), hasLength(1));
    expect(h.drafts.discarded, isEmpty);
    expect(find.byKey(rowKey('d1')), findsOneWidget);
  });

  testWidgets('E7: no partial save: no question about Vorrat items', (
    tester,
  ) async {
    final h = await start(tester);
    await h.tapKey(tester, discardKey('d1'));

    expect(find.byKey(keepSavedKey), findsNothing);
    expect(find.byKey(removeSavedKey), findsNothing);
  });

  /// A partial save of 3 of 5 items by the production gateway over failing
  /// leaf repositories. The widgets discard through the same leaves. One
  /// unrelated item was in the Vorrat before.
  Future<({DraftHarness h, SaveRig rig})> partial(WidgetTester tester) async {
    final h = DraftHarness();
    final rig = SaveRig();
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
      h.drafts.seed(await rig.draft());
    });
    expect(rig.inventory.items, hasLength(4));
    h
      ..inventoryOverride = rig.inventory
      ..catalogOverride = rig.catalog
      ..aliasOverride = rig.aliases;
    await h.pump(tester);
    return (h: h, rig: rig);
  }

  testWidgets(
    'E7: after a partial save the app also asks about the 3 saved items',
    (tester) async {
      final (:h, :rig) = await partial(tester);
      await h.tapKey(tester, discardKey(h.onlyCurrent.id));

      expect(find.byKey(keepSavedKey), findsOneWidget);
      expect(find.byKey(removeSavedKey), findsOneWidget);
      expect(h.drafts.current('u1'), hasLength(1));
      expect(rig.inventory.items, hasLength(4));
    },
  );

  testWidgets(
    'E7: partial save, the saved items stay: 3 items stay, draft gone',
    (tester) async {
      final (:h, :rig) = await partial(tester);
      await h.discardAndConfirm(tester, h.onlyCurrent.id);

      expect(h.drafts.current('u1'), isEmpty);
      expect(rig.inventory.items, hasLength(4));
    },
  );

  testWidgets('E7: partial save, the saved items go: only the 3 are removed', (
    tester,
  ) async {
    final (:h, :rig) = await partial(tester);
    await h.discardAndConfirm(tester, h.onlyCurrent.id, keepSaved: false);

    expect(h.drafts.current('u1'), isEmpty);
    expect(rig.inventory.items.map((i) => i.name), ['Reis']);
  });

  testWidgets('E7: a failed removal keeps the draft', (tester) async {
    final (:h, :rig) = await partial(tester);
    rig.inventory.failDelete = true;
    await h.discardAndConfirm(tester, h.onlyCurrent.id, keepSaved: false);

    expect(h.drafts.current('u1'), hasLength(1));
    expect(rig.inventory.items, hasLength(4));
  });

  test(
    'E7: discarding removes the analysis, the review changes and both photos',
    () async {
      final root = await tempRoot();
      final a = await writePhoto('a.jpg', 'A');
      final b = await writePhoto('b.jpg', 'B');
      final store = ReceiptDraftRepository(root: root);
      final draft = await store.create(
        uid: 'u1',
        sourcePaths: [a, b],
        takenAt: DateTime(2026, 12, 9),
      );
      await keepAnalysis(store, draft.id, sampleReceipt(draftId: draft.id));
      await store.saveReview(
        draft.id,
        sampleReceipt(draftId: draft.id).copyWith(storeName: 'Edeka'),
      );
      final copies = draft.filePaths;
      expect(copies.every((p) => File(p).existsSync()), isTrue);

      await store.discard(draft.id);

      expect(await draftsOf(store, 'u1'), isEmpty);
      expect(await draftsOf(ReceiptDraftRepository(root: root), 'u1'), isEmpty);
      expect(copies.any((p) => File(p).existsSync()), isFalse);
      expect(
        root.listSync(recursive: true).whereType<File>(),
        isEmpty,
        reason: 'nothing of the draft stays on the phone',
      );
    },
  );
}
