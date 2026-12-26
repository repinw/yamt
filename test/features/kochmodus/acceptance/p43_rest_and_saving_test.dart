import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_run_edits.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';

import 'p13_pick_harness.dart';
import 'p43_harness.dart';
import 'vorbereiten_harness.dart';

// P43, P2, K18: "Nicht wiegen" on a line that has an own amount and a rest on
// the shopping list; a window closed while a tapped new food is still saved.

/// "240 g Reis" with 180 g of Basmatireis picked; "60 g kaufen" put the rest
/// of 60 g on the shopping list.
CookRun _withRest() => kochmodusWithRest(
  vorbereitenRun([pickedLine('l', '240 g Reis', 'basmati', 180, own: 180)]),
  'l',
  '60 g Reis',
);

void main() {
  testWidgets('P43, P2, P28: "Nicht wiegen" on a line with an own amount '
      'and a rest: my pick covers the whole amount, no rest, nothing on '
      'the shopping list', (tester) async {
    final e = await Estimating.open(
      tester,
      run: _withRest(),
      stock: [food('basmati', 'Basmatireis', 180)],
      gated: true,
    );

    await e.tapRowAction('l', 'Nicht wiegen');
    final waiting = await e.stored();
    expect(waiting.lineOf('l-rest'), isNull);
    expect(waiting.shoppingCount, 0);
    await e.release();

    final run = await e.stored();
    final line = run.lineOf('l')!;
    expect(line.settlement, isA<LineAssigned>());
    expect((line.settlement as LineAssigned).takes.single.amount, 240);
    // P28 (2026-12-26, "abziehen"): my Basmatireis stays on the line.
    expect(takenItemIds(line), ['basmati']);
    expect(run.isNotWeighed('l'), isTrue);
    expect(run.lineOf('l-rest'), isNull);
    expect(run.shoppingCount, 0);
    expect(run.reservations.keys, contains('basmati'));
  });

  testWidgets('K18: a new food from the search is still saving when the '
      'window is closed: no food of it is left in the Vorrat', (tester) async {
    final w = await PickWindow.open(
      tester,
      run: oneLine('2 EL Mayonnaise'),
      seams: const PickSeams(plainFoods: [PlainFood('mayo', 'Mayonnaise')]),
    );
    final hold = Completer<void>();
    addTearDown(() {
      if (!hold.isCompleted) hold.complete();
    });
    await w.tapCard('Hab ich');
    w.harness.cook.inventory.hold = hold;

    await tester.tap(pickPlain('mayo').first);
    await tester.pump();
    await tester.binding.handlePopRoute();
    await tester.pump();
    hold.complete();
    await tester.pumpAndSettle();
    await w.harness.idle(tester);

    expect(w.harness.cook.inventory.items, isEmpty);
    expect((await w.stored()).reservations, isEmpty);
  });
}
