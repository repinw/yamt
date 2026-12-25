// R3 (while a cooking runs) and F7: one portion of a running cooking is the
// real values of the Vorrat items the cook chose plus the estimate of each
// line that is still open or waits on the shopping list. The estimate that
// counts is the one of the Fassung the cooking started with, line by line.
// Through the providers of the page and the Kochbuch card.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_version.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';

import 'shown_harness.dart';
import 'shown_page.dart';

void main() {
  const near = 0.5;

  // 800 g of it: 400 kcal, 16 g protein, 40 g carbs, 8 g fat.
  final kohl = vorratItem('i-kohl', kcal: 50, protein: 2, carbs: 5, fat: 1);
  // 100 g of it: 130 kcal, 3 g protein, 28 g carbs, 0,3 g fat.
  final reis = vorratItem('i-reis', kcal: 130, protein: 3, carbs: 28, fat: 0.3);

  Future<ShownApp> open(
    CookRun run, {
    List<RecipeVersion> versions = const [],
  }) => ShownApp.open(versions: versions, runs: [run], items: [kohl, reis]);

  Future<void> expectPortion(
    ShownApp app, {
    required double kcal,
    required double protein,
    required double carbs,
    required double fat,
    required bool estimated,
    required int open,
  }) async {
    final portion = (await shownPortion(app))!;
    expect(portion.facts.kcal, closeTo(kcal, near));
    expect(portion.facts.protein, closeTo(protein, near));
    expect(portion.facts.carbs, closeTo(carbs, near));
    expect(portion.facts.fat, closeTo(fat, near));
    // The Vorrat items and the estimate bring four values; the rest is
    // unknown, never 0.
    expect(portion.facts.saturatedFat, isNull);
    expect(portion.facts.sugar, isNull);
    expect(portion.facts.fiber, isNull);
    expect(portion.facts.salt, isNull);
    expect(portion.estimated, estimated);
    expect(portion.openLines, open);
    // The Kochbuch card shows the same numbers.
    final card = (await cardPortion(app))!;
    expect(card.values.kcal, closeTo(kcal, near));
    expect(card.values.protein, closeTo(protein, near));
    expect(card.values.carbs, closeTo(carbs, near));
    expect(card.values.fat, closeTo(fat, near));
    expect(card.estimated, estimated);
  }

  test(
    'R3: a cooking of the Original: the chosen item plus the estimate of '
    'the open and the waiting lines, a left out line counts nowhere',
    () async {
      final run = runOf(
        originalLines,
        settle: {
          1: takes('i-kohl', 800),
          3: const LineShopping(),
          4: const LineIgnored(),
        },
      );
      // Lines 0, 2, 3 are still open or wait: (1000 + 80 + 40) kcal / 4, plus
      // the 400 kcal of the Kohl / 4.
      await expectPortion(
        await open(run),
        kcal: 380,
        protein: 32,
        carbs: 24,
        fat: 9,
        estimated: true,
        open: 3,
      );
    },
  );

  test('R3: a cooking of a Fassung with FEWER lines takes the estimate of '
      "that Fassung per line, not the Original's", () async {
    final run = runOf(
      hackLines,
      versionId: 'v-hack',
      steps: hackSteps,
      settle: {1: takes('i-kohl', 800)},
    );
    // Lines 0, 2, 3 open: (600 + 80 + 40) kcal / 4 = 180, plus 100.
    await expectPortion(
      await open(run, versions: [hackVersion()]),
      kcal: 280,
      protein: 22,
      carbs: 19,
      fat: 6.5,
      estimated: true,
      open: 3,
    );
  });

  test('R3: a cooking of a Fassung with MORE lines: every value lands on '
      'its own line', () async {
    final run = runOf(
      reisLines,
      versionId: 'v-reis',
      basePortions: 6,
      settle: {0: takes('i-reis', 100), 5: const LineIgnored()},
    );
    // Lines 1 to 4 open: (1000 + 200 + 80 + 40) kcal / 6 = 220, plus the
    // 130 kcal of the Reis / 6 = 21,67.
    await expectPortion(
      await open(run, versions: [reisVersion()]),
      kcal: 241.67,
      protein: 22.5,
      carbs: 15.67,
      fat: 5.55,
      estimated: true,
      open: 4,
    );
  });

  test('R3: an estimate without values per line gives the whole estimate of '
      'the cooked Fassung, estimated', () async {
    final byHand = fassung('v-hand', lines: hackLines, kcalPerPortion: 300);
    final run = runOf(
      hackLines,
      versionId: 'v-hand',
      settle: {1: takes('i-kohl', 800)},
    );
    await expectPortion(
      await open(run, versions: [byHand]),
      kcal: 300,
      protein: 30,
      carbs: 15,
      fat: 7.5,
      estimated: true,
      open: 3,
    );
  });

  test('R3: no line open: only real values, no "≈", nothing open', () async {
    final run = runOf(
      originalLines,
      settle: {
        0: takes('i-kohl', 500),
        1: takes('i-kohl', 800),
        2: const LineIgnored(),
        3: const LineIgnored(),
        4: const LineIgnored(),
      },
    );
    // 650 kcal, 26 g protein, 65 g carbs, 13 g fat, for 4 portions.
    await expectPortion(
      await open(run),
      kcal: 162.5,
      protein: 6.5,
      carbs: 16.25,
      fat: 3.25,
      estimated: false,
      open: 0,
    );
  });

  test('F19/R3: the Fassung of the cooking was deleted, all lines settled '
      'from the Vorrat: the real values, no estimate needed', () async {
    final run = runOf(
      hackLines,
      versionId: 'v-gone',
      steps: hackSteps,
      settle: {
        0: takes('i-kohl', 500),
        1: takes('i-kohl', 800),
        2: const LineIgnored(),
        3: const LineIgnored(),
      },
    );
    await expectPortion(
      await open(run),
      kcal: 162.5,
      protein: 6.5,
      carbs: 16.25,
      fat: 3.25,
      estimated: false,
      open: 0,
    );
  });

  test('F19/R3: the Fassung of the cooking was deleted and lines are open: '
      "never the Original's values, never 0", () async {
    final run = runOf(
      hackLines,
      versionId: 'v-gone',
      steps: hackSteps,
      settle: {1: takes('i-kohl', 800)},
    );
    final gone = await open(run);
    expect(await shownPortion(gone), isNull);
    expect(await cardPortion(gone), isNull);

    final none = await open(
      runOf(hackLines, versionId: 'v-gone', steps: hackSteps),
    );
    expect(await shownPortion(none), isNull);
    expect(await cardPortion(none), isNull);
  });

  test('R3: a cooking of the Original with the Fassung of the page chosen '
      "is still the Original's cooking", () async {
    final run = runOf(originalLines, settle: {1: takes('i-kohl', 800)});
    final cooking = await open(run, versions: [hackVersion()]);
    controllerOf(cooking).showVersion('v-hack');
    // Lines 0, 2, 3, 4 open: (1000 + 80 + 40 + 8) kcal / 4 = 282 and 100.
    await expectPortion(
      cooking,
      kcal: 382,
      protein: 32.2,
      carbs: 24.1,
      fat: 9.05,
      estimated: true,
      open: 4,
    );
  });
}
