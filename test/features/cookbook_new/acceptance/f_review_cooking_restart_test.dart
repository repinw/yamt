// F7, F14, F15, F22: a cooking that started from "Wie letztes Mal" after an
// answer, the page after a new start of the app, the card of a Fassung whose
// record lacks a value, and a Fassung kept after "Original: 500 g".
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

import '../../kochmodus/kochmodus_fixtures.dart' show assigned;
import 'f_last_time_harness.dart';
import 'recipe_page_harness.dart';

void main() {
  final portions = find.byKey(key('recipe-portions'));
  final keep = find.byKey(key('recipe-keep-version'));
  final sheet = find.byKey(key('recipe-save-sheet'));

  Future<void> setPortions(WidgetTester tester, int to) async {
    while (int.parse(RegExp(r'\d+').firstMatch(textOf(portions))!.group(0)!) !=
        to) {
      await tester.tap(find.byTooltip('Eine Portion weniger'));
      await settlePage(tester);
    }
  }

  Future<ShownApp> openAtFour(WidgetTester tester) async {
    final app = await openLastTimeHousehold(tester, lastCooks: [sixCook()]);
    await showPage(tester, app, choose: lastCookId);
    await setPortions(tester, 4);
    return app;
  }

  testWidgets('F22: cooked for 6 with 850 g, at 4 portions "Original: 500 g", '
      'cooking started and the app started anew: the page shows the values, '
      'no wrong difference, 500 g, and the card shows them too', (
    tester,
  ) async {
    final app = await openLastTimeHousehold(
      tester,
      lastCooks: [sixCook()],
      runs: [
        runOf(
          originalLines,
          versionId: lastCookId,
          settle: {4: const LineIgnored()},
        ),
      ],
    );
    await showPage(tester, app);

    // Four lines are still open: R3 shows the values as estimated.
    expect(textOf(values), contains('560 kcal'));
    expect(textOf(values), contains('≈'));
    expect(textOf(difference), isNot(contains('850')));
    expect(txt('500 g Rinderhack', within: row(0)), findsOneWidget);
    final card = await tester.runAsync(() => cardPortion(app));
    expect(card!.values.kcal, 560);
    expect(card.estimated, isTrue);
  });

  testWidgets('F7: the Fassung cooked last, its record lacks a macro: the '
      "card shows the estimate of that Fassung, not the Original's", (
    tester,
  ) async {
    final app = await openLastTimeHousehold(
      tester,
      versions: [haehnchen()],
      lastCooks: [
        lastCook(
          versionId: 'v-haehnchen',
          perPortion: const NutritionFacts(kcal: 560, fat: 14, protein: 46),
        ),
      ],
    );

    final card = await tester.runAsync(() => cardPortion(app));
    expect(card!.estimated, isTrue);
    expect(
      card.values.kcal,
      200,
      reason:
          'the 800 kcal of "Mit Hähnchenhack" '
          'for 4 portions, not those of the Original',
    );
  });

  testWidgets('F14: after "Original: 500 g" the kept Fassung shows "≈" '
      'values, not "zuletzt gekocht am …"', (tester) async {
    final app = await openAtFour(tester);
    await tester.tap(txt('Original: 500 g'));
    await settlePage(tester);

    await tester.tap(keep);
    await settlePage(tester);
    await tester.tap(txt('Als neue Fassung', within: sheet));
    await settlePage(tester);
    await tester.runAsync(app.settle);

    expect(txtHas('zuletzt gekocht am'), findsNothing);
    expect(txtHas('≈', within: values), findsWidgets);
  });

  Future<ShownApp> keepAt(WidgetTester tester, ShownApp app) async {
    await tester.tap(keep);
    await settlePage(tester);
    await tester.tap(txt('Als neue Fassung', within: sheet));
    await settlePage(tester);
    await tester.runAsync(app.settle);
    return app;
  }

  testWidgets('F14: at 4 portions an 850 g line that was not grown with them '
      'is no real value: "≈", not "zuletzt gekocht am …"', (tester) async {
    final app = await openAtFour(tester);

    await keepAt(tester, app);

    expect(txtHas('zuletzt gekocht am'), findsNothing);
    expect(txtHas('≈', within: values), findsWidgets);
  });

  testWidgets('F14: "Bei 850 g bleiben" at 4 portions: "≈" as well', (
    tester,
  ) async {
    final app = await openAtFour(tester);
    await tester.tap(txt('Bei 850 g bleiben'));
    await settlePage(tester);

    await keepAt(tester, app);

    expect(txtHas('zuletzt gekocht am'), findsNothing);
    expect(txtHas('≈', within: values), findsWidgets);
  });

  testWidgets('F14: as cooked, at 6 portions: the real values of the '
      'cooking', (tester) async {
    final app = await openLastTimeHousehold(tester, lastCooks: [sixCook()]);
    await showPage(tester, app, choose: lastCookId);

    await keepAt(tester, app);

    expect(textOf(values), '560 kcal F 14 g KH 62 g E 46 g');
    expect(
      txt('pro Portion · zuletzt gekocht am 22. Dez.', within: note),
      findsOneWidget,
    );
  });

  testWidgets('F14: every line grown with the portions, kept at 4: the real '
      'values of the cooking', (tester) async {
    final app = await openLastTimeHousehold(
      tester,
      lastCooks: [
        lastCook(
          versionId: lastCookId,
          meals: 6,
          lines: cookedLines(kuemmel: RecipeLastCookLineState.notWeighed),
        ),
      ],
    );
    await showPage(tester, app, choose: lastCookId);
    await setPortions(tester, 4);

    await keepAt(tester, app);

    expect(textOf(values), '560 kcal F 14 g KH 62 g E 46 g');
    expect(txtHas('zuletzt gekocht am', within: note), findsOneWidget);
  });

  testWidgets('F4: a line left out last time and taken in this cooking '
      'shows as added: "+ Kümmel"', (tester) async {
    final app = await openLastTimeHousehold(
      tester,
      lastCooks: [sixCook()],
      runs: [
        runOf(
          originalLines,
          versionId: lastCookId,
          settle: {
            4: assigned({'kuemmel': 5}),
          },
        ),
      ],
    );
    await showPage(tester, app);

    // F16: the cooking against what it started with; Kümmel started left out.
    expect(
      textOf(find.byKey(key('recipe-cooking-difference'))),
      contains('+ Kümmel'),
    );
  });
}
