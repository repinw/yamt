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
    // The criterion names the store, not how its name is spelled in storage.
    expect(aliases.single.storeName.toLowerCase(), 'rewe');

    final found = await scan(rig.barcodes, exampleBarcode);
    expect(found.single.globalFoodItemId, product.id);
  });
}
