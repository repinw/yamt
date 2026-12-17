import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/global_food_item.dart';
import 'package:yamt/features/scanner/domain/models/product_candidate.dart';
import 'package:yamt/features/scanner/domain/models/receipt_line_item.dart';
import 'package:yamt/features/scanner/domain/models/scanned_receipt.dart';

import 'share_harness.dart';

void main() {
  void expectNothingShared(ShareRig rig) {
    expect(rig.catalogNamed(exampleName), isEmpty);
    expect(rig.barcodes.recordedFor(exampleBarcode), isEmpty);
  }

  test('B12: created for a line, then the line ignored, then saved: '
      'nothing written', () async {
    final rig = ShareRig();
    final typed = typedProduct(barcode: exampleBarcode);
    expect(
      await rig.saveWith(typed, status: ReceiptItemStatus.ignored),
      isFalse,
    );
    expectNothingShared(rig);
  });

  test('B12: created for a line, then another product picked, then saved: '
      'nothing written for the created one', () async {
    final rig = ShareRig();
    rig.catalog['cat-2'] = GlobalFoodItem.create(
      id: 'cat-2',
      name: 'Club Mate',
      now: DateTime(2026, 11),
    );
    final other = typedProduct(persist: false, catalogId: 'cat-2');
    final renamed = other.copyWith(name: 'Club Mate', barcode: null);
    expect(await rig.saveWith(renamed), isFalse);
    expectNothingShared(rig);
  });

  test('B12: the first save failed after the catalog product was written; '
      'saving again: it exists once, its barcode is recorded once', () async {
    final rig = ShareRig();
    await rig.save.start(
      receiptOf: (id) =>
          exampleReceipt(id, typedProduct(barcode: exampleBarcode)),
    );
    rig.save.inventory.failAll = true;
    expect(await rig.again(), isTrue);

    rig.save.inventory.failAll = false;
    expect(await rig.again(), isFalse);

    expect(rig.catalogNamed(exampleName), hasLength(1));
    expect(rig.barcodes.recordedFor(exampleBarcode), hasLength(1));
    expect(rig.save.countOf(exampleName), 1);
  });

  test('B12: two lines of one receipt with the same product (created for the '
      'first, picked for the second): it exists once, its barcode is '
      'recorded once, both Vorrat items point at it', () async {
    final rig = ShareRig();
    final created = typedProduct(barcode: exampleBarcode);
    final picked = created.copyWith(
      source: CandidateSource.manualSearch,
      requiresPersistence: false,
    );
    ReceiptLineItem line(String id, ProductCandidate product) =>
        ReceiptLineItem(
          id: id,
          rawName: printedLine,
          totalPrice: 1.29,
          status: ReceiptItemStatus.confirmed,
          matchedProduct: product,
        );
    await rig.save.start(
      receiptOf: (id) => ScannedReceipt(
        id: 'receipt-two-lines',
        draftId: id,
        storeName: 'REWE',
        dateTime: DateTime(2026, 12, 17),
        items: [line('l1', created), line('l2', picked)],
      ),
    );

    expect(await rig.again(), isFalse);

    final product = rig.catalogNamed(exampleName).single;
    expect(rig.barcodes.recordedFor(exampleBarcode), [product.id]);
    final items = rig.save.inventory.items;
    expect(items, hasLength(2));
    expect(items.map((i) => i.globalFoodItemId), [product.id, product.id]);
  });
}
