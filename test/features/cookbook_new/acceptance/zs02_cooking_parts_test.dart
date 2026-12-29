// ZS2: while a cooking runs, leaving out or swapping a line changes only the
// part of that line in the values of one portion.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';

import 'shown_harness.dart';
import 'shown_page.dart';
import 'zs_fixtures.dart';

final List<InventoryItem> _items = [
  vorratItem('i-china', kcal: 12, fat: 0.25, carbs: 1.5, protein: 1),
  // 6 g of it: 22 kcal, F 1, KH 2, E 1.
  vorratItem(
    'i-paprika',
    kcal: 22 / 0.06,
    fat: 1 / 0.06,
    carbs: 2 / 0.06,
    protein: 1 / 0.06,
  ),
  vorratItem('i-sahne', kcal: 288, fat: 30, carbs: 2, protein: 2),
];

Future<void> _expectStrip(
  CookRun run,
  (int kcal, int fat, int carbs, int protein, int open) expected, {
  bool hasLines = true,
  List<InventoryItem>? items,
  bool estimated = true,
}) async {
  final app = await ShownApp.open(
    recipes: [panRecipe(hasLines: hasLines)],
    runs: [run],
    items: items ?? _items,
  );
  final portion = (await shownPortion(app))!;
  final facts = portion.facts;
  expect((
    facts.kcal!.round(),
    facts.fat!.round(),
    facts.carbs!.round(),
    facts.protein!.round(),
    portion.openLines,
  ), expected);
  expect(portion.estimated, estimated);
}

void main() {
  const out = LineIgnored();

  test('ZS2: nothing answered yet', () async {
    await _expectStrip(runOf(panLines), (631, 29, 61, 30, 9));
  });

  test('ZS2: three lines left out take only their parts away', () async {
    await _expectStrip(runOf(panLines, settle: {3: out, 7: out, 8: out}), (
      617,
      29,
      59,
      29,
      6,
    ));
  });

  test('ZS2: a swapped line counts the chosen food', () async {
    await _expectStrip(
      runOf(
        panLines,
        settle: {1: takes('i-china', 800)},
        swaps: {1: 'Chinakohl'},
      ),
      (605, 29, 56, 29, 8),
    );
  });

  test('ZS2: "Nicht wiegen" with its estimated food', () async {
    await _expectStrip(
      runOf(
        panLines,
        settle: {7: takes('i-paprika', 6)},
      ).withEstimateNotWeighed('line-7'),
      (632, 29, 61, 30, 8),
    );
  });

  test('ZS2: "Nicht wiegen" without its food counts nothing, the other '
      'lines keep their parts', () async {
    // (2524 - 18) / 4; F 115 / 4, KH 242 / 4, E 119 / 4.
    await _expectStrip(runOf(panLines).withNotWeighed('line-7'), (
      627,
      29,
      61,
      30,
      8,
    ));
  });

  test('ZS2: other portions, nothing else changed', () async {
    await _expectStrip(runOf(panLines, portions: 6), (631, 29, 61, 30, 9));
  });

  test('ZS2: 6 portions and a line left out', () async {
    await _expectStrip(runOf(panLines, portions: 6, settle: {3: out}), (
      624,
      29,
      60,
      30,
      8,
    ));
  });

  test('ZS2: a chosen food that lacks a value counts the estimate of its '
      'line, so lines left out stay out', () async {
    await _expectStrip(
      runOf(
        panLines,
        settle: {0: takes('i-hack', 500), 3: out, 7: out, 8: out},
      ),
      (617, 29, 59, 29, 5),
      items: [
        vorratItem('i-hack', kcal: 250, fat: 20, carbs: 0, protein: null),
      ],
    );
  });

  test('ZS2: an added line without a value counts nothing', () async {
    await _expectStrip(
      runOf(panLines, extra: [addedLine('added-1', '50 g Sahne')]),
      (631, 29, 61, 30, 10),
    );
  });

  test('ZS2: the added line with a chosen food counts it', () async {
    await _expectStrip(
      runOf(
        panLines,
        extra: [
          addedLine(
            'added-1',
            '50 g Sahne',
          ).copyWith(settlement: takes('i-sahne', 50)),
        ],
      ),
      (667, 33, 61, 30, 9),
    );
  });

  test('ZS2: what still waits for the shopping counts its share of the '
      'line', () async {
    // 600 of 800 g Spitzkohl are Chinakohl (72 kcal), 200 g wait (50 kcal):
    // (2324 + 72 + 50) / 4.
    await _expectStrip(
      runOf(
        panLines,
        settle: {1: takes('i-china', 600)},
        extra: [
          addedLine(
            'line-1-rest',
            '200 g Spitzkohl',
          ).copyWith(settlement: const LineShopping()),
        ],
      ),
      (612, 29, 57, 29, 9),
    );
  });

  test('ZS2: an estimate without line values shows as it is', () async {
    await _expectStrip(runOf(panLines, settle: {3: out}), (
      675,
      29,
      62,
      41,
      8,
    ), hasLines: false);
  });

  for (final aiEstimated in [true, false]) {
    test(
      'R3: every line answered, the chosen food '
      '${aiEstimated ? 'estimated by the AI: "≈"' : 'exact: no "≈"'}',
      () async {
        await _expectStrip(
          runOf(
            panLines,
            settle: {
              for (var i = 1; i < panLines.length; i += 1) i: out,
              0: takes('i-hack', 500),
            },
          ),
          (250, 25, 0, 10, 0),
          items: [
            vorratItem(
              'i-hack',
              kcal: 200,
              fat: 20,
              carbs: 0,
              protein: 8,
            ).copyWith(aiEstimated: aiEstimated),
          ],
          estimated: aiEstimated,
        );
      },
    );
  }
}
