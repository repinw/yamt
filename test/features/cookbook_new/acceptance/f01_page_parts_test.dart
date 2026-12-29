// F1: the recipe page has the same parts in the same order in every state.
// R8: the strip of values joins the photo, the version button and the
// portions share one row. The head itself is tested in r08_head_test.dart.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'recipe_page_harness.dart';

void main() {
  // The test font is one em wide per glyph; these rows need the real one.
  setUpAll(loadRealFonts);

  // Getters, not shared finders: a finder keeps its result of the last test.
  Finder button() => find.byKey(key('recipe-version'));
  Finder values() => find.byKey(key('recipe-values'));
  Finder cook() => find.byKey(key('recipe-cook'));
  Finder less() => find.byTooltip('Eine Portion weniger');
  Finder more() => find.byTooltip('Eine Portion mehr');

  bool chevron(Finder from) =>
      find
          .descendant(of: from, matching: find.byType(Icon))
          .evaluate()
          .isNotEmpty ||
      find.descendant(of: from, matching: txtHas('▾')).evaluate().isNotEmpty;

  testWidgets('F1: the Original, never cooked: every part, top to bottom', (
    tester,
  ) async {
    await openRecipePage(tester);

    final order = [
      topOf(tester, values(), what: 'strip of values'),
      topOf(tester, find.byKey(key('recipe-values-note')), what: 'note'),
      topOf(tester, button(), what: 'version button'),
      topOf(tester, find.byKey(key('recipe-ingredient-0')), what: 'row'),
      topOf(tester, txtCi('Zubereitung'), what: 'Zubereitung'),
      topOf(tester, txt('Das Hack anbraten.'), what: 'first step'),
      topOf(tester, nutritionTable, what: 'table'),
      topOf(tester, cook(), what: 'main button'),
    ];
    expect(order, orderedEquals([...order]..sort()), reason: 'Order of parts.');
    expect(order.toSet(), hasLength(order.length));
    // R4: the heading "Nährwerte" is the title inside the shared table.
    expect(txtCi('Nährwerte', within: nutritionTable), findsOneWidget);
    expect(txt('Original', within: button()), findsOneWidget);
    expect(chevron(button()), isTrue, reason: '"▾" while no cooking runs.');
    expect(find.byKey(key('recipe-difference')), findsNothing);
    // R8: "Original für 4" is no longer shown.
    expect(txtHas('Original für'), findsNothing);
    expect(less(), findsOneWidget);
    expect(more(), findsOneWidget);
    expect(txt('Vorbereiten', within: cook()), findsOneWidget);
  });

  testWidgets('F1/R8: the version button at the left and "− 4 Portionen +" '
      'at the right stand in one row, under the note', (tester) async {
    await openRecipePage(tester);

    final portions = txtHas(
      '4 Portionen',
      within: find.byKey(key('recipe-portions')),
    );
    expect(portions, findsOneWidget);
    final row = tester.getCenter(button()).dy;
    for (final part in [less(), more(), portions]) {
      expect((tester.getCenter(part).dy - row).abs(), lessThan(24));
      expect(
        tester.getCenter(part).dx,
        greaterThan(tester.getCenter(button()).dx),
      );
    }
    // "−", the number with "Portionen", "+", from left to right.
    expect(
      tester.getCenter(less()).dx,
      lessThan(tester.getCenter(portions).dx),
    );
    expect(
      tester.getCenter(portions).dx,
      lessThan(tester.getCenter(more()).dx),
    );
    expect(
      topOf(tester, find.byKey(key('recipe-values-note'))),
      lessThan(topOf(tester, button())),
    );
  });

  testWidgets('F1/R8: a Fassung shows its difference line under the row, above '
      'the ingredients', (tester) async {
    await openRecipePage(
      tester,
      versions: [haehnchen()],
      choose: 'v-haehnchen',
    );

    final line = find.byKey(key('recipe-difference'));
    expect(txt('Mit Hähnchenhack', within: button()), findsOneWidget);
    expect(
      txt('Hähnchenhack statt Rinderhack · ohne Kümmel', within: line),
      findsOneWidget,
    );
    expect(topOf(tester, values()), lessThan(topOf(tester, button())));
    expect(topOf(tester, button()), lessThan(topOf(tester, line)));
    expect(
      topOf(tester, line),
      lessThan(topOf(tester, find.byKey(key('recipe-ingredient-0')))),
    );
    expect(txtHas('Original für'), findsNothing);
  });

  testWidgets('F1: the card "Noch N offen" and the hint above the main '
      'button are gone, with a cooking too', (tester) async {
    await openRecipePage(tester, runs: [runOf(originalLines)]);

    expect(find.byKey(key('recipe-open-hint')), findsNothing);
    expect(txtHas('Kochen startet, wenn jede Zutat'), findsNothing);
    expect(txtHas('Noch ', within: find.byType(ListView)), findsNothing);
    // The count stands in the note of the values line (R3).
    expect(
      txtHas('offen', within: find.byKey(key('recipe-values-note'))),
      findsOneWidget,
    );
  });

  group('F1: while a cooking runs', () {
    for (final (name, run, label) in [
      ('in "Vorbereiten"', runOf(originalLines), 'Weiter vorbereiten'),
      ('paused', settledRun(step: CookRunStep.paused), 'Weiter vorbereiten'),
      ('in its steps', settledRun(step: CookRunStep.cook), 'Weiter kochen'),
    ]) {
      testWidgets('F1/F5: $name: fixed Fassung, no "−" and "+", "$label"', (
        tester,
      ) async {
        await openRecipePage(tester, runs: [run]);

        expect(txt('Original', within: button()), findsOneWidget);
        expect(chevron(button()), isFalse, reason: 'No "▾" while cooking.');
        expect(less(), findsNothing);
        expect(more(), findsNothing);
        // R8: the stepper shows this cooking's portions, no "−" and "+".
        expect(
          txtHas('4 Portionen', within: find.byKey(key('recipe-portions'))),
          findsOneWidget,
        );
        expect(txt(label, within: cook()), findsOneWidget);
        // A tap on the version button opens nothing.
        await tester.tap(button());
        await settlePage(tester);
        expect(txt('Fassung'), findsNothing);
      });
    }

    testWidgets('F1: the Fassung of the cooking was deleted: the button '
        'reads "Fassung"', (tester) async {
      await openRecipePage(
        tester,
        runs: [runOf(haehnchenLines, versionId: 'v-gone')],
      );

      expect(txt('Fassung', within: button()), findsOneWidget);
    });
  });

  testWidgets('F24/F1: a Vorlage keeps its page without version button, '
      'difference line, and hint', (tester) async {
    final vorlage = pageOriginal().copyWith(
      recipeIngredients: const <String>[],
      recipeInstructions: const <String>[],
    );
    await openRecipePage(tester, recipes: [vorlage]);

    expect(button(), findsNothing);
    expect(find.byKey(key('recipe-difference')), findsNothing);
    expect(find.byKey(key('recipe-portions-hint')), findsNothing);
  });
}
