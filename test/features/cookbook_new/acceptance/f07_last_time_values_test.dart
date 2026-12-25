// F7, R3, R4: every Fassung shows the values of its own last cooking, "≈"
// only while estimated; "Wie letztes Mal" those of the latest cooking; an
// unknown value stays "–", never 0.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'f_last_time_harness.dart';
import 'recipe_page_harness.dart';

const _ownOriginal = NutritionFacts(kcal: 450, fat: 12, carbs: 50, protein: 40);
const _ownHack = NutritionFacts(kcal: 300, fat: 8, carbs: 30, protein: 25);

void main() {
  // The test font is one em wide per glyph; these rows need the real one.
  setUpAll(loadRealFonts);

  const cooked = 'pro Portion · zuletzt gekocht am 22. Dez.';
  // The header breaks at its dot when it needs two lines; both parts stay.
  const tableParts = ['1 Portion', 'zuletzt gekocht am 22. Dez.'];

  testWidgets('R3: the Original last cooked on 22 December: the real values '
      'without "≈", and the note says when', (tester) async {
    await openLastTimePage(
      tester,
      lastCooks: [lastCook(perPortion: fourValues)],
    );

    expect(textOf(values), '560 kcal F 14 g KH 62 g E 46 g');
    expect(txt(cooked, within: note), findsOneWidget);
  });

  testWidgets('R4: last cooking, all known except Salz: real values, Salz '
      '"–", no "≈"', (tester) async {
    await openLastTimePage(
      tester,
      lastCooks: [
        lastCook(
          perPortion: const NutritionFacts(
            kcal: 560,
            fat: 14,
            saturatedFat: 5,
            carbs: 62,
            sugar: 9,
            fiber: 7,
            protein: 46,
          ),
        ),
      ],
    );

    for (final part in tableParts) {
      expect(txtHas(part, within: table), findsOneWidget);
    }
    expect(tableRows(tester), {
      'Brennwert': '560 kcal',
      'Fett': '14 g',
      'davon gesättigte Fettsäuren': '5 g',
      'Kohlenhydrate': '62 g',
      'davon Zucker': '9 g',
      'Ballaststoffe': '7 g',
      'Eiweiß': '46 g',
      'Salz': '–',
    });
    expect(textOf(table), isNot(contains('≈')));
  });

  testWidgets('R4: a real 0 g Zucker shows "0 g"', (tester) async {
    await openLastTimePage(
      tester,
      lastCooks: [
        lastCook(
          perPortion: const NutritionFacts(
            kcal: 560,
            fat: 14,
            carbs: 62,
            sugar: 0,
            protein: 46,
          ),
        ),
      ],
    );

    expect(tableRows(tester)['davon Zucker'], '0 g');
    expect(tableRows(tester)['Ballaststoffe'], '–');
  });

  testWidgets('R4: a Fett that no food of the cooking gives stays "–" and '
      'is never 0', (tester) async {
    await openLastTimePage(
      tester,
      lastCooks: [
        lastCook(
          perPortion: const NutritionFacts(kcal: 560, carbs: 62, protein: 46),
        ),
      ],
    );

    final rows = tableRows(tester);
    expect(rows['Fett'], '–');
    expect(rows['davon gesättigte Fettsäuren'], '–');
    expect(rows['Brennwert'], '560 kcal');
    expect(textOf(values), isNot(contains('F 0')));
    expect(textOf(values), isNot(contains('≈')));
  });

  testWidgets('F7: every Fassung shows its own cooking, one never shows the '
      'values of another one', (tester) async {
    final page = await openLastTimePage(
      tester,
      lastCooks: [
        lastCook(perPortion: _ownOriginal, at: DateTime.utc(2026, 12, 20, 12)),
        lastCook(versionId: 'v-haehnchen', perPortion: _ownHack, id: 'cook-2'),
      ],
      versions: [haehnchen(), reis()],
      choose: 'v-haehnchen',
    );
    expect(textOf(values), '300 kcal F 8 g KH 30 g E 25 g');
    expect(txt(cooked, within: note), findsOneWidget);

    controllerOf(page.app).showVersion(null);
    await settlePage(tester);
    expect(textOf(values), '450 kcal F 12 g KH 50 g E 40 g');
    expect(txtHas('zuletzt gekocht am 20. Dez.', within: note), findsOneWidget);

    controllerOf(page.app).showVersion('v-reis');
    await settlePage(tester);
    expect(textOf(values), startsWith('≈ 283 kcal'));
    expect(
      txt('pro Portion · geschätzt, noch nie gekocht', within: note),
      findsOneWidget,
    );
  });

  testWidgets('F7: "Wie letztes Mal" shows the latest cooking, the Original '
      'keeps its own', (tester) async {
    final page = await openLastTimePage(
      tester,
      lastCooks: [
        lastCook(perPortion: _ownOriginal, at: DateTime.utc(2026, 12, 20, 12)),
        sixCook(),
      ],
      choose: lastCookId,
    );
    expect(textOf(values), startsWith('560 kcal'));
    expect(txt(cooked, within: note), findsOneWidget);

    controllerOf(page.app).showVersion(null);
    await settlePage(tester);
    expect(textOf(values), '450 kcal F 12 g KH 50 g E 40 g');
  });

  testWidgets('F7: "Anders teilen" 4 to 5 portions before eating: the '
      'values per portion for 5', (tester) async {
    final shared = RecipeLastCook(
      recipeId: recipeId,
      versionId: null,
      cookedAt: lastDay,
      cookingId: 'c',
      runPortions: 4,
      meals: [
        RecipeLastCookMeal(mealId: 'c-pan', portions: 5, inPieces: false),
      ],
      total: fourValues.scaled(4),
      lines: cookedLines(kuemmel: RecipeLastCookLineState.notWeighed),
      steps: originalSteps,
      basePortions: 4,
    );
    await openLastTimePage(tester, lastCooks: [shared]);

    expect(textOf(values), startsWith('448 kcal'));
  });

  testWidgets('F7: two pots cooked for 4 portions: the sum of both per 4', (
    tester,
  ) async {
    final pots = RecipeLastCook(
      recipeId: recipeId,
      versionId: null,
      cookedAt: lastDay,
      cookingId: 'd',
      runPortions: 4,
      meals: [
        RecipeLastCookMeal(mealId: 'd-a', portions: 4, inPieces: false),
        RecipeLastCookMeal(mealId: 'd-b', portions: 4, inPieces: false),
      ],
      total: fourValues.scaled(4),
      lines: cookedLines(kuemmel: RecipeLastCookLineState.notWeighed),
      steps: originalSteps,
      basePortions: 4,
    );
    await openLastTimePage(tester, lastCooks: [pots]);

    expect(textOf(values), '560 kcal F 14 g KH 62 g E 46 g');
  });

  testWidgets('F7: the record cannot be read: as never cooked, with "≈", and '
      'the page works', (tester) async {
    await openLastTimePage(tester, unreadable: true);

    expect(textOf(values), '≈ 400 kcal F 10 g KH 20 g E 40 g');
    expect(
      txt('pro Portion · geschätzt, noch nie gekocht', within: note),
      findsOneWidget,
    );
    expect(button, findsOneWidget);
  });

  testWidgets('F7: the card of the recipe in the Kochbuch shows the values '
      'of the Fassung cooked last', (tester) async {
    final app = await openLastTimeHousehold(
      tester,
      lastCooks: [
        lastCook(perPortion: _ownOriginal, at: DateTime.utc(2026, 12, 20, 12)),
        lastCook(versionId: 'v-haehnchen', perPortion: _ownHack, id: 'cook-2'),
      ],
      versions: [haehnchen()],
    );

    final card = await tester.runAsync(() => cardPortion(app));

    expect(card!.values.kcal, 300);
    expect(card.estimated, isFalse);
  });
}
