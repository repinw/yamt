import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/scanner/data/receipt_draft_repository.dart';
import 'package:yamt/features/scanner/domain/models/product_candidate.dart';
import 'package:yamt/features/scanner/domain/models/receipt_draft.dart';
import 'package:yamt/features/scanner/domain/models/receipt_line_item.dart';
import 'package:yamt/features/scanner/presentation/controllers/receipt_review_controller.dart';

import 'draft_harness.dart';

void main() {
  const bananen = ProductCandidate(id: 'p-bananen', name: 'Bananen');

  /// A real store with an analyzed draft and a controller over it.
  Future<
    ({
      ReceiptReviewController c,
      Future<ReceiptDraft> Function(bool Function(ReceiptDraft)) seen,
    })
  >
  open() async {
    final root = await tempRoot();
    final photo = await writePhoto('a.jpg', 'A');
    final store = ReceiptDraftRepository(root: root);
    final created = await store.create(
      uid: 'u1',
      sourcePaths: [photo],
      takenAt: DateTime(2026, 12, 9, 14, 30),
    );
    final receipt = sampleReceipt(draftId: created.id);
    await keepAnalysis(store, created.id, receipt);

    final container = containerWith(store: store);
    final provider = receiptReviewControllerProvider(receipt);
    container.listen(provider, (_, _) {});
    return (
      c: container.read(provider.notifier),
      // Reads through a new store over the same directory, once `done` holds.
      seen: (bool Function(ReceiptDraft) done) => eventually(
        () => onlyDraft(ReceiptDraftRepository(root: root), 'u1'),
        done,
      ),
    );
  }

  /// Makes the change, then reads the draft through a new store.
  Future<ReceiptDraft> change(
    void Function(ReceiptReviewController c) act, {
    required bool Function(ReceiptDraft) done,
  }) async {
    final rig = await open();
    act(rig.c);
    return await rig.seen(done);
  }

  test('E5: a picked product is kept', () async {
    final d = await change(
      (c) => c.selectCandidate('l3', bananen),
      done: (d) => lineOf(d, 'l3').matchedProduct != null,
    );
    expect(lineOf(d, 'l3').matchedProduct?.name, 'Bananen');
    expect(lineOf(d, 'l3').status, ReceiptItemStatus.confirmed);
  });

  test('E5: an accepted suggestion is kept', () async {
    final d = await change(
      (c) => c.selectCandidate('l1', bananen),
      done: (d) => lineOf(d, 'l1').matchedProduct != null,
    );
    expect(lineOf(d, 'l1').matchedProduct?.name, 'Bananen');
  });

  test('E5: a product from a scanned barcode is kept', () async {
    const scanned = ProductCandidate(
      id: 'p-code',
      name: 'Hafermilch Bio',
      barcode: '4000000000011',
      source: CandidateSource.barcode,
    );
    final d = await change(
      (c) => c.selectCandidate('l3', scanned),
      done: (d) => lineOf(d, 'l3').matchedProduct != null,
    );
    expect(lineOf(d, 'l3').matchedProduct?.barcode, '4000000000011');
  });

  test('E5: the amount 3 is kept', () async {
    final d = await change(
      (c) => c.updateQuantity('l1', 3),
      done: (d) => lineOf(d, 'l1').quantity == 3,
    );
    expect(lineOf(d, 'l1').quantity, 3);
  });

  test('E5: the price 2,49 is kept', () async {
    final d = await change(
      (c) => c.updatePrice('l1', 2.49),
      done: (d) => lineOf(d, 'l1').totalPrice == 2.49,
    );
    expect(lineOf(d, 'l1').totalPrice, 2.49);
  });

  test('E5: an ignored line stays ignored', () async {
    final d = await change(
      (c) => c.toggleIgnore('l3'),
      done: (d) => lineOf(d, 'l3').status == ReceiptItemStatus.ignored,
    );
    expect(lineOf(d, 'l3').status, ReceiptItemStatus.ignored);
  });

  test('E5: a line taken back in is not ignored', () async {
    final rig = await open();
    rig.c.toggleIgnore('l3');
    await rig.seen((d) => lineOf(d, 'l3').status == ReceiptItemStatus.ignored);

    rig.c.toggleIgnore('l3');
    final d = await rig.seen(
      (d) => lineOf(d, 'l3').status != ReceiptItemStatus.ignored,
    );
    expect(lineOf(d, 'l3').status, isNot(ReceiptItemStatus.ignored));
  });

  test('E5: a line added by hand is kept', () async {
    final d = await change(
      (c) => c.addItem(
        const ReceiptLineItem(id: 'hand-1', rawName: 'Zeitung', totalPrice: 2),
      ),
      done: (d) => d.receipt!.items.length == 4,
    );
    expect(lineOf(d, 'hand-1').rawName, 'Zeitung');
  });

  test('E5: the store Edeka is kept', () async {
    final d = await change(
      (c) => c.updateStoreName('Edeka'),
      done: (d) => d.receipt!.storeName == 'Edeka',
    );
    expect(d.receipt!.storeName, 'Edeka');
  });

  test('E5: the date 07.12. is kept', () async {
    final d = await change(
      (c) => c.updateDateTime(DateTime(2026, 12, 7)),
      done: (d) => d.receipt!.dateTime == DateTime(2026, 12, 7),
    );
    expect(d.receipt!.dateTime, DateTime(2026, 12, 7));
  });

  test(
    'E5: a line that only showed a suggestion is not selected after a change '
    'elsewhere',
    () async {
      final d = await change(
        (c) => c.updateQuantity('l3', 2),
        done: (d) => lineOf(d, 'l3').quantity == 2,
      );
      final suggested = lineOf(d, 'l1');
      expect(suggested.status, ReceiptItemStatus.suggested);
      expect(suggested.matchedProduct, isNull);
      expect(suggested.candidates.single.name, 'Bananen');
    },
  );

  test('E5: a line pre-filled from the own alias keeps its product', () async {
    final d = await change(
      (c) => c.updateQuantity('l3', 2),
      done: (d) => lineOf(d, 'l3').quantity == 2,
    );
    final prefilled = lineOf(d, 'l2');
    expect(prefilled.matchedProduct?.name, 'Milch');
    expect(prefilled.status, ReceiptItemStatus.confirmed);
    expect(prefilled.isPrefilled, isTrue);
  });
}
