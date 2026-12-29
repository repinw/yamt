// R16, R18, and B54 of lib/features/cookbook_new/CRITERIA.md (#1021): every
// ingredient row of the recipe page has its own values, so the table
// "Nährwerte je Zutat" is gone; the edit page shows the same rows with its
// buttons; the large picture of the recipe page has no kcal bar.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_hero.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/kcal_bar_handles.dart';
import 'edit_harness.dart';
import 'zs_fixtures.dart';

const _macrosHack = 'F 100 KH 0 E 86';

void main() {
  setUpAll(loadRealFonts);

  for (final hasLines in [true, false]) {
    testWidgets('R16: ${hasLines ? 'with' : 'without'} values per line there '
        'is no row "Nährwerte je Zutat"; the table "Nährwerte" stays', (
      tester,
    ) async {
      final app = await openHousehold(
        tester,
        recipes: [panRecipe(hasLines: hasLines)],
      );
      app.estimates.hold();
      await showPage(tester, app);

      expect(txtHas('je Zutat'), findsNothing);
      expect(nutritionTable, findsOneWidget);
      final rows = ingredientRowsIn(tester);
      expect(rows, hasLength(panLines.length));
      expect(
        rows.first,
        hasLines
            ? 'Rinderhack | 500 g | ≈ 1.250 kcal | $_macrosHack'
            : 'Rinderhack | 500 g | – | –',
      );
    });
  }

  testWidgets('R14: without a cooking, a line the recipe leaves out says '
      '"weggelassen" on the screen and to a screen reader', (tester) async {
    final semantics = tester.ensureSemantics();
    await openRecipePage(
      tester,
      recipes: [
        panRecipe().copyWith(ignoredRecipeIngredients: [panLines.last]),
      ],
    );

    expect(txtHas('weggelassen'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('weggelassen')), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('B54: the large picture of the recipe page has no kcal bar', (
    tester,
  ) async {
    await openRecipePage(tester, recipes: [panRecipe()]);

    expect(kcalBarsIn(find.byType(RecipeHero)), findsNothing);
    expect(kcalBarsIn(), findsNWidgets(panLines.length));
  });

  group('R18: on the edit page', () {
    testWidgets('every line is the shared row, with "Austauschen" and '
        '"Entfernen", without an arrow', (tester) async {
      final edit = await openEditor(tester, recipes: [panRecipe()]);

      expect(edit.rowCount, panLines.length);
      expect(
        ingredientRowText(tester, 'edit-0'),
        'Rinderhack | 500 g | ≈ 1.250 kcal | $_macrosHack',
      );
      expect(
        ingredientRowText(tester, 'edit-1'),
        'Spitzkohl | 800 g | ≈ 200 kcal | F 2 KH 32 E 12',
      );
      for (var index = 0; index < edit.rowCount; index++) {
        expect(ingredientRowHasArrow('edit-$index'), isFalse);
      }
    });

    testWidgets('a changed amount brings its share of the values at once', (
      tester,
    ) async {
      final edit = await openEditor(tester, recipes: [panRecipe()]);

      await edit.setAmount(0, '250');

      expect(
        ingredientRowText(tester, 'edit-0'),
        'Rinderhack | 250 g | ≈ 625 kcal | F 50 KH 0 E 43',
      );
    });

    testWidgets('a swapped line and an added one have no values until they '
        'are estimated', (tester) async {
      final edit = await openEditor(tester, recipes: [panRecipe()]);

      await edit.swap(1, 'Chinakohl');
      await edit.addLine('100 g Sahne');

      expect(ingredientRowText(tester, 'edit-1'), 'Chinakohl | 800 g | – | –');
      expect(
        ingredientRowText(tester, 'edit-${panLines.length}'),
        'Sahne | 100 g | – | –',
      );
      expect(
        ingredientRowText(tester, 'edit-0'),
        'Rinderhack | 500 g | ≈ 1.250 kcal | $_macrosHack',
      );
    });

    testWidgets('without values per line no row has a bar', (tester) async {
      await openEditor(
        tester,
        recipes: [panRecipe(hasLines: false)],
        holdsEstimates: true,
      );

      expect(ingredientRowText(tester, 'edit-0'), 'Rinderhack | 500 g | – | –');
    });
  });
}
