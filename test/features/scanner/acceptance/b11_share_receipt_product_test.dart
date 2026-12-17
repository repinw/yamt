import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/global_food_item.dart';

import 'share_harness.dart';

void main() {
  /// The one catalog product named like the example, or a failure.
  GlobalFoodItem sharedProduct(ShareRig rig) {
    final found = rig.catalogNamed(exampleName);
    expect(found, hasLength(1), reason: 'catalog product $exampleName');
    return found.single;
  }

  test('B11: typed with barcode: catalog product, barcode recorded, Vorrat '
      'item points at it', () async {
    final rig = ShareRig();
    expect(await rig.saveWith(typedProduct(barcode: exampleBarcode)), isFalse);

    final product = sharedProduct(rig);
    expect(product.packageWeight, '0.5 l');
    expect(product.nutrition?.per100Kcal, 21);
    expect(product.barcode, exampleBarcode);
    expect(rig.barcodes.recordedFor(exampleBarcode), [product.id]);
    expect(rig.save.item(exampleName).globalFoodItemId, product.id);
  });

  test('B11: typed, no barcode: private, only the Vorrat item', () async {
    final rig = ShareRig();
    expect(await rig.saveWith(typedProduct()), isFalse);

    expect(rig.catalogNamed(exampleName), isEmpty);
    expect(rig.barcodes.calls, isEmpty);
    expect(rig.save.vorratNames, [exampleName]);
  });

  test('B11: a hit of the search server: new catalog product with its '
      'data, barcode recorded, Vorrat item points at it', () async {
    final rig = ShareRig();
    expect(await rig.saveWith(serverHit()), isFalse);

    final product = sharedProduct(rig);
    expect(product.packageWeight, '0.5 l');
    expect(product.nutrition?.per100Kcal, 21);
    expect(rig.barcodes.recordedFor(exampleBarcode), [product.id]);
    expect(rig.save.item(exampleName).globalFoodItemId, product.id);
  });

  test('B11: a catalog product picked unchanged: no new catalog product, '
      'its barcode recorded, Vorrat item points at it', () async {
    final rig = ShareRig();
    rig.catalog['cat-1'] = GlobalFoodItem.create(
      id: 'cat-1',
      name: exampleName,
      now: DateTime(2026, 11),
      barcode: exampleBarcode,
      packageWeight: '0.5 l',
    );
    final picked = typedProduct(
      barcode: exampleBarcode,
      persist: false,
      catalogId: 'cat-1',
    );
    expect(await rig.saveWith(picked), isFalse);

    expect(rig.catalog.keys, ['cat-1']);
    expect(rig.barcodes.recordedFor(exampleBarcode), ['cat-1']);
    expect(rig.save.item(exampleName).globalFoodItemId, 'cat-1');
  });

  test('B11: an AI estimate: private, only the Vorrat item', () async {
    final rig = ShareRig();
    final estimate = typedProduct(persist: false, aiEstimated: true);
    expect(await rig.saveWith(estimate), isFalse);

    expect(rig.catalogNamed(exampleName), isEmpty);
    expect(rig.barcodes.calls, isEmpty);
    expect(rig.save.vorratNames, [exampleName]);
  });

  test('B11: the Vorrat item never points at a catalog product that does '
      'not exist', () async {
    final rig = ShareRig();
    expect(await rig.saveWith(typedProduct(barcode: exampleBarcode)), isFalse);

    final pointer = rig.save.item(exampleName).globalFoodItemId;
    expect(pointer, isNotNull);
    expect(rig.catalog.keys, contains(pointer));
  });
}
