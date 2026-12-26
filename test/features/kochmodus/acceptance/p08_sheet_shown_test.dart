import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';

import '../kochmodus_fixtures.dart';
import 'vorbereiten_harness.dart';

// P8: a tap on a row opens a sheet with the actions for that line, each with
// its line below, and the actions that fit the state of the line.

const _actions = [
  'Menge ändern',
  'Austauschen',
  'Auswahl zurücknehmen',
  'Kaufen',
  'Nicht wiegen',
  'Weglassen',
];

const _below = {
  'Austauschen': 'Etwas anderes nehmen',
  'Auswahl zurücknehmen': 'Die Zutat ist wieder offen',
  'Kaufen': 'Kommt auf die Einkaufsliste',
  'Nicht wiegen': 'Kommt rein, wir schätzen die Menge',
  'Weglassen': 'Kommt nicht rein',
};

CookRunLine _hack({int? own}) =>
    pickedLine('l', '500 g Rinderhack', 'hack', own ?? 500, own: own);

// The state of the line, and which of [_actions] it shows.
final _states = <(String, CookRun, List<String>)>[
  ('picked', vorbereitenRun([_hack(own: 400)]), _actions),
  (
    'swapped',
    vorbereitenRun([_hack()]).withSwap('l', 'Hähnchenhack'),
    _actions,
  ),
  (
    'Kaufen',
    vorbereitenRun([
      textLine('l', '500 g Rinderhack', settlement: const LineShopping()),
    ]),
    [
      for (final a in _actions)
        if (a != 'Kaufen') a,
    ],
  ),
  (
    'Nicht wiegen',
    vorbereitenRun([textLine('l', '500 g Rinderhack')]).withNotWeighed('l'),
    [
      for (final a in _actions)
        if (a != 'Nicht wiegen') a,
    ],
  ),
  (
    'weggelassen',
    vorbereitenRun([
      textLine('l', '500 g Rinderhack', settlement: const LineIgnored()),
    ]),
    [
      for (final a in _actions)
        if (a != 'Menge ändern' && a != 'Weglassen') a,
    ],
  ),
];

Future<Vorbereiten> _open(WidgetTester tester, CookRun run) => Vorbereiten.open(
  tester,
  run: run,
  stock: [food('hack', 'Rinderhack', 1000)],
);

void main() {
  for (final (name, run, shown) in _states) {
    testWidgets('P8: a line "$name" shows $shown, each with its line below', (
      tester,
    ) async {
      final v = await _open(tester, run);

      await v.tapRow('l');

      expect(v.sheet, findsOneWidget);
      final texts = v.textsOf(v.sheet);
      for (final action in _actions) {
        expect(
          texts.contains(action),
          shown.contains(action),
          reason: '$action of "$name"',
        );
        if (shown.contains(action) && _below.containsKey(action)) {
          expect(texts, contains(_below[action]), reason: action);
        }
      }
    });
  }

  testWidgets('P8: the sheet names the line with its picture, its name and '
      'its second line; "Menge ändern" offers the way back', (tester) async {
    final v = await _open(tester, _states.first.$2);

    await v.tapRow('l');

    final texts = v.textsOf(v.sheet);
    expect(v.flat(v.sheet), contains('400 g Rinderhack'));
    expect(texts, contains('Im Rezept 500 g, geändert auf 400 g'));
    expect(texts, contains('Zurück auf 500 g geht auch hier'));
  });

  testWidgets('P8: an unchanged amount has no "Zurück auf" line', (
    tester,
  ) async {
    final v = await _open(tester, vorbereitenRun([_hack()]));

    await v.tapRow('l');

    expect(v.textsOf(v.sheet), contains('Menge ändern'));
    expect(
      v.textsOf(v.sheet).where((text) => text.startsWith('Zurück auf')),
      isEmpty,
    );
  });

  testWidgets('P8: closing the sheet changes nothing', (tester) async {
    final v = await _open(tester, _states.first.$2);
    final before = await v.stored();

    await v.tapRow('l');
    await v.closeSheet(v.sheet);

    expect(v.sheet, findsNothing);
    expect(await v.stored(), before);
  });
}
