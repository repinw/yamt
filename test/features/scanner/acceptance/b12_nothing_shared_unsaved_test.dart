import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/global_food_item.dart';
import 'package:yamt/features/scanner/domain/models/receipt_line_item.dart';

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
}
