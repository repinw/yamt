// F3: "Wie letztes Mal" in the menu "Fassung"; F4: its difference line,
// where an amount under 10 % off counts as no change and "Nicht wiegen" is
// no change at all.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

import 'f_last_time_harness.dart';
import 'recipe_page_harness.dart';

void main() {
  final firstDay = DateTime.utc(2026, 12, 20, 12);

  testWidgets('F3: the menu lists Original, "Wie letztes Mal · 22. Dez.", '
      'then the own Fassungen, each with its line and values', (tester) async {
    await openLastTimePage(
      tester,
      lastCooks: [
        lastCook(
          perPortion: const NutritionFacts(
            kcal: 450,
            fat: 12,
            carbs: 50,
            protein: 40,
          ),
          at: firstDay,
        ),
        sixCook(),
      ],
      versions: [haehnchen()],
    );
    await openMenu(tester);

    final hack = find.byKey(key('recipe-version-v-haehnchen'));
    expect(topOf(tester, originalEntry), lessThan(topOf(tester, lastEntry)));
    expect(topOf(tester, lastEntry), lessThan(topOf(tester, hack)));
    expect(
      txt('Wie letztes Mal · 22. Dez.', within: lastEntry),
      findsOneWidget,
    );
    expect(
      txt(
        'Für 6 · Rinderhack 850 statt 750 g · ohne Kümmel',
        within: lastEntry,
      ),
      findsOneWidget,
    );
    expect(textOf(lastEntry), contains('560 kcal F 14 g KH 62 g E 46 g'));
    expect(textOf(lastEntry), isNot(contains('≈')));
    expect(txt('Für 4 Portionen', within: originalEntry), findsOneWidget);
    expect(textOf(originalEntry), contains('450 kcal F 12 g KH 50 g E 40 g'));
  });

  testWidgets('F3: "Wie letztes Mal" and the Original have no "Fassung '
      'löschen"; the shown entry has the filled mark', (tester) async {
    await openLastTimePage(
      tester,
      lastCooks: [sixCook()],
      versions: [haehnchen()],
    );
    await openMenu(tester);

    expect(txt('Fassung löschen', within: lastEntry), findsNothing);
    expect(find.byKey(key('recipe-version-delete-last-cook')), findsNothing);
    expect(find.byKey(key('recipe-version-delete-original')), findsNothing);
    expect(find.text('Fassung löschen'), findsOneWidget);
  });

  testWidgets('F3: before the first cooking there is no "Wie letztes Mal"', (
    tester,
  ) async {
    await openLastTimePage(tester, versions: [haehnchen()]);
    await openMenu(tester);

    expect(lastEntry, findsNothing);
    expect(find.textContaining('Wie letztes Mal'), findsNothing);
  });

  testWidgets('F3: a cooking in another year shows the year', (tester) async {
    await openLastTimePage(
      tester,
      lastCooks: [lastCook(at: DateTime.utc(2025, 12, 22, 12))],
    );
    await openMenu(tester);

    expect(
      txt('Wie letztes Mal · 22. Dez. 2025', within: lastEntry),
      findsOneWidget,
    );
  });

  testWidgets('F3: the cooked Original (all as the Original makes it) lists '
      '"Wie letztes Mal" with "Wie das Original" (Frei kochen row of F7)', (
    tester,
  ) async {
    await openLastTimePage(tester, lastCooks: [lastCook()]);
    await openMenu(tester);

    expect(txt('Wie das Original', within: lastEntry), findsOneWidget);
  });

  // F4: the amount of Rinderhack in the cooking and the line it gives.
  void line(
    String what,
    String expected, {
    required int portions,
    required int? hack,
    RecipeLastCookLineState kuemmel = RecipeLastCookLineState.omitted,
  }) {
    testWidgets('F4: $what: "$expected"', (tester) async {
      await openLastTimePage(
        tester,
        lastCooks: [
          lastCook(
            versionId: lastCookId,
            meals: portions,
            lines: cookedLines(hack: hack, kuemmel: kuemmel),
          ),
        ],
      );
      await openMenu(tester);
      expect(txt(expected, within: lastEntry), findsOneWidget);

      await tester.tap(lastEntry);
      await settlePage(tester);
      expect(txt(expected, within: difference), findsOneWidget);
    });
  }

  line(
    'for 6, 800 g Rinderhack (6,7 % off), without Kümmel',
    'Für 6 · ohne Kümmel',
    portions: 6,
    hack: 800,
  );
  line(
    'for 6, 850 g Rinderhack (13 % off), without Kümmel',
    'Für 6 · Rinderhack 850 statt 750 g · ohne Kümmel',
    portions: 6,
    hack: 850,
  );
  line(
    'for 6, every amount as the Original makes it',
    'Für 6',
    portions: 6,
    hack: null,
    kuemmel: RecipeLastCookLineState.notWeighed,
  );
  line(
    'for 4, 520 g (4 % off), Kümmel "Nicht wiegen"',
    'Wie das Original',
    portions: 4,
    hack: 520,
    kuemmel: RecipeLastCookLineState.notWeighed,
  );
  line(
    'for 4, 455 g (9 % off)',
    'Wie das Original',
    portions: 4,
    hack: 455,
    kuemmel: RecipeLastCookLineState.notWeighed,
  );
  line(
    'for 4, 450 g (exactly 10 % off)',
    'Rinderhack 450 statt 500 g',
    portions: 4,
    hack: 450,
    kuemmel: RecipeLastCookLineState.notWeighed,
  );
  line(
    'for 4, 400 g (20 % off)',
    'Rinderhack 400 statt 500 g',
    portions: 4,
    hack: 400,
    kuemmel: RecipeLastCookLineState.notWeighed,
  );

  testWidgets('F4: "Nicht wiegen" on the Kümmel is no change, left out is', (
    tester,
  ) async {
    await openLastTimePage(
      tester,
      lastCooks: [
        lastCook(
          versionId: lastCookId,
          lines: cookedLines(kuemmel: RecipeLastCookLineState.notWeighed),
        ),
      ],
      choose: lastCookId,
    );
    expect(txt('Wie das Original', within: difference), findsOneWidget);
    expect(txtHas('ohne Kümmel'), findsNothing);
  });
}
