// F5, F14, F15, E1: a count line or a spoon line that was weighed last time
// is still the same line ("1 Zwiebel" at 95 g), and one of two equal lines
// that was left out strikes only that one.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/recipes/data/recipe_last_cook_repository.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

import 'edit_harness.dart';
import 'f_last_time_harness.dart';

const _oil = '2 EL Olivenöl';

PreparedMeal _withSpoon() => pageOriginal().copyWith(
  recipeIngredients: [lineHack, lineKohl, lineMoehren, lineZwiebel, _oil],
  ignoredRecipeIngredients: const [],
  recipeEstimate: null,
  recipeAiAssignment: null,
  recipeLineWeights: {lineZwiebel: aiWeight(150), _oil: aiWeight(30)},
);

PreparedMeal _withTwoOils() => pageOriginal().copyWith(
  recipeIngredients: [lineHack, lineKohl, lineMoehren, _oil, _oil],
  ignoredRecipeIngredients: const [],
  recipeEstimate: null,
  recipeAiAssignment: null,
  recipeLineWeights: {_oil: aiWeight(30)},
);

void main() {
  final portions = find.byKey(key('recipe-portions'));
  final keep = find.byKey(key('recipe-keep-version'));
  final sheet = find.byKey(key('recipe-save-sheet'));

  Future<void> morePortions(WidgetTester tester) async {
    await tester.tap(find.byKey(key('recipe-portions-more')));
    await settlePage(tester);
  }

  testWidgets('F5: "1 Zwiebel" weighed 95 g last time shows "1 Zwiebel", '
      'no difference, and no question at other portions', (tester) async {
    await openLastTimePage(
      tester,
      lastCooks: [
        lastCook(
          versionId: lastCookId,
          lines: [
            cookedLine(lineHack, 1),
            cookedLine(lineKohl, 2),
            cookedLine(lineMoehren, 3),
            cookedLine(lineZwiebel, 4, grams: 95),
            cookedLine(
              lineKuemmel,
              5,
              state: RecipeLastCookLineState.notWeighed,
            ),
          ],
        ),
      ],
      choose: lastCookId,
    );

    expect(txt('1', within: row(3)), findsOneWidget);
    expect(txt('Zwiebel', within: row(3)), findsOneWidget);
    expect(find.textContaining('95'), findsNothing);
    expect(textOf(difference), isNot(contains('Zwiebel')));

    await morePortions(tester);
    expect(textOf(portions), contains('5'));
    expect(txtHas('So lassen?'), findsNothing);
  });

  testWidgets('F5: "2 EL Olivenöl" weighed 28 g shows "2 EL Olivenöl", no '
      'difference, no question', (tester) async {
    await openLastTimePage(
      tester,
      recipes: [_withSpoon()],
      lastCooks: [
        lastCook(
          versionId: lastCookId,
          lines: [
            cookedLine(lineHack, 1),
            cookedLine(lineKohl, 2),
            cookedLine(lineMoehren, 3),
            cookedLine(lineZwiebel, 4),
            cookedLine(_oil, 5, grams: 28),
          ],
        ),
      ],
      choose: lastCookId,
    );

    expect(txt('2 EL', within: row(4)), findsOneWidget);
    expect(txt('Olivenöl', within: row(4)), findsOneWidget);
    expect(textOf(difference), isNot(contains('Olivenöl')));
    await morePortions(tester);
    expect(txtHas('So lassen?'), findsNothing);
  });

  testWidgets('F14: keeping it as a Fassung keeps the line weight of "1 '
      'Zwiebel" and of the spoon line as they were', (tester) async {
    final app = await openLastTimeHousehold(
      tester,
      recipes: [_withSpoon()],
      lastCooks: [
        lastCook(
          versionId: lastCookId,
          lines: [
            cookedLine(lineHack, 1),
            cookedLine(lineKohl, 2),
            cookedLine(lineMoehren, 3),
            cookedLine(lineZwiebel, 4, grams: 95),
            cookedLine(_oil, 5, grams: 28),
          ],
        ),
      ],
    );
    // The estimate of the values per line (ZS3) brings weights of its own.
    app.estimates.hold();
    await showPage(tester, app, choose: lastCookId);
    await tester.tap(keep);
    await settlePage(tester);
    await tester.tap(txt('Als neue Fassung', within: sheet));
    await settlePage(tester);
    await tester.runAsync(app.settle);

    final saved = (await tester.runAsync(app.versions.readAll))!.single;
    expect(saved.ingredients, contains(lineZwiebel));
    expect(saved.ingredients, contains(_oil));
    expect(saved.lineWeights[lineZwiebel], aiWeight(150));
    expect(saved.lineWeights[_oil], aiWeight(30));
  });

  group('the Original has "2 EL Olivenöl" twice, only the second was left '
      'out', () {
    final record = lastCook(
      versionId: lastCookId,
      lines: [
        cookedLine(lineHack, 1),
        cookedLine(lineKohl, 2),
        cookedLine(lineMoehren, 3),
        cookedLine(_oil, 4),
        cookedLine(_oil, 5, state: RecipeLastCookLineState.omitted),
      ],
    );

    testWidgets('F5: the page strikes only the second', (tester) async {
      await openLastTimePage(
        tester,
        recipes: [_withTwoOils()],
        lastCooks: [record],
        choose: lastCookId,
      );

      expect(txt('2 EL', within: row(3)), findsOneWidget);
      expect(txt('Olivenöl', within: row(3)), findsOneWidget);
      expect(txtHas('weggelassen', within: row(3)), findsNothing);
      expect(txtHas('weggelassen', within: row(4)), findsOneWidget);
    });

    testWidgets('F14: keeping it keeps the first oil line only', (
      tester,
    ) async {
      final app = await openLastTimeHousehold(
        tester,
        recipes: [_withTwoOils()],
        lastCooks: [record],
      );
      await showPage(tester, app, choose: lastCookId);
      await tester.tap(keep);
      await settlePage(tester);
      await tester.tap(txt('Als neue Fassung', within: sheet));
      await settlePage(tester);
      await tester.runAsync(app.settle);

      final saved = (await tester.runAsync(app.versions.readAll))!.single;
      expect(saved.ingredients.where((line) => line == _oil), hasLength(1));
      expect(saved.ingredients, hasLength(4));
    });

    testWidgets('E1: editing "Wie letztes Mal" starts with the first oil '
        'line only', (tester) async {
      final store = (await tester.runAsync(VersionStore.open))!;
      final repository = RecipeLastCookRepository(scope: store.scope);
      await tester.runAsync(() => repository.save(record));
      final edit = await openEditor(
        tester,
        recipes: [_withTwoOils()],
        store: store,
        choose: lastCookId,
        extraOverrides: [
          recipeLastCookRepositoryProvider.overrideWithValue(repository),
        ],
      );

      expect(edit.rowCount, 4);
      expect(textOf(edit.row(3)), contains('Olivenöl'));
    });
  });
}
