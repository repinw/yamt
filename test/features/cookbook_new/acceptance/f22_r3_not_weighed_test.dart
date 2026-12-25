// R3 + P43 (kochmodus): a running cooking with a line "nicht gewogen" shows
// its values as estimated ("≈"), also when every line is answered: the line
// counts its estimated food, or nothing is known of it yet (never 0). A line
// left out ("Weglassen") alone gives no "≈". Through the providers of the
// page and the Kochbuch card.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'recipe_page_harness.dart';

void main() {
  // The table rows need the real font.
  setUpAll(loadRealFonts);

  const near = 0.5;
  // 800 g of it: 400 kcal, i.e. 100 kcal per portion of 4.
  final kohl = vorratItem('i-kohl', kcal: 50, protein: 2, carbs: 5, fat: 1);
  // The food that "Nicht wiegen" estimated; 100 g of it: 200 kcal.
  final estimate = vorratItem(
    'i-est',
    kcal: 200,
    protein: 4,
    carbs: 10,
    fat: 8,
  );

  // The Original with every line answered: line 1 takes the Kohl, the lines 2
  // to 4 are left out; [first] is the answer of line 0.
  CookRun answered(LineSettlement first, {bool added = false}) {
    final run = runOf(
      originalLines,
      settle: {
        0: first,
        1: takes('i-kohl', 800),
        2: const LineIgnored(),
        3: const LineIgnored(),
        4: const LineIgnored(),
      },
    );
    if (!added) return run;
    return run.copyWith(
      lines: [
        for (final line in run.lines)
          if (line.id == 'line-0')
            line.copyWith(addedItemIds: const ['i-est'])
          else
            line,
      ],
    );
  }

  Future<ShownApp> open(CookRun run) =>
      ShownApp.open(runs: [run], items: [kohl, estimate]);

  test('R3, P43: all answered, a line "nicht gewogen" with its estimated '
      'food: "≈" on the page and on the card', () async {
    final run = answered(
      takes('i-est', 100),
      added: true,
    ).withEstimateNotWeighed('line-0');
    expect(run.isNotWeighed('line-0'), isTrue);
    final app = await open(run);

    final portion = (await shownPortion(app))!;
    expect(portion.estimated, isTrue);
    expect(portion.openLines, 0);
    // The estimated food counts: (400 + 200) kcal / 4.
    expect(portion.facts.kcal, closeTo(150, near));
    final card = (await cardPortion(app))!;
    expect(card.estimated, isTrue);
    expect(card.values.kcal, closeTo(150, near));
  });

  test('R3, P43: all answered, a line "nicht gewogen" without an estimate: '
      '"≈" too, its part is unknown, never 0', () async {
    final run = answered(const LineIgnored()).withNotWeighed('line-0');
    expect(run.isNotWeighed('line-0'), isTrue);
    final app = await open(run);

    final portion = (await shownPortion(app))!;
    expect(portion.estimated, isTrue);
    expect(portion.openLines, 0);
    final card = (await cardPortion(app))!;
    expect(card.estimated, isTrue);
  });

  test('R3, P43: the same line left out ("Weglassen"): the values are '
      'exact, no "≈"', () async {
    final run = answered(const LineIgnored())
        .copyWith(notWeighed: const <String>{});
    expect(run.isNotWeighed('line-0'), isFalse);
    final app = await open(run);

    final portion = (await shownPortion(app))!;
    expect(portion.estimated, isFalse);
    expect(portion.facts.kcal, closeTo(100, near));
    expect((await cardPortion(app))!.estimated, isFalse);
  });

  test(
    'R3, P43: "nicht gewogen" on a line the recipe itself leaves out '
    '(the Original ignores the Kümmel): the values are exact, no "≈"',
    () async {
      final run = answered(const LineIgnored())
          .copyWith(notWeighed: const <String>{})
          .withNotWeighed('line-4');
      expect(run.isNotWeighed('line-4'), isTrue);
      final app = await open(run);

      final portion = (await shownPortion(app))!;
      expect(portion.estimated, isFalse);
      expect(portion.facts.kcal, closeTo(100, near));
      final card = (await cardPortion(app))!;
      expect(card.estimated, isFalse);
      expect(card.values.kcal, closeTo(100, near));
    },
  );

  testWidgets('R3, R4, P43: the page of a cooking with a line "nicht gewogen" '
      'without an estimate: "≈" before the kcal of the strip, an unknown '
      'nutrient "–" in the table, never 0', (tester) async {
    final run = answered(const LineIgnored()).withNotWeighed('line-0');
    await tester.runAsync(() async {});
    await openRecipePage(tester, runs: [run], items: [kohl, estimate]);

    expect(
      textOf(find.byKey(key('recipe-values'))),
      startsWith('≈ '),
      reason: 'the part of the line is unknown, so the values are estimated',
    );
    final rows = tableRows(tester);
    expect(rows['davon Zucker'], '–');
    expect(rows['Salz'], '–');
    expect(rows['Brennwert'], startsWith('≈'));
  });
}
