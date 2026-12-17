import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/product_search_hub/domain/product_search_barcode_lookup_candidate.dart';

import 'share_harness.dart';

void main() {
  void expectFoundWithMyValues(List<InventoryBarcodeLookupCandidate> found) {
    expect(found, hasLength(1));
    expect(found.single.name, exampleName);
    expect(found.single.packageWeight, '0.5 l');
    expect(found.single.nutrition?.per100Kcal, 21);
  }

  Future<ShareRig> savedExample() async {
    final rig = ShareRig();
    expect(await rig.saveWith(typedProduct(barcode: exampleBarcode)), isFalse);
    return rig;
  }

  // The product editor reads the same lookup as the product search
  // (ProductSearchService.resolveBarcodeCandidates), so one entry covers
  // both rows of B13.
  test('B13: a scan in the product search finds my product with 0.5 l and '
      '21 kcal', () async {
    final rig = await savedExample();
    expectFoundWithMyValues(await scan(rig.barcodes, exampleBarcode));
  });

  test('B13: with my Vorrat item deleted, the scan still finds it', () async {
    final rig = await savedExample();
    rig.save.inventory.items.clear();
    expectFoundWithMyValues(await scan(rig.barcodes, exampleBarcode));
  });

  test('B13: another user scans the barcode and finds it with the same '
      'values', () async {
    final rig = await savedExample();
    expectFoundWithMyValues(
      await scan(rig.barcodes, exampleBarcode, uid: 'other-user'),
    );
  });

  test('B13: typed without barcode: a later scan answers as for an unknown '
      'barcode', () async {
    final rig = ShareRig();
    expect(await rig.saveWith(typedProduct()), isFalse);

    expect(await scan(rig.barcodes, exampleBarcode), isEmpty);
  });
}
