import 'package:flutter_test/flutter_test.dart';

import 'p13_pick_harness.dart';

// P18: a tap on the plain food fills the line with what it needs. Needs the
// window of #940. The row "2 Scheiben Baguette" (weight of one piece
// unknown) is not here: the page that asks how much is #940 K44's.

const _rice = PlainFood('reis-roh', 'Reis, roh');
const _cabbage = PlainFood('china-roh', 'Chinakohl');

void main() {
  group('P18', () {
    testWidgets('P18: "Hab ich", "240 g Reis (roh)", tap "Reis, roh": 240 g '
        'Reis, roh, the line keeps "Reis (roh)", no AI asked', (tester) async {
      final queries = PickQueries();
      final w = await PickWindow.open(
        tester,
        run: oneLine('240 g Reis (roh)'),
        seams: PickSeams(plainFoods: const [_rice], queries: queries),
      );
      await w.tapCard('Hab ich');

      await w.tap(pickPlain('reis-roh'));

      expect(w.screen, contains('240 g eingetragen. Wir nehmen alles.'));
      expect(w.flat(w.row('l')), contains('Reis (roh)'));
      expect(queries.estimates, isEmpty);
      expect(
        w.harness.cook.inventory.items.map((item) => item.name),
        contains('Reis, roh'),
      );
      expect((await w.stored()).reservations.values.single, 240);
    });

    testWidgets('P18: "Austauschen", "800 g Spitzkohl", tap "Chinakohl": the '
        'line reads "800 g Chinakohl", "statt Spitzkohl"', (tester) async {
      final w = await PickWindow.open(
        tester,
        run: oneLine('800 g Spitzkohl'),
        seams: const PickSeams(plainFoods: [_cabbage]),
      );
      await w.tapCard('Austauschen');

      await w.tap(pickPlain('china-roh'));

      expect(w.flat(w.row('l')), contains('800 g Chinakohl'));
      expect(w.textsOf(w.row('l')), contains('statt Spitzkohl'));
      expect((await w.stored()).reservations.values.single, 800);
    });

    testWidgets('P18: the plain food is not taken by the app: the sheet opens '
        'and the line stays open', (tester) async {
      final w = await PickWindow.open(
        tester,
        run: oneLine('240 g Reis (roh)'),
        seams: const PickSeams(plainFoods: [_rice]),
      );

      await w.tapCard('Hab ich');

      expect(w.sheet, findsOneWidget);
      expect((await w.stored()).reservations, isEmpty);
      expect(w.harness.cook.inventory.items, isEmpty);
    });
  });
}
