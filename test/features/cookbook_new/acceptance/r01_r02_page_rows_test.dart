// R1 (the rows while a cooking runs) and R2 (a row tap opens "Vorbereiten"
// only while a cooking runs, an arrow stands only then), on the recipe page
// of the example recipe. The drawn icons and the photo of a chosen item are
// in r01_ingredient_rows_test.dart.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';

import 'recipe_page_harness.dart';

void main() {
  Finder row(int index) => find.byKey(key('recipe-ingredient-$index'));

  final item = vorratItem('i-1', kcal: 160, protein: 16, carbs: 8, fat: 4);

  testWidgets('R1: no cooking: no row claims "da", "bereit", "offen" or '
      '"fehlt"', (tester) async {
    await openRecipePage(tester, items: [item]);

    for (var i = 0; i < 5; i++) {
      final read = textOf(row(i));
      expect(
        RegExp(r'\b(da|fehlt|bereit|offen)\b').hasMatch(read),
        isFalse,
        reason: 'Row $i reads "$read".',
      );
    }
    expect(find.text('Aus deinem Vorrat gewählt'), findsNothing);
  });

  testWidgets('R1: a cooking: "bereit", "Im Rezept …", "statt …", "offen" on '
      'the rows, and no "Aus deinem Vorrat gewählt"', (tester) async {
    final run = withOwnAmount(
      runOf(
        originalLines,
        settle: {0: takes('i-1', 400)},
        swaps: {1: 'Chinakohl'},
      ),
      0,
      400,
    );
    await openRecipePage(tester, runs: [run], items: [item]);

    final hack = textOf(row(0));
    expect(hack, contains('400 g'));
    expect(hack, contains('Rinderhack'));
    expect(hack, contains('Im Rezept 500 g'));
    expect(hack, contains('bereit'));
    final kohl = textOf(row(1));
    expect(kohl, contains('800 g'));
    expect(kohl, contains('Chinakohl'));
    expect(kohl, contains('statt Spitzkohl'));
    expect(kohl, contains('offen'));
    expect(textOf(row(2)), contains('offen'));
    expect(find.text('Aus deinem Vorrat gewählt'), findsNothing);
  });

  testWidgets('R2: without a cooking a row has no arrow and a tap opens '
      'nothing', (tester) async {
    final page = await openRecipePage(tester);
    final before = page.location;

    await tester.tap(row(1));
    await settlePage(tester);

    expect(page.location, before);
    expect(find.textContaining('assign '), findsNothing);
    expect(find.textContaining('run '), findsNothing);
    expect(txtCi('Hast du das da?'), findsNothing);
  });

  Finder arrow(int index) => find.descendant(
    of: row(index),
    matching: find.byIcon(Icons.chevron_right_rounded),
  );

  testWidgets('R2: no cooking: no row has an arrow at its end', (tester) async {
    await openRecipePage(tester);

    for (var i = 0; i < 5; i++) {
      expect(arrow(i), findsNothing, reason: 'Row $i.');
    }
  });

  testWidgets('R2: a cooking runs: every row has an arrow at its end', (
    tester,
  ) async {
    await openRecipePage(tester, runs: [runOf(originalLines)]);

    for (var i = 0; i < 5; i++) {
      expect(arrow(i), findsOneWidget, reason: 'Row $i.');
    }
  });

  testWidgets('R2: the page opened a second time (leave, come back) shows the '
      'arrows of the running cooking and throws nothing', (tester) async {
    final page = await openRecipePage(tester, runs: [runOf(originalLines)]);

    await reopen(tester, page);

    expect(arrow(1), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('R2: while a cooking runs, a tap opens "Vorbereiten" at this '
      'row, not at the first', (tester) async {
    final page = await openRecipePage(tester, runs: [runOf(originalLines)]);

    await tester.tap(row(1));
    await settlePage(tester);

    expect(
      page.location,
      AppRoutes.homeCookPath(recipeId, portions: 4, line: 1),
    );
  });

  testWidgets('R2: paused, a tap opens "Vorbereiten" at the row too', (
    tester,
  ) async {
    final page = await openRecipePage(
      tester,
      runs: [runOf(originalLines).copyWith(step: CookRunStep.paused)],
    );

    await tester.tap(row(2));
    await settlePage(tester);

    expect(
      page.location,
      AppRoutes.homeCookPath(recipeId, portions: 4, line: 2),
    );
  });
}
