// R3 and R4 while a cooking runs: a line whose rest waits for the shopping
// counts once among the open lines; a nutrient other than kcal and macros is
// known only when every part of it is, never a partial sum; a chosen Vorrat
// item without complete kcal and macros makes the portion fall back to the
// whole estimate of the cooked Fassung, estimated.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_version.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';

import 'shown_harness.dart';
import 'shown_page.dart';

void main() {
  const near = 0.5;
  // 500 g of it: 20 g sugar.
  final sweet = vorratItem(
    'i-sweet',
    kcal: 50,
    protein: 2,
    carbs: 5,
    fat: 1,
    sugar: 4,
  );
  final plain = vorratItem('i-plain', kcal: 50, protein: 2, carbs: 5, fat: 1);
  final noFat = vorratItem(
    'i-nofat',
    kcal: 50,
    protein: 2,
    carbs: 5,
    fat: null,
  );

  Future<ShownApp> open(CookRun run, {List<RecipeVersion>? versions}) =>
      ShownApp.open(
        versions: versions ?? [hackVersion()],
        runs: [run],
        items: [sweet, plain, noFat],
      );

  // The Original's lines 2 to 4 are left out, so the lines 0 and 1 count.
  Map<int, LineSettlement> rest(Map<int, LineSettlement> two) => {
    ...two,
    2: const LineIgnored(),
    3: const LineIgnored(),
    4: const LineIgnored(),
  };

  test('R3: a line whose rest waits for the shopping counts once', () async {
    final run = runOf(
      originalLines,
      settle: rest({0: const LineIgnored(), 1: takes('i-plain', 300)}),
      extra: const [
        CookRunLine(
          id: 'line-1-rest',
          text: '500 g Spitzkohl',
          origin: CookLineOrigin.added,
          conversion: null,
          amount: null,
          amountPortions: null,
          amountUnit: null,
          settlement: LineShopping(),
          weighed: null,
          potId: null,
          addedItemIds: [],
        ),
      ],
    );
    final portion = (await shownPortion(await open(run)))!;
    expect(portion.openLines, 1);
    expect(portion.estimated, isTrue);
  });

  test('R4: a nutrient is known when every part of it is', () async {
    final run = runOf(
      originalLines,
      settle: rest({0: takes('i-sweet', 500), 1: const LineIgnored()}),
    );
    final facts = (await shownPortion(await open(run)))!.facts;
    // 20 g sugar for 4 portions.
    expect(facts.sugar, closeTo(5, near));
    expect(facts.kcal, isNotNull);
    expect(facts.salt, isNull);
  });

  test('R4: one part unknown makes the sum unknown, never partial', () async {
    final run = runOf(
      originalLines,
      settle: rest({0: takes('i-sweet', 500), 1: takes('i-plain', 800)}),
    );
    final portion = (await shownPortion(await open(run)))!;
    expect(portion.facts.sugar, isNull);
    // The kcal and macros of both are known and add up: (250 + 400) / 4.
    expect(portion.facts.kcal, closeTo(162.5, near));
    expect(portion.estimated, isFalse);
  });

  test(
    'R4: a line still estimated makes the other nutrients unknown',
    () async {
      final run = runOf(
        originalLines,
        settle: {
          0: takes('i-sweet', 500),
          2: const LineIgnored(),
          3: const LineIgnored(),
          4: const LineIgnored(),
        },
      );
      final portion = (await shownPortion(await open(run)))!;
      expect(portion.facts.sugar, isNull);
      expect(portion.facts.kcal, isNotNull);
      expect(portion.estimated, isTrue);
      expect(portion.openLines, 1);
    },
  );

  test('R3: a chosen item without complete kcal and macros: the whole '
      'estimate of the cooked Original, estimated', () async {
    final run = runOf(
      originalLines,
      settle: rest({0: const LineIgnored(), 1: takes('i-nofat', 800)}),
    );
    final app = await open(run);
    final portion = (await shownPortion(app))!;
    expect(portion.facts.kcal, closeTo(332, near));
    expect(portion.facts.protein, closeTo(33.2, near));
    expect(portion.estimated, isTrue);
    expect(portion.openLines, 0);
    final card = (await cardPortion(app))!;
    expect(card.values.kcal, closeTo(332, near));
    expect(card.estimated, isTrue);
  });

  test('R3: the same for a Fassung: its own whole estimate', () async {
    final run = runOf(
      hackLines,
      versionId: 'v-hack',
      steps: hackSteps,
      settle: {
        0: takes('i-nofat', 500),
        1: const LineIgnored(),
        2: const LineIgnored(),
        3: const LineIgnored(),
      },
    );
    final app = await open(run);
    final portion = (await shownPortion(app))!;
    expect(portion.facts.kcal, closeTo(230, near));
    expect(portion.estimated, isTrue);
    expect((await cardPortion(app))!.values.kcal, closeTo(230, near));
  });
}
