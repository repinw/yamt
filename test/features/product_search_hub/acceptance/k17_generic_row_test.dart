// K17: the row of a generic food, its name, its basis on the first one only,
// no brand, no size, the drawn icon.
import 'package:flutter_test/flutter_test.dart';

import 'generic_scenario.dart';
import 'search_hub_scenario.dart';

void main() {
  group('K17 the row of a generic food', () {
    searchTest('K17: Apfel shows kcal, F, KH, E, "je 100 g" and the drawn '
        'icon, and no brand, size or stock text', (tester) async {
      final off = await serverWith(eaten: [serverApfel]);
      await openSearch(tester, ways['Essen']!, off: off);
      await typeSearch(tester, 'Apfel');

      final text = genericRowText(tester, 'Apfel', 'apfel');
      expect(text, contains('58 kcal'));
      expect(text, contains('je 100 g'));
      for (final letter in ['F', 'KH', 'E']) {
        expect(
          RegExp('(^| )$letter ').hasMatch(text),
          isTrue,
          reason: 'the row shows "$letter" with its value: $text',
        );
      }
      expect(sizesIn(text), isEmpty, reason: 'no size or stock text: $text');
      expect(text, isNot(contains('roh')), reason: 'no addition: $text');
    });

    for (final (way, first, second) in [
      ('Essen', 'Reis, gekocht', 'Reis, roh'),
      ('Vorrat', 'Reis, roh', 'Reis, gekocht'),
    ]) {
      searchTest('K17: $way, two foods named Reis show their addition, and '
          '"je 100 g" stands on the first row only', (tester) async {
        final off = await serverWith(
          eaten: [serverReisGekocht, serverReisRoh],
          raw: [serverReisRoh, serverReisGekocht],
        );
        await openSearch(tester, ways[way]!, off: off);
        await typeSearch(tester, 'Reis');

        final firstText = genericRowText(tester, first, 'reis');
        final secondText = genericRowText(tester, second, 'reis');
        expect(firstText, contains('je 100 g'));
        expect(secondText, isNot(contains('je 100 g')));
        expect(sizesIn(firstText), isEmpty);
        expect(sizesIn(secondText), isEmpty);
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
      expect(brot, contains('je 100 g'));
      expect(toast, isNot(contains('je 100 g')));
    });

    searchTest('K17: two Milch foods show their addition, the first says '
        '"je 100 ml" and not "je 100 g"', (tester) async {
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
      expect(voll, contains('je 100 ml'));
      expect(voll, isNot(contains('je 100 g')));
      expect(fettarm, contains('44 kcal'));
      expect(fettarm, isNot(contains('je 100')));
    });
  });
}
