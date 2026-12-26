import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';

import '../kochmodus_fixtures.dart';
import 'p13_pick_fixtures.dart';
import 'p43_harness.dart';
import 'vorbereiten_harness.dart';

// P43: the values of "Alles bereit" for a line that is "nicht gewogen". With
// its estimate the line counts the estimated food, with "≈" (P43, GF14); until
// the estimate comes, or when it failed, its value is unknown, never 0: the
// values carry "≈" and the note of F17 (cookbook_new).

const _note = 'Wir konnten die Nährwerte noch nicht schätzen.';

// Changed 2026-12-25 (phone test): when another line has values, F17's note is
// replaced by one line "<line>: Nährwerte fehlen" for each unknown line.
const _missing = 'Paprikapulver: Nährwerte fehlen';

// Per 100 g: 100 kcal. 800 g make 800 kcal, per portion of 4: 200 kcal.
const _nutrition = GlobalFoodNutrition(
  qualityStatus: GlobalFoodNutritionQualityStatus.verified,
  per100Kcal: 100,
  per100Protein: 5,
  per100Carbs: 10,
  per100Fat: 20,
);

InventoryItem _hack() =>
    stockItem('hack', 2000, nutrition: _nutrition).copyWith(name: 'Hack');

final CookRunLine _hackLine = pickedLine('a', '800 g Hack', 'hack', 800);

// A zero as a value: "0 kcal", not "10 kcal".
final _zero = RegExp(r'(^|[^\d,.])0 kcal');

void main() {
  testWidgets('P43: the estimate has come: "Alles bereit" counts the estimated '
      'food for the line, with "≈" and no note', (tester) async {
    // 30 g Zucker at 400 kcal per 100 g are 120 kcal; 800 + 120 over 4
    // portions are 230 kcal.
    final e = await Estimating.open(
      tester,
      run: vorbereitenRun([_hackLine, textLine('z', '30 g Zucker')]),
      plainFoods: const [PlainFood('zucker', 'Zucker', kcal: 400, carbs: 100)],
      stock: [_hack()],
    );

    await e.tapOnCard('Nicht wiegen');

    final card = e.flat(e.card);
    expect(card, contains('Alles bereit'));
    expect(card, contains('≈ 230 kcal'));
    expect(card, isNot(contains(_note)));
    expect(card, isNot(matches(_zero)));
  });

  for (final (name, estimateFails, offline) in [
    ('the estimate failed', true, false),
    ('offline', false, true),
  ]) {
    testWidgets('P43: $name: "Alles bereit" carries "≈" and, beside the known '
        'line, "Paprikapulver: Nährwerte fehlen" in place of the note of F17; '
        'the line counts nothing and never 0', (tester) async {
      final e = await Estimating.open(
        tester,
        run: vorbereitenRun([_hackLine, textLine('p', '2 TL Paprikapulver')]),
        estimateFails: estimateFails,
        offline: offline,
        stock: [_hack()],
      );

      await e.tapOnCard('Nicht wiegen');
      await e.waitAWhile();

      final card = e.flat(e.card);
      expect(card, contains('Alles bereit'));
      expect(card, contains(_missing));
      expect(card, isNot(contains(_note)));
      expect(card, matches(RegExp(r'≈ \d+ kcal')));
      expect(card, isNot(matches(_zero)));
    });
  }

  testWidgets('P43: while the estimate is on its way the values carry "≈" and '
      '"Paprikapulver: Nährwerte fehlen"; when it comes, that goes and the '
      'line counts', (tester) async {
    final e = await Estimating.open(
      tester,
      run: vorbereitenRun([_hackLine, textLine('p', '2 TL Paprikapulver')]),
      gated: true,
      stock: [_hack()],
    );

    await e.tapOnCard('Nicht wiegen');

    final waiting = e.flat(e.card);
    expect(waiting, contains('Alles bereit'));
    expect(waiting, contains(_missing));
    expect(waiting, isNot(contains(_note)));
    expect(waiting, matches(RegExp(r'≈ \d+ kcal')));
    expect(waiting, isNot(matches(_zero)));

    await e.release();

    final arrived = e.flat(e.card);
    expect(arrived, isNot(contains(_note)));
    expect(arrived, isNot(contains('Nährwerte fehlen')));
    expect(arrived, matches(RegExp(r'≈ \d+ kcal')));
  });

  testWidgets('P43: a cooking whose only line is "nicht gewogen" without an '
      'estimate shows the note and no 0 kcal, no "– kcal"', (tester) async {
    final e = await Estimating.open(
      tester,
      run: vorbereitenRun([textLine('p', '2 TL Paprikapulver')]),
      estimateFails: true,
    );

    await e.tapOnCard('Nicht wiegen');

    final card = e.flat(e.card);
    expect(card, contains('Alles bereit'));
    expect(card, contains(_note));
    expect(card, isNot(matches(_zero)));
    expect(card, isNot(contains('– kcal')));
  });

  testWidgets('P43: an old stored cooking whose only line said "zählt nicht '
      'mit": its value is unknown: the note, no 0 kcal', (tester) async {
    final v = await Vorbereiten.open(
      tester,
      run: vorbereitenRun([
        textLine('s', 'Salz', settlement: const LineIgnored()),
      ]),
    );

    final card = v.flat(v.card);
    expect(v.textsOf(v.row('s')), contains('nicht gewogen'));
    expect(card, contains('Alles bereit'));
    expect(card, contains(_note));
    expect(card, isNot(matches(_zero)));
  });
}
