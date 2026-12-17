import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/food_sharing.dart';
import 'package:yamt/features/scanner/data/adapters/receipt_item_builders.dart';
import 'package:yamt/features/scanner/domain/models/product_candidate.dart';
import 'package:yamt/features/scanner/domain/models/receipt_line_item.dart';
import 'package:yamt/features/scanner/domain/models/scanned_receipt.dart';

void main() {
  final now = DateTime(2026, 12, 17, 9);
  final receipt = ScannedReceipt(
    id: 'r1',
    draftId: 'd1',
    storeName: 'REWE',
    dateTime: DateTime(2026, 12, 17),
  );
  final sharing = FoodSharing.forNewItem(
    staysPrivate: false,
    requiresGlobalPersistence: true,
    picksCatalogProduct: false,
    picksExternalProduct: false,
    hasBarcode: true,
  );

  ReceiptLineItem line(ProductCandidate product, {String? packageWeight}) =>
      ReceiptLineItem(
        id: 'l1',
        rawName: 'BOOSTER',
        totalPrice: 1.29,
        packageWeight: packageWeight,
        status: ReceiptItemStatus.confirmed,
        matchedProduct: product,
      );

  ProductCandidate product({
    String? imageUrl,
    String? packageSize,
    CandidateSource source = CandidateSource.created,
  }) => ProductCandidate(
    id: 'g1',
    name: 'Booster',
    barcode: '4260123456789',
    imageUrl: imageUrl,
    packageSize: packageSize,
    source: source,
  );

  group('image of the shared catalog product', () {
    const addresses = {
      'a Storage address': 'gs://bucket/product_images/p.jpg',
      'a private food photo URL':
          'https://firebasestorage.googleapis.com/v0/b/x/o/'
          'users%2Fu1%2Ffood_photos%2Fplate.jpg?alt=media',
    };
    for (final entry in addresses.entries) {
      test('${entry.key}: none for the catalog, the Vorrat item keeps it', () {
        final candidate = product(imageUrl: entry.value);
        final item = line(candidate);

        final global = buildReceiptGlobalItem(candidate, 'REWE', item, now);
        final inventory = buildReceiptInventoryItem(
          receipt,
          item,
          sharing,
          now,
          'i1',
        );

        expect(global.imageUrl, isNull);
        expect(inventory.imageUrl, entry.value);
      });
    }

    test('a public https image goes to the catalog too', () {
      final candidate = product(imageUrl: 'https://example.org/p.jpg');

      final global = buildReceiptGlobalItem(
        candidate,
        'REWE',
        line(candidate),
        now,
      );

      expect(global.imageUrl, 'https://example.org/p.jpg');
    });
  });

  group('package size', () {
    for (final source in [
      CandidateSource.created,
      CandidateSource.manualSearch,
      CandidateSource.aiEstimate,
    ]) {
      test(
        '$source: catalog product takes own size, item the receipt weight',
        () {
          final candidate = product(packageSize: '0.5 l', source: source);
          final item = line(candidate, packageWeight: '330 ml');

          final global = buildReceiptGlobalItem(candidate, 'REWE', item, now);
          final inventory = buildReceiptInventoryItem(
            receipt,
            item,
            sharing,
            now,
            'i1',
          );

          expect(global.packageWeight, '0.5 l');
          expect(inventory.weight, '330 ml');
        },
      );

      test('$source: without an own size the receipt weight is used', () {
        final candidate = product(source: source);
        final item = line(candidate, packageWeight: '330 ml');

        final global = buildReceiptGlobalItem(candidate, 'REWE', item, now);

        expect(global.packageWeight, '330 ml');
      });
    }

    test('catalogFuzzy: the receipt weight wins over the product size', () {
      final candidate = product(
        packageSize: '0.5 l',
        source: CandidateSource.catalogFuzzy,
      );
      final item = line(candidate, packageWeight: '330 ml');

      final global = buildReceiptGlobalItem(candidate, 'REWE', item, now);
      final inventory = buildReceiptInventoryItem(
        receipt,
        item,
        sharing,
        now,
        'i1',
      );

      expect(global.packageWeight, '330 ml');
      expect(inventory.weight, '330 ml');
    });
  });
}
