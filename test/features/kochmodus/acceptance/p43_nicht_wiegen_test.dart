import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';

import '../kochmodus_fixtures.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_harness.dart';
import 'kochen_lines_harness.dart';
import 'p13_pick_fixtures.dart';
import 'p43_harness.dart';
import 'recipe_step_acceptance_harness.dart';
import 'vorbereiten_harness.dart';

// P43: "Nicht wiegen" does what "Mit KI schätzen" does (P19, GF14 to GF16):
// the line gets an estimated food with exactly what it needs, stored as an
// assigned line that is also in the list of not weighed lines ("nicht
// gewogen"). The tap answers at once; until the estimate comes, or when it
// fails, the line is stored ignored plus not weighed, its value unknown.
//
// Every test here drives the card or a sheet by its tap. The estimate is the
// fake of the search (`PickSeams`), so "the plain food first, else the AI"
// is told by what the AI was asked (`PickQueries.estimates`).

const _zucker = PlainFood('zucker', 'Zucker', kcal: 400, carbs: 100);

void main() {
  group('P43: the table', () {
    testWidgets('P43: "1 TL Zucker", the plain food is known: "Nicht wiegen" '
        'answers at once, the line gets the plain food with exactly what it '
        'needs, "nicht gewogen", nothing from my Vorrat', (tester) async {
      final e = await Estimating.open(
        tester,
        run: vorbereitenRun([
          textLine('z', '1 TL Zucker'),
          textLine('k', '200 g Karotten'),
        ]),
        plainFoods: const [_zucker],
        stock: [food('zucker-vorrat', 'Zucker', 1000)],
      );

      await e.tapOnCard('Nicht wiegen');

      // The card has moved on.
      expect(e.flat(e.card), contains('Karotten'));
      expect(e.flat(e.card), isNot(contains('Zucker')));
      expect(e.textsOf(e.row('z')), saysWeightRow);
      final run = await e.stored();
      final line = run.lineOf('z')!;
      expect(line.settlement, isA<LineAssigned>());
      final taken = takenItemIds(line);
      expect(taken, hasLength(1));
      expect(line.addedItemIds, taken, reason: 'a food of this cooking');
      expect(run.isNotWeighed('z'), isTrue);
      // The plain food answered; the AI was not asked.
      expect(e.queries.estimates, isEmpty);
      // Nothing is held or taken from the Vorrat of the household.
      expect(run.reservations.keys, isNot(contains('zucker-vorrat')));
      final stock = await e.tester.runAsync(
        () => e.harness.cook.storedItem('zucker-vorrat'),
      );
      expect(stock!.currentAmount, 1000);
    });

    testWidgets('P43: "2 TL Paprikapulver", no plain food: the AI estimate '
        'for the line, "nicht gewogen", nothing from my Vorrat', (
      tester,
    ) async {
      final e = await Estimating.open(
        tester,
        run: vorbereitenRun([
          textLine('p', '2 TL Paprikapulver'),
          textLine('k', '200 g Karotten'),
        ]),
        stock: [food('paprika-vorrat', 'Paprikapulver', 100)],
      );

      await e.tapOnCard('Nicht wiegen');

      expect(e.queries.estimates, hasLength(1));
      expect(e.queries.estimates.single, contains('Paprikapulver'));
      expect(e.textsOf(e.row('p')), saysWeightRow);
      final run = await e.stored();
      final line = run.lineOf('p')!;
      expect(line.settlement, isA<LineAssigned>());
      expect(line.addedItemIds, takenItemIds(line));
      expect(line.addedItemIds, hasLength(1));
      expect(run.isNotWeighed('p'), isTrue);
      expect(run.reservations.keys, isNot(contains('paprika-vorrat')));
    });

    testWidgets('P43: "2 TL Paprikapulver" while the estimate is on its way: '
        '"nicht gewogen", stored as before this change (left out, not '
        'weighed), the card has moved on; when it comes, the line has its '
        'food', (tester) async {
      final e = await Estimating.open(
        tester,
        run: vorbereitenRun([
          textLine('p', '2 TL Paprikapulver'),
          textLine('k', '200 g Karotten'),
        ]),
        gated: true,
      );

      await e.tapOnCard('Nicht wiegen');

      expect(e.flat(e.card), contains('Karotten'));
      expect(e.textsOf(e.row('p')), contains('nicht gewogen'));
      final waiting = await e.stored();
      expect(waiting.lineOf('p')!.settlement, const LineIgnored());
      expect(waiting.isNotWeighed('p'), isTrue);
      expect(waiting.lineOf('p')!.addedItemIds, isEmpty);

      await e.release();

      final arrived = await e.stored();
      expect(arrived.lineOf('p')!.settlement, isA<LineAssigned>());
      expect(arrived.isNotWeighed('p'), isTrue);
      expect(e.textsOf(e.row('p')), saysWeightRow);
    });

    for (final (name, failing) in [
      ('offline', true),
      ('the estimate failed', false),
    ]) {
      testWidgets('P43: "2 TL Paprikapulver", $name: "nicht gewogen", stored '
          'as before this change, and nothing asks again by itself', (
        tester,
      ) async {
        final e = await Estimating.open(
          tester,
          run: vorbereitenRun([
            textLine('p', '2 TL Paprikapulver'),
            textLine('k', '200 g Karotten'),
          ]),
          offline: failing,
          estimateFails: !failing,
        );

        await e.tapOnCard('Nicht wiegen');
        final asked = e.queries.estimates.length;
        await e.waitAWhile();

        expect(asked, lessThanOrEqualTo(1));
        expect(
          e.queries.estimates,
          hasLength(asked),
          reason: 'no second ask by itself',
        );
        final run = await e.stored();
        expect(run.lineOf('p')!.settlement, const LineIgnored());
        expect(run.isNotWeighed('p'), isTrue);
        expect(e.textsOf(e.row('p')), contains('nicht gewogen'));
        expect(e.flat(e.card), contains('Karotten'));
        expect(e.sheet, findsNothing);
      });
    }

    testWidgets('P43: "Salz und Pfeffer" without an amount, online: the line '
        'gets what "Mit KI schätzen" gives such a line, "nicht gewogen"', (
      tester,
    ) async {
      final e = await Estimating.open(
        tester,
        run: vorbereitenRun([
          textLine('s', 'Salz und Pfeffer'),
          textLine('k', '200 g Karotten'),
        ]),
      );

      await e.tapOnCard('Nicht wiegen');

      final run = await e.stored();
      final line = run.lineOf('s')!;
      expect(line.settlement, isA<LineAssigned>());
      expect(line.addedItemIds, takenItemIds(line));
      expect(line.addedItemIds, hasLength(1));
      expect(run.isNotWeighed('s'), isTrue);
      expect(e.textsOf(e.row('s')), saysStateRow);
    });

    testWidgets('P43: "Pfeffer", "Weglassen": "weggelassen", nothing is '
        'estimated, nothing counts', (tester) async {
      final e = await Estimating.open(
        tester,
        run: vorbereitenRun([
          textLine('f', 'Pfeffer'),
          textLine('k', '200 g Karotten'),
        ]),
        plainFoods: const [_zucker],
      );

      await e.tapOnCard('Weglassen');
      await e.waitAWhile();

      final run = await e.stored();
      expect(run.lineOf('f')!.settlement, const LineIgnored());
      expect(run.isNotWeighed('f'), isFalse);
      expect(run.lineOf('f')!.addedItemIds, isEmpty);
      expect(e.queries.estimates, isEmpty);
      expect(e.textsOf(e.row('f')), contains('weggelassen'));
      expect(e.textsOf(e.row('f')), isNot(contains('nicht gewogen')));
    });
  });

  group('P43: "Nicht wiegen" in the sheet of a row (P8, P28)', () {
    testWidgets('P28 (changed 2026-12-26, "abziehen"): a picked line, "Nicht '
        'wiegen": the pick stays, the line takes 6 g of my jar, the row says '
        '"nicht gewogen · ≈ 6 g"', (tester) async {
      final e = await Estimating.open(
        tester,
        run: vorbereitenRun([
          pickedLine(
            'p',
            '2 TL Paprikapulver',
            'paprika-vorrat',
            6,
            conversion: const CookLineConversion(
              amountPerPiece: 3,
              unit: TemplateIngredientUnit.gram,
            ),
          ),
        ]),
        stock: [food('paprika-vorrat', 'Paprikapulver', 100)],
      );

      await e.tapRowAction('p', 'Nicht wiegen');

      final run = await e.stored();
      final line = run.lineOf('p')!;
      expect(line.settlement, isA<LineAssigned>());
      expect(takenItemIds(line), ['paprika-vorrat']);
      expect((line.settlement as LineAssigned).takes.single.amount, 6);
      expect(run.reservations, {'paprika-vorrat': 6});
      expect(run.isNotWeighed('p'), isTrue);
      expect(e.queries.estimates, isEmpty, reason: 'no estimate is asked');
      expect(e.textsOf(e.row('p')), contains('nicht gewogen · ≈ 6 g'));
    });

    testWidgets('P43: "Nicht wiegen" then, before the estimate comes, '
        '"Auswahl zurücknehmen": the line stays open (P12); the late '
        'estimate changes nothing', (tester) async {
      final e = await Estimating.open(
        tester,
        run: vorbereitenRun([textLine('p', '2 TL Paprikapulver')]),
        gated: true,
      );
      await e.tapOnCard('Nicht wiegen');

      await e.tapRowAction('p', 'Auswahl zurücknehmen');
      await e.release();

      final run = await e.stored();
      expect(run.lineOf('p')!.settlement, const LineOpen());
      expect(run.isNotWeighed('p'), isFalse);
      expect(run.reservations, isEmpty);
      expect(find.text('Noch 1 offen'), findsOneWidget);
    });

    testWidgets('P43: "Nicht wiegen" then, before the estimate comes, '
        '"Weglassen": the line stays "weggelassen"; the late estimate '
        'changes nothing', (tester) async {
      final e = await Estimating.open(
        tester,
        run: vorbereitenRun([textLine('p', '2 TL Paprikapulver')]),
        gated: true,
      );
      await e.tapOnCard('Nicht wiegen');

      await e.tapRowAction('p', 'Weglassen');
      await e.release();

      final run = await e.stored();
      expect(run.lineOf('p')!.settlement, const LineIgnored());
      expect(run.isNotWeighed('p'), isFalse);
      expect(run.reservations, isEmpty);
      expect(e.textsOf(e.row('p')), contains('weggelassen'));
    });
  });

  group('P43: "Nicht wiegen" in the sheet "Wiegen" of a step (K41)', () {
    testWidgets('P43, P28 (2026-12-26, "abziehen"): the tile says "nicht '
        'gewogen" at once; the line keeps my pick and takes from it, no '
        'estimate is asked', (tester) async {
      final queries = PickQueries();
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
      await tester.tap(find.byKey(tileKey('line-0')));
      await harness.idle(tester);

      await tester.tap(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text('Nicht wiegen'),
        ),
      );
      await harness.idle(tester);

      final text = joined(tester, find.byKey(tileKey('line-0')));
      expect(text, contains('nicht gewogen'));
      expect(text, isNot(contains('wiegen')));
      final run = await stored(tester, harness);
      final line = run.lineOf('line-0')!;
      expect(line.settlement, isA<LineAssigned>());
      expect(takenItemIds(line), ['paprika']);
      expect(line.addedItemIds, isEmpty, reason: 'no food of an estimate');
      expect(run.isNotWeighed('line-0'), isTrue);
      expect(run.reservations.keys, contains('paprika'));
      expect(queries.estimates, isEmpty, reason: 'no estimate is asked');
    });
  });
}
