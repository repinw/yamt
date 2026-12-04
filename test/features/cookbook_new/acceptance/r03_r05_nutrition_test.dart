// R3-R5: nutrition stands only in the hero; the full table is closed under
// "Nährwerte im Detail"; the page below the ingredients does not jump.
//
// Red for the right reason: today the food label with kcal stands under the
// ingredients and there is no row "Nährwerte im Detail".
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/macro_grams.dart';

import 'acceptance_harness.dart';

Finder _macro(String text) => find.byWidgetPredicate(
  (widget) => widget is Text && widget.data?.replaceAll(' ', ' ') == text,
);

void main() {
  final soup = withEstimate(
    savedRecipe(
      id: 'soup',
      name: 'Kartoffelsuppe',
      portions: 4,
      lines: ['1 kg Kartoffeln', '1 l Gemüsebrühe'],
      steps: ['Kartoffeln schälen.', 'Alles kochen.'],
    ),
  );

  testWidgets('R3: the hero reads the estimate per portion and the macros', (
    tester,
  ) async {
    final app = await CookbookAcceptance.open(recipes: [soup]);
    await app.start(tester);
    await app.openRecipe(tester, 'soup');

    expect(find.text('≈ 340 kcal pro Portion · geschätzt'), findsOneWidget);
    for (final (grams, label) in [
      ('7 g', 'Eiweiß'),
      ('44 g', 'Kohlenhydrate'),
      ('14 g', 'Fett'),
    ]) {
      expect(_macro(grams), findsWidgets, reason: grams);
      expect(find.text(label), findsWidgets, reason: label);
    }
  });

  testWidgets('R3: outside the hero no kcal shows while the detail is closed', (
    tester,
  ) async {
    final app = await CookbookAcceptance.open(recipes: [soup]);
    await app.start(tester);
    await app.openRecipe(tester, 'soup');

    expect(find.text('≈ 340 kcal pro Portion · geschätzt'), findsOneWidget);
    expect(
      find.textContaining('kcal', findRichText: true),
      findsOneWidget,
      reason: 'Only the hero line names kcal.',
    );
  });

  testWidgets('R3: the macro numbers carry the fixed colours, the labels not', (
    tester,
  ) async {
    final app = await CookbookAcceptance.open(recipes: [soup]);
    await app.start(tester);
    await app.openRecipe(tester, 'soup');
    expect(_macro('7 g'), findsWidgets);

    final context = tester.element(_macro('7 g').first);
    final expected = MacroGrams.textColors(
      context,
      palette: FoodLabelColors.dark,
    );
    Color? colorOf(Finder finder) =>
        tester.widget<Text>(finder.first).style?.color;
    expect(colorOf(_macro('7 g')), expected.protein);
    expect(colorOf(_macro('44 g')), expected.carbs);
    expect(colorOf(_macro('14 g')), expected.fat);
    for (final label in ['Eiweiß', 'Kohlenhydrate', 'Fett']) {
      final color = tester.widget<Text>(find.text(label).first).style?.color;
      expect(
        [expected.protein, expected.carbs, expected.fat],
        isNot(contains(color)),
        reason: 'The label "$label" is not in a macro colour.',
      );
    }
  });

  testWidgets(
    'R4: "Nährwerte im Detail" stands closed between the ingredients and '
    '"Zubereitung", and opens the table',
    (tester) async {
      final app = await CookbookAcceptance.open(recipes: [soup]);
      await app.start(tester);
      await app.openRecipe(tester, 'soup');

      expect(find.text('Nährwerte im Detail'), findsOneWidget);
      final lastLine = tester.getTopLeft(
        find.byKey(const ValueKey<String>('recipe-ingredient-1')),
      );
      final row = tester.getTopLeft(find.text('Nährwerte im Detail'));
      final steps = tester.getTopLeft(textIgnoringCase('Zubereitung'));
      expect(row.dy, greaterThan(lastLine.dy));
      expect(row.dy, lessThan(steps.dy));
      expect(find.text('Brennwert'), findsNothing);

      await app.tapText(tester, 'Nährwerte im Detail');

      expect(find.text('Brennwert'), findsOneWidget);
    },
  );

  testWidgets(
    'R5: the closed row stands in the first frame and the steps stay where '
    'they were when the estimate arrives',
    (tester) async {
      final recipe = savedRecipe(
        id: 'soup',
        name: 'Kartoffelsuppe',
        portions: 4,
        lines: ['1 kg Kartoffeln', '1 l Gemüsebrühe'],
        steps: ['Kartoffeln schälen.', 'Alles kochen.'],
      );
      final app = await CookbookAcceptance.open(recipes: [recipe]);
      app.estimate.hold();
      await app.start(tester);
      await app.openRecipe(tester, 'soup');

      expect(find.text('Wir schätzen die Nährwerte …'), findsOneWidget);
      expect(find.text('Nährwerte im Detail'), findsOneWidget);
      final lastLine = tester.getTopLeft(
        find.byKey(const ValueKey<String>('recipe-ingredient-1')),
      );
      expect(
        tester.getTopLeft(find.text('Nährwerte im Detail')).dy,
        greaterThan(lastLine.dy),
      );
      final headingBefore = tester.getTopLeft(textIgnoringCase('Zubereitung'));
      final stepBefore = tester.getTopLeft(find.text('Kartoffeln schälen.'));

      app.estimate.release();
      await app.settle(tester);

      expect(find.text('Wir schätzen die Nährwerte …'), findsNothing);
      expect(find.textContaining('kcal pro Portion'), findsOneWidget);
      expect(tester.getTopLeft(textIgnoringCase('Zubereitung')), headingBefore);
      expect(tester.getTopLeft(find.text('Kartoffeln schälen.')), stepBefore);
    },
  );
}
