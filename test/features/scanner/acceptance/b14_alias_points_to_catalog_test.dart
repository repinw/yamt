import 'package:flutter_test/flutter_test.dart';

import 'share_harness.dart';

void main() {
  test('B14: the learned alias points to the catalog product that the '
      'barcode finds', () async {
    final rig = ShareRig();
    expect(await rig.saveWith(typedProduct(barcode: exampleBarcode)), isFalse);

    final aliases = rig.save.aliases.written
        .where((a) => a.receiptName == printedLine)
        .toList();
    expect(aliases, hasLength(1));
    final product = rig.catalogNamed(exampleName).single;
    expect(aliases.single.globalFoodItemId, product.id);
    expect(aliases.single.storeName, 'REWE');

    final found = await scan(rig.barcodes, exampleBarcode);
    expect(found.single.globalFoodItemId, product.id);
  });

  test('B14: typed without barcode: my own next receipt learns the line '
      '(alias written), nothing is shared', () async {
    final rig = ShareRig();
    expect(await rig.saveWith(typedProduct()), isFalse);

    expect(rig.save.aliases.writtenFor(printedLine), 1);
    expect(rig.catalogNamed(exampleName), isEmpty);
  });

  test('B14: an AI estimate: alias written for my own next receipt, '
      'nothing is shared', () async {
    final rig = ShareRig();
    final estimate = typedProduct(persist: false, aiEstimated: true);
    expect(await rig.saveWith(estimate), isFalse);

    expect(rig.save.aliases.writtenFor(printedLine), 1);
    expect(rig.catalogNamed(exampleName), isEmpty);
  });
}
