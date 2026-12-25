import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';

import '../kochmodus_fixtures.dart';
import 'p13_pick_harness.dart' show PickWindow;
import 'vorbereiten_harness.dart';

// P8, P12 and P28: what the actions of the sheet of a row do to the line, the
// Vorrat and the count.

CookRun _picked() => vorbereitenRun([
  pickedLine('l', '500 g Rinderhack', 'hack', 400, own: 400),
]);

Future<Vorbereiten> _open(WidgetTester tester, CookRun run) => Vorbereiten.open(
  tester,
  run: run,
  stock: [food('hack', 'Rinderhack', 1000), food('rind', 'Rindfleisch', 1000)],
);

Future<Vorbereiten> _act(
  WidgetTester tester,
  CookRun run,
  String action,
) async {
  final v = await _open(tester, run);
  await v.tapRow('l');
  await v.tapInSheet(action);
  return v;
}

void main() {
  testWidgets('P8: "Kaufen" on a picked line releases what it held', (
    tester,
  ) async {
    final v = await _act(tester, _picked(), 'Kaufen');

    final run = await v.stored();
    expect(run.lineOf('l')!.settlement, isA<LineShopping>());
    expect(run.reservations, isEmpty);
  });

  testWidgets('P8: "Weglassen" on a picked line releases what it held', (
    tester,
  ) async {
    final v = await _act(tester, _picked(), 'Weglassen');

    final run = await v.stored();
    expect(run.lineOf('l')!.settlement, const LineIgnored());
    expect(run.isNotWeighed('l'), isFalse);
    expect(run.reservations, isEmpty);
    expect(v.textsOf(v.row('l')), contains('weggelassen'));
  });

  testWidgets('P8: "Austauschen" opens the pick window', (tester) async {
    // The window needs the fakes of the search, which `PickWindow` installs.
    final w = await PickWindow.open(
      tester,
      run: _picked(),
      stock: [
        food('hack', 'Rinderhack', 1000),
        food('rind', 'Rindfleisch', 1000),
      ],
    );
    await w.tapRowAction('l', 'Austauschen');

    expect(w.sheet, findsOneWidget);
  });

  testWidgets('P28: "Nicht wiegen" on a picked line: "nicht gewogen", the '
      'pick goes, what it held is released', (tester) async {
    final v = await _act(tester, _picked(), 'Nicht wiegen');

    final run = await v.stored();
    // The estimate has come (P43): the line is the estimated food.
    expect(run.lineOf('l')!.settlement, isA<LineAssigned>());
    expect(run.isNotWeighed('l'), isTrue);
    // The pick's hold is released; only the estimated food is held.
    expect(
      run.reservations.keys,
      everyElement(isIn(run.lineOf('l')!.addedItemIds)),
    );
    expect(run.reservations.containsKey('hack'), isFalse);
    expect(v.textsOf(v.row('l')), anyElement(startsWith('nicht gewogen')));
  });

  testWidgets('P28: "Nicht wiegen" on a weighed line: the weight goes', (
    tester,
  ) async {
    final weighed = vorbereitenRun([
      textLine(
        'l',
        '2 TL Paprikapulver',
        settlement: assigned({'hack': 5}),
        weighed: 5,
      ),
    ]);

    final v = await _act(tester, weighed, 'Nicht wiegen');

    final line = (await v.stored()).lineOf('l')!;
    expect(line.weighed, isNull);
    expect(line.settlement, isA<LineAssigned>());
  });

  testWidgets('P8: "Weglassen" on a "Nicht wiegen" line: "weggelassen", no '
      'longer "nicht gewogen"', (tester) async {
    final run = vorbereitenRun([textLine('l', '2 TL Paprikapulver')])
        .withNotWeighed('l');

    final v = await _act(tester, run, 'Weglassen');

    final stored = await v.stored();
    expect(stored.lineOf('l')!.settlement, const LineIgnored());
    expect(stored.isNotWeighed('l'), isFalse);
    expect(v.textsOf(v.row('l')), contains('weggelassen'));
  });

  group('P12: "Auswahl zurücknehmen" makes the line open again', () {
    final cases = <(String, CookRun, String)>[
      ('picked, changed to 400 g', _picked(), '500 g Rinderhack'),
      (
        'swapped',
        vorbereitenRun([pickedLine('l', '500 g Rinderhack', 'rind', 500)])
            .withSwap('l', 'Rindfleisch'),
        '500 g Rinderhack',
      ),
      (
        'Nicht wiegen',
        vorbereitenRun([textLine('l', '500 g Rinderhack')]).withNotWeighed('l'),
        '500 g Rinderhack',
      ),
      (
        'weggelassen',
        vorbereitenRun([
          textLine('l', '500 g Rinderhack', settlement: const LineIgnored()),
        ]),
        '500 g Rinderhack',
      ),
      (
        'Kaufen',
        vorbereitenRun([
          textLine('l', '500 g Rinderhack', settlement: const LineShopping()),
        ]),
        '500 g Rinderhack',
      ),
      (
        'two picks',
        vorbereitenRun([
          textLine(
            'l',
            '500 g Rinderhack',
            settlement: assigned({'hack': 300, 'rind': 200}),
          ),
        ]),
        '500 g Rinderhack',
      ),
    ];
    for (final (name, run, text) in cases) {
      testWidgets('$name: open, recipe name and amount, nothing held, the '
          'card asks for it', (tester) async {
        final v = await _act(tester, run, 'Auswahl zurücknehmen');

        final stored = await v.stored();
        final line = stored.lineOf('l')!;
        expect(line.settlement, const LineOpen());
        expect(line.amount, isNull);
        expect(stored.swapOf('l'), isNull);
        expect(stored.isNotWeighed('l'), isFalse);
        expect(stored.reservations, isEmpty);
        expect(find.text('Noch 1 offen'), findsOneWidget);
        final card = v.flat(v.card);
        expect(card, contains(vorbereitenQuestion));
        expect(card, contains('500 g'));
        expect(card, contains('Rinderhack'));
        expect(v.flat(v.row('l')), contains(text));
      });
    }
  });
}
