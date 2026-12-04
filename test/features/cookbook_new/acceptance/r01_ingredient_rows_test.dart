// R1: ingredient rows show a symbol and claim nothing without an own
// assignment.
//
// Red for the right reason: today a row has no symbol (no ShoppingItemDisc),
// and the row of a cook run line shows no "Aus deinem Vorrat gewählt".
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_cached_network_image.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_shelf.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shelf/shopping_item_disc.dart';

import '../../kochmodus/kochmodus_fixtures.dart';
import '../../recipes/cook_run_fixtures.dart';
import 'acceptance_harness.dart';

const _lines = ['1 kg Kartoffeln', '1 l Gemüsebrühe', '2 Zwiebeln'];
const _symbols = ['vegetable', 'can', 'herb'];

Finder _row(int index) =>
    find.byKey(ValueKey<String>('recipe-ingredient-$index'));

void _expectSymbolRow(WidgetTester tester, int index, ShoppingItemIcon icon) {
  final row = _row(index);
  expect(row, findsOneWidget, reason: 'Row $index of the recipe page.');
  final disc = find.descendant(
    of: row,
    matching: find.byType(ShoppingItemDisc),
  );
  expect(disc, findsOneWidget, reason: 'Row $index shows a symbol.');
  expect(tester.widget<ShoppingItemDisc>(disc).icon, icon);
  expect(
    find.descendant(of: row, matching: find.byType(AppCachedNetworkImage)),
    findsNothing,
    reason: 'No photo without an own assignment.',
  );
  expect(
    find.descendant(of: row, matching: find.byIcon(Icons.check_rounded)),
    findsNothing,
  );
  for (final text in textsIn(tester, row)) {
    expect(
      RegExp(r'\b(da|fehlt)\b').hasMatch(text),
      isFalse,
      reason: 'Row $index claims "da" or "fehlt": "$text".',
    );
  }
}

void main() {
  final recipe = savedRecipe(
    id: 'soup',
    name: 'Kartoffelsuppe',
    portions: 4,
    lines: _lines,
    assignment: assignmentOf(_lines, const [], symbols: _symbols),
  );

  testWidgets('R1: each row shows a symbol, the amount in bold, and the food', (
    tester,
  ) async {
    final app = await CookbookAcceptance.open(recipes: [recipe]);
    await app.start(tester);
    await app.openRecipe(tester, 'soup');

    _expectSymbolRow(tester, 0, ShoppingItemIcon.vegetable);
    _expectSymbolRow(tester, 1, ShoppingItemIcon.can);
    _expectSymbolRow(tester, 2, ShoppingItemIcon.herb);
    expect(boldSpanIn(tester, _row(0)), '1 kg');
    expect(
      find.textContaining('Kartoffeln', findRichText: true),
      findsOneWidget,
    );
  });

  testWidgets('R1: the Vorrat holds "Kartoffeln", not chosen for the line', (
    tester,
  ) async {
    final app = await CookbookAcceptance.open(
      recipes: [recipe],
      stock: [stockNamed('k', 'Kartoffeln')],
    );
    await app.start(tester);
    await app.openRecipe(tester, 'soup');

    _expectSymbolRow(tester, 0, ShoppingItemIcon.vegetable);
  });

  testWidgets('R1: the Vorrat holds no potatoes', (tester) async {
    final app = await CookbookAcceptance.open(
      recipes: [recipe],
      stock: [stockNamed('b', 'Butter')],
    );
    await app.start(tester);
    await app.openRecipe(tester, 'soup');

    _expectSymbolRow(tester, 0, ShoppingItemIcon.vegetable);
  });

  testWidgets('R1: the Vorrat is empty', (tester) async {
    final app = await CookbookAcceptance.open(recipes: [recipe]);
    await app.start(tester);
    await app.openRecipe(tester, 'soup');

    _expectSymbolRow(tester, 0, ShoppingItemIcon.vegetable);
  });

  testWidgets(
    'R1: a cook run holds a Vorrat item with a photo chosen in "Vorbereiten"',
    (tester) async {
      final app = await CookbookAcceptance.open(
        recipes: [recipe],
        stock: [
          stockNamed(
            'k',
            'Kartoffeln',
            imageUrl: 'https://example.test/kartoffeln.jpg',
          ),
        ],
      );
      await tester.runAsync(
        () => app.kitchen.start(
          buildCookRun(
            id: 'recipe-soup',
            recipeId: 'soup',
            portions: 4,
            lines: [
              textLine(
                'line-0',
                '1 kg Kartoffeln',
                settlement: assigned({'k': 1000}),
              ),
              textLine('line-1', '1 l Gemüsebrühe'),
              textLine('line-2', '2 Zwiebeln'),
            ],
          ),
        ),
      );
      await app.start(tester);
      await app.openRecipe(tester, 'soup');

      final row = _row(0);
      expect(row, findsOneWidget);
      expect(
        find.descendant(of: row, matching: find.byType(AppCachedNetworkImage)),
        findsOneWidget,
        reason: "The item's product photo.",
      );
      expect(
        find.descendant(of: row, matching: find.byType(ShoppingItemDisc)),
        findsNothing,
        reason: 'The photo replaces the symbol.',
      );
      expect(
        find.descendant(
          of: row,
          matching: find.text('Aus deinem Vorrat gewählt'),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'R1: a cook run whose line is not answered yet shows the symbol',
    (tester) async {
      final app = await CookbookAcceptance.open(
        recipes: [recipe],
        stock: [stockNamed('k', 'Kartoffeln')],
      );
      await tester.runAsync(
        () => app.kitchen.start(
          buildCookRun(
            id: 'recipe-soup',
            recipeId: 'soup',
            portions: 4,
            lines: [
              textLine('line-0', '1 kg Kartoffeln'),
              textLine('line-1', '1 l Gemüsebrühe'),
              textLine('line-2', '2 Zwiebeln'),
            ],
          ),
        ),
      );
      await app.start(tester);
      await app.openRecipe(tester, 'soup');

      _expectSymbolRow(tester, 0, ShoppingItemIcon.vegetable);
    },
  );
}
