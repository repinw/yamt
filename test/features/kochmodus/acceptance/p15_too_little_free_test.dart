import 'package:flutter_test/flutter_test.dart';

import 'p13_pick_harness.dart';

// P15: too little free: take less, buy the rest, or a second food. Needs the
// window of #940.

Future<PickWindow> _picked(WidgetTester tester) async {
  final w = await PickWindow.open(
    tester,
    run: oneLine('240 g Reis (roh)'),
    stock: [
      macroFood('basmati', 'Basmatireis', 180),
      macroFood('lang', 'Langkornreis', 800),
    ],
    others: [
      risotto({'lang': 240}),
    ],
  );
  await w.tapCard('Hab ich');
  await w.tap(w.pickRow('basmati'));
  return w;
}

void main() {
  group('P15', () {
    testWidgets('P15: Basmatireis with 180 g free for 240 g: the card offers '
        '"Nur 180 g nehmen", "60 g kaufen" and "Zweite Packung"', (
      tester,
    ) async {
      final w = await _picked(tester);

      final card = w.flat(w.card);
      expect(card, contains('Nur 180 g nehmen'));
      expect(card, contains('60 g kaufen'));
      expect(card, contains('Zweite Packung'));
    });

    testWidgets('P15: until one of the three is chosen the line is not '
        'answered', (tester) async {
      final w = await _picked(tester);

      expect(w.card, findsOneWidget);
      expect(w.screen, contains('Noch 1 offen'));
    });

    testWidgets('P15: "Nur 180 g nehmen": the line is 180 g, 180 g held, '
        '"Im Rezept 240 g, geändert auf 180 g"', (tester) async {
      final w = await _picked(tester);

      await w.tapCard('Nur 180 g nehmen');

      expect((await w.stored()).reservations, {'basmati': 180});
      expect(
        w.textsOf(w.row('l')),
        contains('Im Rezept 240 g, geändert auf 180 g'),
      );
    });

    testWidgets('P15: "60 g kaufen": the line stays 240 g, 180 g held', (
      tester,
    ) async {
      final w = await _picked(tester);

      await w.tapCard('60 g kaufen');

      expect((await w.stored()).reservations, {'basmati': 180});
      expect(w.flat(w.row('l')), contains('240 g'));
      expect(
        w.textsOf(w.row('l')),
        isNot(contains('Im Rezept 240 g, geändert auf 180 g')),
      );
    });

    testWidgets('P15: "Zweite Packung": the window opens again with "Für 60 g '
        'Reis (roh)", without Basmatireis', (tester) async {
      final w = await _picked(tester);

      await w.tapCard('Zweite Packung');

      expect(w.sheet, findsOneWidget);
      expect(w.sheetText, contains('Für 60 g Reis (roh)'));
      expect(w.pickRow('basmati'), findsNothing);
      expect(w.pickRow('lang'), findsOneWidget);
    });

    testWidgets('P15: "Zweite Packung" and "Langkornreis" (560 g free): 180 g '
        'Basmatireis and 60 g Langkornreis held; the row reads "von 740 g"', (
      tester,
    ) async {
      final w = await _picked(tester);
      await w.tapCard('Zweite Packung');

      await w.tap(w.pickRow('lang'));

      expect((await w.stored()).reservations, {'basmati': 180, 'lang': 60});
      expect(w.textsOf(w.row('l')), contains('von 740 g'));
      expect(w.flat(w.row('l')), contains('Reis'));
      expect((await w.stored()).swapOf('l'), isNull);
    });
  });
}
