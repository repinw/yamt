// Z5: an unknown symbol name shows the general symbol.
//
// Red for the right reason: today no row shows a symbol at all (no
// ShoppingItemDisc on the recipe page or in "Vorbereiten").
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_shelf.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shelf/shopping_item_disc.dart';

import 'acceptance_harness.dart';

void main() {
  const lines = ['200 g Nudeln'];
  final recipe = savedRecipe(
    lines: lines,
    assignment: assignmentOf(lines, const [], symbols: ['hyperspace']),
  );

  testWidgets('Z5: the recipe page shows the general symbol and the text', (
    tester,
  ) async {
    final app = await CookbookAcceptance.open(recipes: [recipe]);
    await app.start(tester);

    await app.openRecipe(tester, 'recipe-1');

    final row = find.byKey(const ValueKey<String>('recipe-ingredient-0'));
    expect(row, findsOneWidget);
    expect(
      find.descendant(
        of: row,
        matching: find.textContaining('Nudeln', findRichText: true),
      ),
      findsOneWidget,
    );
    final disc = find.descendant(
      of: row,
      matching: find.byType(ShoppingItemDisc),
    );
    expect(disc, findsOneWidget);
    expect(tester.widget<ShoppingItemDisc>(disc).icon, ShoppingItemIcon.other);
  });

  testWidgets('Z5: "Vorbereiten" shows the general symbol and the text', (
    tester,
  ) async {
    final app = await CookbookAcceptance.open(recipes: [recipe]);
    await app.start(tester);
    await app.openRecipe(tester, 'recipe-1');

    await app.tapText(tester, 'Vorbereiten');

    expect(textIgnoringCase('Hast du das da?'), findsOneWidget);
    expect(find.textContaining('Nudeln', findRichText: true), findsWidgets);
    final discs = find.byType(ShoppingItemDisc);
    expect(discs, findsWidgets, reason: 'Vorbereiten shows the symbol.');
    for (final element in discs.evaluate()) {
      expect((element.widget as ShoppingItemDisc).icon, ShoppingItemIcon.other);
    }
  });
}
