import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/utils/no_break_space.dart';

void main() {
  group('keepTogether', () {
    test('joins every space with a no-break space', () {
      expect(keepTogether('363 kcal / 100 g'), '363 kcal / 100 g');
    });

    test('leaves a text without spaces unchanged', () {
      expect(keepTogether('Haferflocken'), 'Haferflocken');
    });
  });

  group('keepNumbersWithUnits', () {
    test('joins a number and its unit', () {
      expect(keepNumbersWithUnits('500 g'), '500 g');
    });

    test('joins a day with its month', () {
      expect(keepNumbersWithUnits('24. Dez.'), '24. Dez.');
    });

    test('keeps the spaces between words', () {
      expect(keepNumbersWithUnits('Mehl 500 g kaufen'), 'Mehl 500 g kaufen');
    });

    test('leaves a text without numbers unchanged', () {
      expect(keepNumbersWithUnits('Mehl und Eier'), 'Mehl und Eier');
    });

    test('leaves a number at the end of the text unchanged', () {
      expect(keepNumbersWithUnits('Packung 3 '), 'Packung 3 ');
    });
  });
}
