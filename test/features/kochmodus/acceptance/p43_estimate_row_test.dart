import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_estimates_sheet.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_portion_step.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import '../kochmodus_fixtures.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_harness.dart';
import 'kochen_lines_harness.dart';
import 'line_menu_harness.dart';
import 'p43_harness.dart';
import 'recipe_step_acceptance_harness.dart';
import 'vorbereiten_harness.dart';

// P43, K40, K62: once the estimate of a "Nicht wiegen" line has a weight, the
// line says how much we assume: "nicht gewogen · ≈ 5 g", the same wording on
// the rows of "Vorbereiten" and "Alles bereit", on the tiles (a step, "Mise en
// place"), in the view "Zutaten" and on "Portionen" ("Ansehen"). Without a
// weight, while the estimate is on its way, or offline, only "nicht gewogen".
//
// A stored estimated line is an assigned line whose take is a food that this
// cooking added (`addedItemIds`), also in the list of not weighed lines. The
// household owns that food (an item named like the line).

const _withWeight = 'nicht gewogen · ≈ 5 g';

/// The food the estimate made, 100 g of it.
InventoryItem _estimateFood() =>
    stockItem('est', 100).copyWith(name: 'Paprikapulver');

/// A line "nicht gewogen" whose estimate is there with [grams].
CookRunLine _estimated(String id, String text, int grams) => textLine(
  id,
  text,
  settlement: assigned({'est': grams}),
  addedItemIds: const ['est'],
);

