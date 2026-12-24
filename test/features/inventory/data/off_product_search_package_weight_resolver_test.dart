// K33 (round 5, A4): a size that says only "one piece" and names no weight is
// no package size. The resolver is the one place that reads the server's
// "weight" and "product_quantity"; the product search and the receipt scan
// both get the package size from it.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/data/off_product_search_package_weight_resolver.dart';
import 'package:yamt/features/inventory/data/off_product_search_response_parser.dart';

void main() {
  const resolver = OffProductSearchPackageWeightResolver();

  group('a size of one piece without a weight is no package size', () {
    // what the server sends in "weight"
    for (final weight in ['1pcs', '1 pcs', '1 Stück']) {
      test('"$weight" and no product_quantity: no package size', () {
        final resolved = resolver.resolveFromItem({'weight': weight});
        expect(resolved.packageWeight, isNull);
      });

      test('"$weight" and an empty product_quantity: no package size', () {
        final resolved = resolver.resolveFromItem({
          'weight': weight,
          'product_quantity': '',
          'product_quantity_unit': '',
        });
        expect(resolved.packageWeight, isNull);
      });
    }

    test('the same through resolvePackageWeight', () {
      expect(
        resolver.resolvePackageWeight(
          rawWeight: '1pcs',
          productQuantity: null,
          productQuantityUnit: null,
        ),
        isNull,
      );
    });

    test('"1pcs" with the weight 400 g from the source: 400 g', () {
      final resolved = resolver.resolveFromItem({
        'weight': '1pcs',
        'product_quantity': 400,
        'product_quantity_unit': 'g',
      });
      expect(resolved.packageWeight, '400 g');
    });
  });

  // K33 (Review 2026-12-24): the source may give "one piece" as a number and
  // a unit apart. With no usable weight beside it, it is no package size.
  group('product_quantity 1 as one piece and no weight is no package size', () {
    final cases = <String, Map<String, dynamic>>{
      'product_quantity 1, unit "pcs"': {
        'product_quantity': 1,
        'product_quantity_unit': 'pcs',
      },
      'product_quantity 1, unit "pc"': {
        'product_quantity': 1,
        'product_quantity_unit': 'pc',
      },
      'product_quantity 1, no unit': {'product_quantity': 1},
      'product_quantity 1, an empty unit': {
        'product_quantity': 1,
        'product_quantity_unit': '',
      },
      'product_quantity "1", unit "pcs"': {
        'product_quantity': '1',
        'product_quantity_unit': 'pcs',
      },
      'weight "1pcs" and product_quantity 1, unit "pcs"': {
        'weight': '1pcs',
        'product_quantity': 1,
        'product_quantity_unit': 'pcs',
      },
      'weight "1pcs" and product_quantity 1, no unit': {
        'weight': '1pcs',
        'product_quantity': 1,
      },
    };
    for (final entry in cases.entries) {
      test('${entry.key}: no package size', () {
        expect(resolver.resolveFromItem(entry.value).packageWeight, isNull);
      });
    }

    test('the same through resolvePackageWeight', () {
      expect(
        resolver.resolvePackageWeight(
          rawWeight: null,
          productQuantity: 1,
          productQuantityUnit: 'pcs',
        ),
        isNull,
      );
      expect(
        resolver.resolvePackageWeight(
          rawWeight: null,
          productQuantity: 1,
          productQuantityUnit: null,
        ),
        isNull,
      );
    });

    test('product_quantity 500, unit "g": 500 g', () {
      final resolved = resolver.resolveFromItem({
        'product_quantity': 500,
        'product_quantity_unit': 'g',
      });
      expect(resolved.packageWeight, '500 g');
    });

    test('product_quantity 6, unit "pcs": stays a real count', () {
      final resolved = resolver.resolveFromItem({
        'product_quantity': 6,
        'product_quantity_unit': 'pcs',
      });
      expect(resolved.packageWeight, '6 pcs');
    });

    test('product_quantity 1, unit "kg": stays 1 kg', () {
      final resolved = resolver.resolveFromItem({
        'product_quantity': 1,
        'product_quantity_unit': 'kg',
      });
      expect(resolved.packageWeight, '1 kg');
    });

    test('the same through the response parser', () {
      const parser = OffProductSearchResponseParser();
      final hit = parser
          .parse(
            '{"results": [{"code": "4000000000001", "product_name": '
            '"Lasagne Bolognese", "brands": "Betty Bossi", '
            '"energy-kcal_100g": 120, "product_quantity": 1, '
            '"product_quantity_unit": "pcs"}]}',
          )
          .single;
      expect(hit.packageWeight, isNull);
    });
  });

  group('every other size stays as the source says it', () {
    // (weight, shown)
    const kept = <String, String>{
      '2pcs': '2pcs',
      '6pcs': '6pcs',
      '9pcs': '9pcs',
      '10 Stück': '10 Stück',
      '10pcs': '10pcs',
      '800g': '800g',
      '500 g': '500 g',
      '1 l': '1 l',
    };
    for (final entry in kept.entries) {
      test('"${entry.key}" stays "${entry.value}"', () {
        final resolved = resolver.resolveFromItem({'weight': entry.key});
        expect(resolved.packageWeight, entry.value);
      });
    }

    test('no size at all: no package size', () {
      expect(resolver.resolveFromItem({}).packageWeight, isNull);
    });

    test('only product_quantity 500 g: 500 g', () {
      final resolved = resolver.resolveFromItem({
        'product_quantity': 500,
        'product_quantity_unit': 'g',
      });
      expect(resolved.packageWeight, '500 g');
    });
  });

  group('through the response parser', () {
    const parser = OffProductSearchResponseParser();

    String payload(String fields) =>
        '{"results": [{"code": "4000000000001", "product_name": '
        '"Lasagne Bolognese", "brands": "Betty Bossi", '
        '"energy-kcal_100g": 120, $fields}]}';

    test(
      '"Lasagne Bolognese": weight "1pcs", no product_quantity: no size',
      () {
        final hit = parser.parse(payload('"weight": "1pcs"')).single;
        expect(hit.name, 'Lasagne Bolognese');
        expect(hit.packageWeight, isNull);
      },
    );

    test('the same with an empty product_quantity: no size', () {
      final hit = parser
          .parse(payload('"weight": "1pcs", "product_quantity": ""'))
          .single;
      expect(hit.packageWeight, isNull);
    });

    test('"1pcs" with product_quantity 400 and unit g: 400 g', () {
      final hit = parser
          .parse(
            payload(
              '"weight": "1pcs", "product_quantity": 400, '
              '"product_quantity_unit": "g"',
            ),
          )
          .single;
      expect(hit.packageWeight, '400 g');
    });

    test('"6pcs": stays a real count', () {
      final hit = parser.parse(payload('"weight": "6pcs"')).single;
      expect(hit.packageWeight, '6pcs');
    });
  });
}
