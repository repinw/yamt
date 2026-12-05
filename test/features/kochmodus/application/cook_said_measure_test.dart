import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/application/cook_said_weight.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';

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

  group('cookLineByFoodStart', () {
    final mayo = textLine(
      'mayo',
      '2 EL Mayonnaise',
      settlement: assigned({'mayo': 30}),
    );

    CookRunLine? find(String name, List<CookRunLine> lines) =>
        cookLineByFoodStart(name, lines: lines, measure: 'EL');

    test('the beginning of the food names the one line', () {
      expect(find('Mayo', [mayo])?.id, 'mayo');
    });

    test('case does not matter', () {
      expect(find('mayo', [mayo])?.id, 'mayo');
      expect(find('MAYO', [mayo])?.id, 'mayo');
    });

    test('a line that is not assigned is not found', () {
      final open = textLine('mayo', '2 EL Mayonnaise');
      final ignored = textLine(
        'mayo2',
        '2 EL Mayonnaise',
        settlement: const LineIgnored(),
      );

      expect(find('Mayo', [open, ignored]), isNull);
    });

    test('a line in another measure is not found', () {
      final grams = textLine(
        'mayo',
        '200 g Mayonnaise',
        settlement: assigned({'mayo': 200}),
      );
      final teaspoons = textLine(
        'mayo',
        '2 TL Mayonnaise',
        settlement: assigned({'mayo': 10}),
      );

      expect(find('Mayo', [grams]), isNull);
      expect(find('Mayo', [teaspoons]), isNull);
    });

    test('two lines with that beginning find none', () {
      final sauce = textLine(
        'sauce',
        '2 EL Sojasauce',
        settlement: assigned({'sauce': 30}),
      );
      final oil = textLine(
        'oil',
        '1 EL Sojaöl',
        settlement: assigned({'oil': 15}),
      );

      expect(find('Soja', [sauce, oil]), isNull);
    });

    test('of two lines only the one in the measure is found', () {
      final sauce = textLine(
        'sauce',
        '2 EL Sojasauce',
        settlement: assigned({'sauce': 30}),
      );
      final milk = textLine(
        'milk',
        '200 ml Sojamilch',
        settlement: assigned({'milk': 200}),
      );

      expect(find('Soja', [sauce, milk])?.id, 'sauce');
    });

    test('a word that begins no line is not found', () {
      expect(find('Ketchup', [mayo]), isNull);
      expect(find('onnaise', [mayo]), isNull);
    });

    test('a blank name finds none', () {
      expect(find('', [mayo]), isNull);
      expect(find('   ', [mayo]), isNull);
    });
  });
}
