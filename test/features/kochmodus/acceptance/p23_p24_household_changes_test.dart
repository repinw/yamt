import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';

import '../kochmodus_fixtures.dart';
import 'p13_pick_harness.dart';
import 'vorbereiten_harness.dart';

// P23 (the Vorrat changes while the sheet is open) and P24 (the line or the
// cooking changes on another device). Needs the window of #940. Two devices
// are phone only; here the other device is a write into the same household.

Future<PickWindow> _open(
  WidgetTester tester, {
  List<String> lines = const ['240 g Reis (roh)'],
}) async {
  final w = await PickWindow.open(
    tester,
    run: runOf([
      for (var i = 0; i < lines.length; i++) textLine('l$i', lines[i]),
    ]),
    stock: [
      macroFood('lang', 'Langkornreis', 800),
      macroFood('basmati', 'Basmatireis', 500),
    ],
    others: [
      risotto({'lang': 240}),
    ],
  );
  return w;
}

Future<void> _elsewhere(PickWindow w, Future<void> Function() change) async {
  await w.tester.runAsync(change);
  await w.harness.idle(w.tester);
}

void main() {
  group('P23', () {
    testWidgets('P23: Langkornreis is eaten up elsewhere: its row goes', (
      tester,
    ) async {
      final w = await _open(tester);
      await w.tapCard('Hab ich');

      final repo = w.harness.cook.inventory;
      await _elsewhere(
        w,
        () => repo.replaceItems([
          for (final item in repo.items)
            if (item.id != 'lang') item,
        ]),
      );

      expect(w.pickRow('lang'), findsNothing);
      expect(w.pickRow('basmati'), findsOneWidget);
    });

    testWidgets('P23: another cooking holds 300 g more: "260 g da"', (
      tester,
    ) async {
      final w = await _open(tester);
      await w.tapCard('Hab ich');
      expect(w.flat(w.pickRow('lang')), contains('560 g da'));

      await w.harness.store(tester, risotto({'lang': 300}, id: 'recipe-t3'));
      await w.harness.idle(tester);

      expect(w.flat(w.pickRow('lang')), contains('260 g da'));
    });

    testWidgets('P23: I tap Langkornreis just as it is gone: "Diesen Artikel '
        'gibt es nicht mehr im Vorrat." in the sheet, nothing changes, the '
        'sheet stays', (tester) async {
      final w = await _open(tester);
      await w.tapCard('Hab ich');
      final repo = w.harness.cook.inventory;
      // Gone for the page's next read, before the sheet has heard of it.
      repo.items = [
        for (final item in repo.items)
          if (item.id != 'lang') item,
      ];

      await w.tap(w.pickRow('lang'));

      expect(
        w.sheetText,
        contains('Diesen Artikel gibt es nicht mehr im Vorrat.'),
      );
      expect(w.sheet, findsOneWidget);
      expect((await w.stored()).reservations, isEmpty);
    });
  });

  group('P24', () {
    testWidgets('P24: the line is answered "Weglassen" elsewhere, then I pick '
        'Langkornreis: the later answer holds', (tester) async {
      final w = await _open(tester);
      await w.tapCard('Hab ich');
      await _elsewhere(
        w,
        () => w.harness.cook.runs.mutate(
          vorbereitenRunId,
          (run) => run.settle('l0', const LineIgnored()),
        ),
      );

      await w.tap(w.pickRow('basmati'));

      final stored = await w.stored();
      expect(stored.lineOf('l0')!.settlement, isA<LineAssigned>());
      expect(stored.reservations, {'basmati': 240});
    });

    testWidgets('P24: the line is answered while the card asks for it: the '
        'card moves on to the next open line', (tester) async {
      final w = await _open(
        tester,
        lines: const ['240 g Reis', '200 g Karotten'],
      );
      expect(w.flat(w.card), contains('Reis'));

      await _elsewhere(
        w,
        () => w.harness.cook.runs.mutate(
          vorbereitenRunId,
          (run) => run.settle('l0', const LineIgnored()),
        ),
      );

      expect(w.flat(w.card), contains('Karotten'));
    });

    testWidgets('P24: the line is removed while its sheet is open: "Diese '
        'Zutat gibt es in diesem Kochen nicht mehr." in the sheet, nothing is '
        'saved', (tester) async {
      final w = await _open(
        tester,
        lines: const ['240 g Reis', '200 g Karotten'],
      );
      await w.tapCard('Hab ich');
      await _elsewhere(
        w,
        () => w.harness.cook.runs.mutate(
          vorbereitenRunId,
          (run) => run.removeLine('l0'),
        ),
      );

      await w.tap(w.pickRow('basmati'));

      expect(
        w.sheetText,
        contains('Diese Zutat gibt es in diesem Kochen nicht mehr.'),
      );
      expect((await w.stored()).reservations, isEmpty);
    });

    testWidgets('P24: "Auswahl zurücknehmen" elsewhere while "Alles bereit" '
        'shows: the page shows the card of that line, "Noch 1 offen"', (
      tester,
    ) async {
      final w = await PickWindow.open(
        tester,
        run: runOf([pickedLine('l0', '240 g Reis', 'lang', 240)]),
        stock: [macroFood('lang', 'Langkornreis', 800)],
      );
      Finder openCard() =>
          find.descendant(of: w.card, matching: find.text('Hab ich'));
      expect(openCard(), findsNothing);

      await _elsewhere(
        w,
        () => w.harness.cook.runs.mutate(
          vorbereitenRunId,
          (run) => run.settle('l0', const LineOpen()),
        ),
      );

      expect(openCard(), findsOneWidget);
      expect(w.screen, contains('Noch 1 offen'));
    });

    testWidgets('P24: the cooking is gone while the sheet is open: "Dieses '
        'Kochen gibt es nicht mehr." with "Zum Kochbuch"', (tester) async {
      final w = await _open(tester);
      await w.tapCard('Hab ich');

      await _elsewhere(w, () => w.harness.cook.removeRun(vorbereitenRunId));

      expect(w.screen, contains('Dieses Kochen gibt es nicht mehr.'));
      expect(w.screen, contains('Zum Kochbuch'));
    });
  });
}
