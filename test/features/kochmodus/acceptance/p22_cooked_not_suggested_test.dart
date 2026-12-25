import 'package:flutter_test/flutter_test.dart';

import 'p13_pick_harness.dart';

// P22: cooked food is never suggested for a raw line. The app knows a food is
// cooked only by its data, never by a word of its name, so the cooked foods
// here are named "Reis von gestern" and "Reis, gekocht" alike. Needs the
// window of #940 and the data of its plain foods (see [plainFoodItem]).

const _cooked = PlainFood('reis-gek', 'Reis, gekocht', cooked: true);
const _yesterday = PlainFood('gestern', 'Reis von gestern', cooked: true);
const _raw = PlainFood('reis-roh', 'Reis, roh');

Future<PickWindow> _open(
  WidgetTester tester,
  String line, {
  PickSeams seams = const PickSeams(),
}) async {
  final w = await PickWindow.open(
    tester,
    run: oneLine(line),
    stock: [
      plainFoodItem('cooked', _cooked, 300),
      plainFoodItem('yesterday', _yesterday, 300),
      macroFood('lang', 'Langkornreis', 800),
    ],
    seams: seams,
  );
  await w.tapCard('Hab ich');
  return w;
}

const _open22 = 'P22 open: needs a stored cooked form';

double _top(WidgetTester tester, Finder f) => tester.getTopLeft(f.first).dy;

void main() {
  group('P22', () {
    group('Vorrat foods', skip: _open22, () {
      for (final line in ['240 g Reis (roh)', '240 g Reis']) {
        for (final id in ['cooked', 'yesterday']) {
          testWidgets('P22: "$line", the cooked food "$id": not under "Passt '
              'vielleicht", yes under "Alles im Vorrat"', (tester) async {
            final w = await _open(tester, line);

            final all = _top(tester, find.text('Alles im Vorrat'));
            expect(w.pickRow(id), findsOneWidget);
            expect(_top(tester, w.pickRow(id)), greaterThan(all));
          });
        }
      }
    });

    testWidgets('P22: "240 g Reis (roh)", "Langkornreis" (a brand, form '
        'unknown): offered by the fit as today', (tester) async {
      final w = await _open(tester, '240 g Reis (roh)');

      expect(w.pickRow('lang'), findsOneWidget);
    });

    testWidgets('P22: the card of a raw line shows the raw form "Reis, roh", '
        'never the cooked one', (tester) async {
      await _open(
        tester,
        '240 g Reis (roh)',
        seams: const PickSeams(plainFoods: [_cooked, _raw]),
      );

      expect(pickPlain('reis-roh'), findsOneWidget);
      expect(pickPlain('reis-gek'), findsNothing);
    });

    group('taken by the app', skip: _open22, () {
      testWidgets(
        'P22: a cooked food is never taken for a raw line by the app: '
        'nothing is held',
        (tester) async {
          final w = await _open(tester, '240 g Reis (roh)');

          expect((await w.stored()).reservations, isEmpty);
        },
      );
    });
  });
}
