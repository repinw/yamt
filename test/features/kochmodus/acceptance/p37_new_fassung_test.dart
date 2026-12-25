// P37: what the Fassung holds that "Merken" saves: the base with the changes
// of P33, at the cooked portions, with the base's steps.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_version.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_harness.dart';
import 'p33_harness.dart';

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  // Cooks [run] to the end, taps "Merken", and saves under "Fassung 1".
  Future<RecipeVersion> kept(WidgetTester tester, CookRun run) async {
    await openEnd(tester, harness, run);
    await finishCooking(tester, harness);
    await tapAndIdle(tester, harness, find.byKey(versionKeepKey));
    await tapAndIdle(tester, harness, find.text('Als neue Fassung'));
    final stored = await storedVersions(tester, harness);
    expect(stored, hasLength(1));
    return stored.single;
  }

  testWidgets('P37: Hack 400 g, Kümmel left out: the line of Hack changes, '
      "Kümmel is gone, the rest is as the base, the steps are the base's", (
    tester,
  ) async {
    final version = await kept(tester, changedRun());

    expect(version.portions, 4);
    expect(version.ingredients, [
      for (final (i, line) in kochenLines.indexed)
        if (i == hack) '400 g Hack' else if (i != kuemmel) line,
    ]);
    expect(version.steps, kochenSteps);
  });

  testWidgets('P37: Hack weighed 503 g (under 10 %) stays "500 g Hack"', (
    tester,
  ) async {
    final version = await kept(
      tester,
      endRun(
        change: (r) => r
            .weigh(lineId(hack), 503)
            .settle(lineId(kuemmel), const LineIgnored()),
      ),
    );

    expect(version.ingredients, contains('500 g Hack'));
    expect(version.ingredients.where((l) => l.contains('503')), isEmpty);
  });

  testWidgets('P37: "50 g Sahne" added: after the base\'s lines', (
    tester,
  ) async {
    final version = await kept(
      tester,
      endRun(
        change: (r) => r
            .weigh(lineId(hack), 400)
            .addLine(
              cookedLine(
                'a1',
                '50 g Sahne',
                settlement: LineAssigned(const [
                  ItemTake(itemId: 'cream', amount: 50),
                ]),
              ),
            ),
      ),
    );

    expect(version.ingredients.last, '50 g Sahne');
    expect(version.ingredients, hasLength(kochenLines.length + 1));
  });

  testWidgets('P37: Spitzkohl swapped to "Chinakohl", 800 g: in its place', (
    tester,
  ) async {
    final version = await kept(
      tester,
      endRun(change: (r) => r.withSwap(lineId(spitzkohl), 'Chinakohl')),
    );

    expect(version.ingredients[spitzkohl], '800 g Chinakohl');
    expect(version.ingredients, hasLength(kochenLines.length));
  });

  testWidgets('P37: "2 TL Paprikapulver" "Nicht wiegen" and "1 Zwiebel" '
      'weighed 90 g stay as the base', (tester) async {
    final version = await kept(
      tester,
      endRun(
        change: (r) => r
            .weigh(lineId(hack), 400)
            .withNotWeighed(lineId(paprika))
            .weigh(lineId(zwiebel), 90),
      ),
    );

    expect(version.ingredients[paprika], '2 TL Paprikapulver');
    expect(version.ingredients[zwiebel], '1 Zwiebel');
  });

  testWidgets('P37: cooked for 6, Hack 825 g: 6 portions, "825 g Hack", the '
      'rest as the base makes for 6', (tester) async {
    final version = await kept(
      tester,
      endRun(portions: 6, change: (r) => r.weigh(lineId(hack), 825)),
    );

    expect(version.portions, 6);
    expect(version.ingredients[hack], '825 g Hack');
    expect(version.ingredients[reis], '360 g Reis');
  });
}
