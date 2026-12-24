// K17 (A2): the row of a generic food, its name, no basis (the line "je 100
// g/ml" stands above the card, K14), no brand, no size, the drawn icon.
import 'package:flutter_test/flutter_test.dart';

import 'a2_support.dart';
import 'generic_scenario.dart';
import 'k62_a1_support.dart';
import 'search_hub_scenario.dart';

void main() {
  group('K17 the row of a generic food', () {
    searchTest('K17 (A2): Apfel shows kcal, F, KH, E and the drawn icon, '
        'and no basis, brand, size or stock text; the line above the card '
        'says "je 100 g/ml"', (tester) async {
      final off = await serverWith(eaten: [serverApfel]);
      await openSearch(tester, ways['Essen']!, off: off);
      await typeSearch(tester, 'Apfel');

      final text = genericRowText(tester, 'Apfel', 'apfel');
      expect(kcalOf(tester, rowOf('Apfel')), '58 kcal', reason: 'the bar');
      expect(text, isNot(contains('je 100')), reason: 'no basis in a row');
      expectLines(tester, card: 'je 100 g/ml');
      for (final letter in ['F', 'KH', 'E']) {
        expect(
          RegExp('(^| )$letter ').hasMatch(text),
          isTrue,
          reason: 'the row shows "$letter" with its value: $text',
        );
      }
      expect(
        stockOf(tester, rowOf('Apfel'), ['Apfel']),
        '',
        reason: 'a generic food has no stock text: $text',
      );
      expect(text, isNot(contains('roh')), reason: 'no addition: $text');
    });

    for (final (way, first, second) in [
      ('Essen', 'Reis, gekocht', 'Reis, roh'),
      ('Vorrat', 'Reis, roh', 'Reis, gekocht'),
    ]) {
      searchTest('K17 (A2): $way, two foods named Reis show their addition, '
          'and neither row says "je 100 g"', (tester) async {
        final off = await serverWith(
          eaten: [serverReisGekocht, serverReisRoh],
          raw: [serverReisRoh, serverReisGekocht],
        );
        await openSearch(tester, ways[way]!, off: off);
        await typeSearch(tester, 'Reis');

        final firstText = genericRowText(tester, first, 'reis');
        final secondText = genericRowText(tester, second, 'reis');
        expect(firstText, isNot(contains('je 100')));
        expect(secondText, isNot(contains('je 100')));
        expectLines(tester, card: 'je 100 g/ml');
        expect(stockOf(tester, rowOf(first), [first]), '', reason: firstText);
        expect(stockOf(tester, rowOf(second), [second]), '');
      });
    }

    searchTest('K17: Brot and Toastbrot keep their plain names, the addition '
        '"Mischbrot" does not show', (tester) async {
      final off = await serverWith(eaten: [serverBrot, serverToastbrot]);
      await openSearch(tester, ways['Essen']!, off: off);
      await typeSearch(tester, 'Brot');

      final brot = genericRowText(tester, 'Brot', 'brot');
      final toast = genericRowText(tester, 'Toastbrot', 'toast');
      expect(brot, isNot(contains('Mischbrot')));
      expect(brot, contains('207 kcal'));
      expect(toast, contains('261 kcal'));
      expect(brot, isNot(contains('je 100')));
      expect(toast, isNot(contains('je 100')));
      expectLines(tester, card: 'je 100 g/ml');
    });

    searchTest('K17 (A2): two Milch foods show their addition, neither says '
        '"je 100 ml" or "je 100 g"', (tester) async {
      final off = await serverWith(eaten: [serverMilch, serverMilchFettarm]);
      await openSearch(tester, ways['Essen']!, off: off);
      await typeSearch(tester, 'Milch');

      final voll = genericRowText(tester, 'Milch, 3,5 % Fett', 'milch');
      final fettarm = genericRowText(
        tester,
        'Milch, fettarm, 1,5 % Fett',
        'milch',
      );
      expect(voll, contains('62 kcal'));
      expect(voll, isNot(contains('je 100')));
      expect(fettarm, contains('44 kcal'));
      expect(fettarm, isNot(contains('je 100')));
      expectLines(tester, card: 'je 100 g/ml');
      expectNoBasisInRows(tester);
    });
  });
}
