// R4: the full nutrition table stands open below the steps and agrees with
// the values on top. Changed 2026-12-25: it is the app's one nutrition table
// (the one of the diary's meal page and the eat page), not a table of its own,
// so its row names are that table's: "Brennwert", "davon gesättigte
// Fettsäuren".
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'recipe_page_harness.dart';

void main() {
  // The test font is one em wide per glyph; these rows need the real one.
  setUpAll(loadRealFonts);

  final table = nutritionTable;

  /// The (label, value) pairs of the table in the order of the rows.
  List<(String, String)> rows(WidgetTester tester) => [
    for (final entry in tableRows(tester).entries) (entry.key, entry.value),
  ];

  testWidgets('R4: the table stands open below the steps, with its heading '
      'and a note on the right', (tester) async {
    await openRecipePage(tester);

    expect(find.text('Nährwerte im Detail'), findsNothing);
    final heading = txtCi('Nährwerte');
    final lastStep = txt('Mit Kümmel würzen.');
    expect(topOf(tester, heading), greaterThan(topOf(tester, lastStep)));
    // The heading is the table's own title; its rows stand below it.
    expect(txtCi('Nährwerte', within: table), findsOneWidget);
    expect(
      topOf(tester, txt('Brennwert', within: table)),
      greaterThan(topOf(tester, heading)),
    );
    final note = txt('1 Portion · geschätzt');
    expect(note, findsOneWidget);
    expect((topOf(tester, note) - topOf(tester, heading)).abs(), lessThan(12));
    expect(leftOf(tester, note), greaterThan(leftOf(tester, heading)));
    // Nothing to open first.
    expect(txt('Brennwert', within: table), findsOneWidget);
  });

  testWidgets(
    'R4: it is the one app-wide nutrition table, the page has no table '
    'of its own',
    (tester) async {
      await openRecipePage(tester);

      expect(table, findsOneWidget);
      final own = find.byWidgetPredicate(
        (widget) => widget.runtimeType.toString() == 'RecipeNutritionTable',
      );
      expect(own, findsNothing);
    },
  );

  testWidgets('R4: an estimate with four values: the other rows are "–"', (
    tester,
  ) async {
    await openRecipePage(tester);

    expect(rows(tester), [
      ('Brennwert', '≈ 400 kcal'),
      ('Fett', '≈ 10 g'),
      ('davon gesättigte Fettsäuren', '–'),
      ('Kohlenhydrate', '≈ 20 g'),
      ('davon Zucker', '–'),
      ('Ballaststoffe', '–'),
      ('Eiweiß', '≈ 40 g'),
      ('Salz', '–'),
    ]);
  });

  testWidgets('R4: the table agrees with the values on top', (tester) async {
    await openRecipePage(
      tester,
      versions: [haehnchen()],
      choose: 'v-haehnchen',
    );

    final top = textOf(find.byKey(key('recipe-values')));
    expect(top, '≈ 200 kcal F 5 g KH 10 g E 20 g');
    final byLabel = {for (final (label, value) in rows(tester)) label: value};
    expect(byLabel['Brennwert'], '≈ 200 kcal');
    expect(byLabel['Fett'], '≈ 5 g');
    expect(byLabel['Kohlenhydrate'], '≈ 10 g');
    expect(byLabel['Eiweiß'], '≈ 20 g');
  });

  testWidgets('R4: no values yet: every row "–", no note, no "≈" before "–"', (
    tester,
  ) async {
    final app = await openHousehold(
      tester,
      recipes: [pageOriginal(hasEstimate: false)],
    );
    app.estimates.hold();
    await showPage(tester, app);

    for (final (label, value) in rows(tester)) {
      expect(value, '–', reason: label);
    }
    expect(txtHas('Portion ·'), findsNothing);
    app.estimates.release();
    await settlePage(tester);
  });

  testWidgets('R4: a cooking: its values, its note, an unknown value stays '
      '"–", a real 0 g stays "0 g"', (tester) async {
    // 1000 g of an item with 160 kcal, 16 g E, 8 g KH, 4 g F, 0 g sugar per
    // 100 g, for 4 portions.
    final item = vorratItem(
      'i-1',
      kcal: 160,
      protein: 16,
      carbs: 8,
      fat: 4,
      sugar: 0,
    );
    final run = runOf(
      originalLines,
      settle: {
        0: takes('i-1', 1000),
        for (var i = 1; i < 5; i++) i: const LineIgnored(),
      },
    );
    await openRecipePage(tester, runs: [run], items: [item]);

    expect(txt('1 Portion · dieses Kochen'), findsOneWidget);
    expect(rows(tester), [
      ('Brennwert', '400 kcal'),
      ('Fett', '10 g'),
      ('davon gesättigte Fettsäuren', '–'),
      ('Kohlenhydrate', '20 g'),
      ('davon Zucker', '0 g'),
      ('Ballaststoffe', '–'),
      ('Eiweiß', '40 g'),
      ('Salz', '–'),
    ]);
  });

  testWidgets('R4: "Nährwerte je Zutat" stays as a closed row under the '
      'table with values per line and no cooking', (tester) async {
    await openRecipePage(tester);

    final perLine = find.text('Nährwerte je Zutat');
    expect(perLine, findsOneWidget);
    expect(topOf(tester, perLine), greaterThan(topOf(tester, table)));
  });

  testWidgets('R4: no "Nährwerte je Zutat" while a cooking runs, nor without '
      'values per line', (tester) async {
    await openRecipePage(tester, runs: [runOf(originalLines)]);
    expect(find.text('Nährwerte je Zutat'), findsNothing);
  });

  testWidgets('R4: an estimate for the portion only: no "Nährwerte je '
      'Zutat"', (tester) async {
    await openRecipePage(tester, recipes: [pageOriginal(hasLineValues: false)]);
    expect(find.text('Nährwerte je Zutat'), findsNothing);
  });
}
