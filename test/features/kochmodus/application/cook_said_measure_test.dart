import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/application/cook_said_weight.dart';

import '../kochmodus_fixtures.dart';

void main() {
  group('parseCookSaidMeasure', () {
    final cases = <String, ({int amount, String measure, String name})>{
      '3 EL Mayo': (amount: 3, measure: 'EL', name: 'Mayo'),
      '1 TL Salz': (amount: 1, measure: 'TL', name: 'Salz'),
    };
    for (final MapEntry(key: said, value: expected) in cases.entries) {
      test('"$said"', () {
        expect(parseCookSaidMeasure(said), expected);
      });
    }

    final none = [
      '30 g Öl',
      '50 ml Milch',
      '2 Zwiebeln',
      '1,5 EL Öl',
      '3 EL',
      'Salz',
      '2 Dosen Tomaten',
      '',
      '   ',
    ];
    for (final said in none) {
      test('"$said" names no whole amount in a measure of a food', () {
        expect(parseCookSaidMeasure(said), isNull);
      });
    }
  });

  group('cookLineCountsIn', () {
    test('a line in the measure counts in it', () {
      final line = textLine('mayo', '2 EL Mayonnaise');

      expect(cookLineCountsIn(line, 'EL'), isTrue);
    });

    test('the measure is compared without regard to case', () {
      final line = textLine('mayo', '2 EL Mayonnaise');

      expect(cookLineCountsIn(line, 'el'), isTrue);
    });

    test('a line in another measure does not', () {
      expect(cookLineCountsIn(textLine('salt', '1 TL Salz'), 'EL'), isFalse);
    });

    test('a line in grams does not', () {
      expect(cookLineCountsIn(textLine('oil', '20 g Öl'), 'EL'), isFalse);
    });

    test('a line in plain pieces does not', () {
      expect(cookLineCountsIn(textLine('onion', '2 Zwiebeln'), 'EL'), isFalse);
    });

    test('a line without an amount does not', () {
      expect(cookLineCountsIn(textLine('salt', 'Salz'), 'EL'), isFalse);
    });
  });

  group('cookLineCountsIn spelled out', () {
    test('"Esslöffel" counts in the measure of "2 EL Mayonnaise"', () {
      final line = textLine('mayo', '2 EL Mayonnaise');

      expect(cookLineCountsIn(line, 'Esslöffel'), isTrue);
      expect(cookLineCountsIn(line, 'Teelöffel'), isFalse);
    });

    test('"EL" counts in the measure of "2 Esslöffel Mayonnaise"', () {
      final line = textLine('mayo', '2 Esslöffel Mayonnaise');

      expect(cookLineCountsIn(line, 'EL'), isTrue);
    });
  });
}
