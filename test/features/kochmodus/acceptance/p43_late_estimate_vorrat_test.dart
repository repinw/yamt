import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';

import '../kochmodus_fixtures.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_harness.dart';
import 'kochen_lines_harness.dart';
import 'line_menu_harness.dart';
import 'p13_pick_harness.dart'
    show PickQueries, PickSeams, pickOwn, pickSearchOverrides;
import 'p43_harness.dart';
import 'recipe_step_acceptance_harness.dart';
import 'vorbereiten_harness.dart';

// P43: an estimate that comes late never overrides a later answer, and no
// food of it stays in the Vorrat. "Nicht wiegen" is answered at once; the
// estimate (gated here) comes after "Weglassen", after "Auswahl
// zurücknehmen" or after a weight was typed.

void main() {
  /// The ids of every food in the Vorrat of the household.
  List<String> vorratIds(Estimating e) => [
    for (final item in e.harness.cook.inventory.items) item.id,
  ];

  for (final (answer, expectation) in [
    ('Weglassen', 'weggelassen'),
    ('Auswahl zurücknehmen', null),
  ]) {
    testWidgets('P43: "Nicht wiegen", then "$answer", then the estimate '
        'comes: the later answer stays, no food of the estimate is in the '
        'Vorrat', (tester) async {
      final e = await Estimating.open(
        tester,
        run: vorbereitenRun([
          textLine('p', '2 TL Paprikapulver'),
          textLine('k', '200 g Karotten'),
        ]),
        gated: true,
      );
      await e.tapOnCard('Nicht wiegen');

      await e.tapRowAction('p', answer);
      await e.release();

      final run = await e.stored();
      final line = run.lineOf('p')!;
      expect(line.addedItemIds, isEmpty);
      expect(takenItemIds(line), isEmpty);
      expect(run.isNotWeighed('p'), isFalse);
      expect(run.reservations, isEmpty);
      expect(run.addedItemIds, isEmpty);
      expect(vorratIds(e), isEmpty, reason: 'no food of the estimate');
      if (expectation != null) {
        expect(line.settlement, const LineIgnored());
        expect(e.textsOf(e.row('p')), contains(expectation));
      } else {
        expect(line.settlement, const LineOpen());
        expect(e.textsOf(e.row('p')), isNot(contains('nicht gewogen')));
      }
    });
  }

  testWidgets('P43, P28 (2026-12-26, "abziehen"): "Nicht wiegen" at a step '
      'keeps my pick, no estimate is asked; a weight typed after it uses '
      'that pick without a question: the weight and the pick stay, no food '
      'of an estimate is in the Vorrat', (tester) async {
    final queries = PickQueries()..estimateGate = Completer<void>();
    addTearDown(() {
      if (!queries.estimateGate!.isCompleted) queries.estimateGate!.complete();
    });
    final harness = await KochmodusCookingHarness.open();
    harness.extraOverrides = pickSearchOverrides(PickSeams(queries: queries));
    await openLines(
      tester,
      harness,
      lines: const ['2 TL Paprikapulver'],
      foods: const ['Paprikapulver'],
      settlements: [
        assigned({'paprika': 5}),
      ],
      stock: [stockItem('paprika', 100).copyWith(name: 'Paprikapulver')],
    );
    final sheet = find.byType(BottomSheet);
    Finder inSheet(Finder finder) =>
        find.descendant(of: sheet, matching: finder);
    final tile = find.byKey(tileKey('line-0'));

    // "Nicht wiegen" from the sheet "Wiegen": the pick stays, nothing is asked.
    await tester.tap(tile);
    await harness.idle(tester);
    await tapLineEntry(tester, harness, 'Nicht wiegen');
    expect(queries.estimates, isEmpty);
    expect((await stored(tester, harness)).isNotWeighed('line-0'), isTrue);

    // 5 g typed; the kept pick is used without a question (K41).
    await tester.tap(tile);
    await harness.idle(tester);
    await tester.tap(inSheet(find.text('5')));
    await tester.pump();
    await tester.tap(inSheet(find.text('5 g übernehmen')));
    await harness.idle(tester);
    expect(pickOwn('paprika'), findsNothing, reason: 'no question');

    queries.estimateGate!.complete();
    await harness.idle(tester);

    final run = await stored(tester, harness);
    final line = run.lineOf('line-0')!;
    expect(line.weighed, 5);
    expect(takenItemIds(line), ['paprika']);
    expect(run.isNotWeighed('line-0'), isFalse);
    expect(line.addedItemIds, isEmpty, reason: 'no food of the estimate');
    expect(
      [for (final item in harness.cook.inventory.items) item.id],
      ['paprika'],
    );
  });
}
