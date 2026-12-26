import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';

import '../kochmodus_fixtures.dart';
import 'p13_pick_harness.dart';
import 'vorbereiten_harness.dart';

// P14 (changed 2026-12-25, phone test): a food made only for a cooking
// (`neverStocked`, from "Mit KI schätzen" or a plain food for a line) is not
// listed while a cooking runs: not for this cooking's other lines, not for
// another running or paused cooking, not as the line's own food when
// "Austauschen" opens the sheet on it, and not as a hit of a typed word,
// neither under "Passt vielleicht" nor under "Alles im Vorrat". An estimate
// made real stock is listed.

// A food that fits "Reis" and one that does not.
InventoryItem _fitting({bool never = true}) =>
    macroFood('estrice', 'Basmatireis', 100).copyWith(neverStocked: never);
InventoryItem _other({bool never = true}) =>
    macroFood('estcarrot', 'Möhren', 100).copyWith(neverStocked: never);

final InventoryItem _real = macroFood('lang', 'Langkornreis', 800);

void expectNeverListed(PickWindow w) {
  expect(w.pickRow('estrice'), findsNothing);
  expect(w.pickRow('estcarrot'), findsNothing);
  expect(find.text('verplant'), findsNothing);
  expect(w.pickRow('lang'), findsOneWidget, reason: 'real stock stays');
}

void main() {
  testWidgets('P14: this cooking holds a never-stocked food on another line: '
      'the sheet of the open line lists neither it nor a "verplant"', (
    tester,
  ) async {
    final w = await PickWindow.open(
      tester,
      run: vorbereitenRun([
        pickedLine('a', '100 g Reis', 'estrice', 100),
        textLine('l', '240 g Reis'),
      ]),
      stock: [_fitting(), _other(), _real],
    );
    await w.tapCard('Hab ich');

    expectNeverListed(w);
  });

  testWidgets('P14: no never-stocked food is held by anyone: the sheet lists '
      'none of them', (tester) async {
    final w = await PickWindow.open(
      tester,
      run: oneLine('240 g Reis'),
      stock: [_fitting(), _other(), _real],
    );
    await w.tapCard('Hab ich');

    expectNeverListed(w);
  });

  for (final step in [CookRunStep.cook, CookRunStep.paused]) {
    testWidgets('P14: another cooking (${step.name}) holds a never-stocked '
        'food: it is neither on top nor "verplant" here', (tester) async {
      final w = await PickWindow.open(
        tester,
        run: oneLine('240 g Reis'),
        others: [
          risotto({'estrice': 100}, step: step),
        ],
        stock: [_fitting(), _other(), _real],
      );
      await w.tapCard('Hab ich');

      expectNeverListed(w);
    });
  }

  testWidgets('P14: "Austauschen" on a line that holds a never-stocked food: '
      'the sheet does not list it; the line keeps it until another is '
      'picked', (tester) async {
    final w = await PickWindow.open(
      tester,
      run: vorbereitenRun([
        pickedLine('l', '100 g Reis', 'estrice', 100),
        textLine('k', '200 g Karotten'),
      ]),
      stock: [_fitting(), _other(), _real],
    );

    await w.tapRowAction('l', 'Austauschen');

    expectNeverListed(w);
    expect((await w.stored()).reservations, {'estrice': 100});
  });

  testWidgets('P14: a typed word does not hit a never-stocked food, a real '
      'one with the same word is a hit', (tester) async {
    final w = await PickWindow.open(
      tester,
      run: oneLine('240 g Reis'),
      stock: [_fitting(), macroFood('realbasmati', 'Basmati echt', 300), _real],
    );
    await w.tapCard('Hab ich');

    await w.type('Basmati');

    expect(w.pickRow('estrice'), findsNothing);
    expect(w.pickRow('realbasmati'), findsOneWidget);
  });

  testWidgets('P14: an estimate that is real stock (counted at home, or '
      'edited in the Vorrat) is listed', (tester) async {
    final w = await PickWindow.open(
      tester,
      run: oneLine('240 g Reis'),
      stock: [_fitting(never: false), _other(never: false), _real],
    );
    await w.tapCard('Hab ich');

    expect(w.pickRow('estrice'), findsOneWidget);
    expect(w.pickRow('estcarrot'), findsOneWidget);
  });
}