void main() {
  group('P43: the table "Estimate / Shows" on "Vorbereiten"', () {
    for (final (text, grams, shows) in [
      ('2 TL Paprikapulver', 5, '≈ 5 g'),
      ('1 Prise Salz', 1, '≈ 1 g'),
    ]) {
      testWidgets('P43: "$text", the estimate is there with $grams g: its '
          'row says "$shows" and "nicht gewogen"', (tester) async {
        final e = await Estimating.open(
          tester,
          run: vorbereitenRun([
            _estimated('p', text, grams),
            textLine('k', '200 g Karotten'),
          ]).withEstimateNotWeighed('p'),
          stock: [_estimateFood()],
        );

        expect(e.textsOf(e.row('p')), containsAll([shows, 'nicht gewogen']));
      });
    }

    testWidgets('P43: "Salz und Pfeffer", the estimate is there but has no '
        'weight: its row says only "nicht gewogen"', (tester) async {
      final e = await Estimating.open(
        tester,
        run: vorbereitenRun([
          _estimated('s', 'Salz und Pfeffer', 0),
          textLine('k', '200 g Karotten'),
        ]).withEstimateNotWeighed('s'),
        stock: [_estimateFood()],
      );

      expect(e.textsOf(e.row('s')), contains('nicht gewogen'));
      expect(e.flat(e.row('s')), isNot(contains('≈')));
    });

    for (final (name, offline, estimateFails) in [
      ('offline', true, false),
      ('the estimate failed', false, true),
    ]) {
      testWidgets('P43: "2 TL Paprikapulver", $name: its row says only '
          '"nicht gewogen", no number', (tester) async {
        final e = await Estimating.open(
          tester,
          run: vorbereitenRun([
            textLine('p', '2 TL Paprikapulver'),
            textLine('k', '200 g Karotten'),
          ]),
          offline: offline,
          estimateFails: estimateFails,
        );

        await e.tapOnCard('Nicht wiegen');
        await e.waitAWhile();

        expect(e.textsOf(e.row('p')), contains('nicht gewogen'));
        expect(e.flat(e.row('p')), isNot(contains('≈')));
      });
    }

    testWidgets('P43: "2 TL Paprikapulver" while the estimate is on its way: '
        'only "nicht gewogen"; when it comes, the text appears with the '
        'weight (a late estimate)', (tester) async {
      final e = await Estimating.open(
        tester,
        run: vorbereitenRun([
          textLine('p', '2 TL Paprikapulver'),
          textLine('k', '200 g Karotten'),
        ]),
        gated: true,
      );

      await e.tapOnCard('Nicht wiegen');

      expect(e.textsOf(e.row('p')), contains('nicht gewogen'));
      expect(e.flat(e.row('p')), isNot(contains('≈')));

      await e.release();

      expect(e.textsOf(e.row('p')), saysWeightRow);
    });

    testWidgets('P43: the answer "Nicht wiegen" on the card gives the row the '
        'weight, in the unit of the line', (tester) async {
      final e = await Estimating.open(
        tester,
        run: vorbereitenRun([
          textLine('p', '2 TL Paprikapulver'),
          textLine('k', '200 g Karotten'),
        ]),
      );

      await e.tapOnCard('Nicht wiegen');

      expect(e.textsOf(e.row('p')), saysWeightRow);
    });
  });

  group('P43: "Alles bereit"', () {
    testWidgets('P43: the row of a "nicht gewogen" line with its estimate says '
        '"nicht gewogen · ≈ 5 g"', (tester) async {
      final e = await Estimating.open(
        tester,
        run: vorbereitenRun([
          _estimated('p', '2 TL Paprikapulver', 5),
          pickedLine('h', '800 g Hack', 'hack', 800),
        ]).withEstimateNotWeighed('p'),
        stock: [_estimateFood(), food('hack', 'Hack', 2000)],
      );

      expect(e.flat(e.card), contains('Alles bereit'));
      expect(e.textsOf(e.row('p')), containsAll(['≈ 5 g', 'nicht gewogen']));
    });

    testWidgets('P43: without a weight (on its way, offline) the row says only '
        '"nicht gewogen"', (tester) async {
      final e = await Estimating.open(
        tester,
        run: vorbereitenRun([
          textLine('p', '2 TL Paprikapulver'),
          pickedLine('h', '800 g Hack', 'hack', 800),
        ]),
        stock: [food('hack', 'Hack', 2000)],
        gated: true,
      );

      await e.tapOnCard('Nicht wiegen');

      expect(e.flat(e.card), contains('Alles bereit'));
      expect(e.textsOf(e.row('p')), contains('nicht gewogen'));
      expect(e.flat(e.row('p')), isNot(contains('≈')));

      await e.release();

      expect(e.textsOf(e.row('p')), saysWeightRow);
    });
  });

  group('P43, K40, K62: the tiles, "Zutaten" and "Portionen"', () {
    late KochmodusCookingHarness harness;

    setUp(() async => harness = await KochmodusCookingHarness.open());

    Future<void> open(
      WidgetTester tester, {
      bool mise = false,
      bool withGuide = true,
      int grams = 5,
      CookRunStep? at,
      List<CookMealDraft> meals = const [],
    }) => openLines(
      tester,
      harness,
      lines: const ['2 TL Paprikapulver'],
      foods: const ['Paprikapulver'],
      settlements: [
        assigned({'est': grams}),
      ],
      stock: [_estimateFood()],
      mise: mise,
      withGuide: withGuide,
      estimated: const {'line-0'},
      at: at,
      meals: meals,
      edits: {
        0: (line) => line.copyWith(addedItemIds: const ['est']),
      },
    );

    Finder tile() => find.byKey(tileKey('line-0'));

    for (final mise in [false, true]) {
      testWidgets('K40: the tile ${mise ? 'on "Bereitlegen"' : 'at a step'} '
          'says "2 TL Paprikapulver" and "nicht gewogen · ≈ 5 g", never '
          '"wiegen"', (tester) async {
        await open(tester, mise: mise);

        final text = joined(tester, mise ? prepTile(0) : tile());
        expect(text, contains('Paprikapulver'));
        // K88: on a tile the state is one line with the dot, or "nicht
        // gewogen" over "≈ 5 g" without it.
        expect(
          RegExp(r'nicht gewogen( ·)?\s≈ 5 g').hasMatch(text),
          isTrue,
          reason: text,
        );
        expect(text, isNot(contains('wiegen')));
        expect(text, isNot(contains('Gewicht fehlt')));
      });

      testWidgets('K40: the tile ${mise ? 'on "Bereitlegen"' : 'at a step'} '
          'of an estimate without a weight says only "nicht gewogen"', (
        tester,
      ) async {
        await open(tester, mise: mise, grams: 0);

        final text = joined(tester, mise ? prepTile(0) : tile());
        expect(text, contains('nicht gewogen'));
        expect(text, isNot(contains('≈')));
        expect(text, isNot(contains('wiegen')));
      });
    }

    testWidgets('K40: the row in "Zutaten" says "nicht gewogen · ≈ 5 g · '
        'Schritt 1", with no button "Wiegen"', (tester) async {
      await open(tester);
      await tapText(tester, harness, 'Zutaten');

      final row = find.byKey(const ValueKey<String>('line-0'));
      expect(
        find.descendant(
          of: row,
          matching: textExactly('$_withWeight · Schritt 1'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: row, matching: find.text('Wiegen')),
        findsNothing,
      );
    });

    testWidgets('K40: the row in "Zutaten" of an estimate without a weight '
        'says "nicht gewogen · Schritt 1"', (tester) async {
      await open(tester, grams: 0);
      await tapText(tester, harness, 'Zutaten');

      final row = find.byKey(const ValueKey<String>('line-0'));
      expect(
        find.descendant(
          of: row,
          matching: textExactly('nicht gewogen · Schritt 1'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('K40: "Ansehen" on Portionen lists the line among the '
        'estimated lines as "nicht gewogen · ≈ 5 g", not under "Noch zu '
        'wiegen"', (tester) async {
      await open(
        tester,
        withGuide: false,
        at: CookRunStep.portion,
        meals: const [
          CookMealDraft(
            potId: 'pan',
            name: 'Eintopf',
            count: 2,
            inPieces: false,
            grossWeight: 1077 + 400,
          ),
        ],
      );

      await tester.ensureVisible(find.byKey(KochmodusPortionStep.reviewKey));
      await tester.tap(find.byKey(KochmodusPortionStep.reviewKey));
      await harness.idle(tester);

      final sheet = find.byType(KochmodusEstimatesSheet);
      expect(sheet, findsOneWidget);
      final text = joined(tester, sheet);
      expect(text, contains('Paprikapulver'));
      expect(text, contains(_withWeight));
      expect(text, isNot(contains('Noch zu wiegen')));
    });
  });
}
