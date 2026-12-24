import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';
import 'package:yamt/features/inventory/domain/cook_line_food.dart';

import '../../kochmodus/kochmodus_fixtures.dart';
import '../../recipes/cook_run_fixtures.dart';

// K52: a swapped line carries its new name; the recipe's own text stays.
void main() {
  group('cookLineWithFood', () {
    test('K52: the amount before the food stays', () {
      expect(
        cookLineWithFood('800 g Spitzkohl', 'Chinakohl'),
        '800 g Chinakohl',
      );
      expect(
        cookLineWithFood('2 EL Mayonnaise', 'Remoulade'),
        '2 EL Remoulade',
      );
    });

    test('K52: the amount after the food stays', () {
      expect(cookLineWithFood('Butter 100 g', 'Margarine'), 'Margarine 100 g');
    });

    test('K52: a bracket after the food stays', () {
      expect(
        cookLineWithFood('100 g Frischkäse (Doppelrahmstufe)', 'Quark'),
        '100 g Quark (Doppelrahmstufe)',
      );
    });

    test('K52: a line without an amount becomes the food alone', () {
      expect(cookLineWithFood('Salz', 'Meersalz'), 'Meersalz');
    });

    test('K52: a measure word stays', () {
      expect(cookLineWithFood('1 Prise Salz', 'Meersalz'), '1 Prise Meersalz');
    });
  });

  group('cookRunLineName and cookRunLineText', () {
    final line = textLine('line-0', '800 g Spitzkohl');

    test('K52: without a swap the name and the text are the recipe\'s', () {
      final run = buildCookRun(lines: [line]);

      expect(cookRunLineName(run, line), 'Spitzkohl');
      expect(cookRunLineText(run, line), '800 g Spitzkohl');
    });

    test('K52: with a swap the name and the text carry the new food', () {
      final run = buildCookRun(lines: [line]).withSwap('line-0', 'Chinakohl');

      expect(cookRunLineName(run, line), 'Chinakohl');
      expect(cookRunLineText(run, line), '800 g Chinakohl');
    });

    test('K52: a swap of another line changes nothing here', () {
      final other = textLine('line-1', '200 g Reis');
      final run = buildCookRun(lines: [line, other])
          .withSwap('line-1', 'Basmati');

      expect(cookRunLineName(run, line), 'Spitzkohl');
      expect(cookRunLineText(run, line), '800 g Spitzkohl');
      expect(cookRunLineText(run, other), '200 g Basmati');
    });

    test('K52: the swap of "2 EL Mayonnaise" keeps the amount', () {
      final mayo = textLine('line-0', '2 EL Mayonnaise');
      final run = buildCookRun(lines: [mayo]).withSwap('line-0', 'Remoulade');

      expect(cookRunLineText(run, mayo), '2 EL Remoulade');
    });

    test('K52: a swapped "Salz" is just the new name', () {
      final salt = textLine('line-0', 'Salz');
      final run = buildCookRun(lines: [salt]).withSwap('line-0', 'Meersalz');

      expect(cookRunLineName(run, salt), 'Meersalz');
      expect(cookRunLineText(run, salt), 'Meersalz');
    });
  });
}
