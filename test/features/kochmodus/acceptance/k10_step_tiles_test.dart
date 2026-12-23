import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_shelf.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import 'recipe_step_acceptance_harness.dart';

// "Tipp auf eine Zutat oder sag, was du nimmst. Ohne Wiegen schätzen wir das
// Gewicht." (K10)
const _hint =
    'Tipp auf eine Zutat oder sag, was du nimmst. '
    'Ohne Wiegen schätzen wir das Gewicht.';

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  Future<void> close(WidgetTester tester) =>
      tester.pumpWidget(const SizedBox.shrink());

  testWidgets('K10: step 2 shows one tile for each of the four lines it '
      'uses and none for "200 g Nudeln"', (tester) async {
    await openGuide(tester, harness, assignedRecipe(), 1);

    expect(allTiles, findsNWidgets(4));
    expect(find.byKey(tileKey('line-0')), findsNothing);
    for (final id in ['line-1', 'line-2', 'line-3', 'line-4']) {
      expect(find.byKey(tileKey(id)), findsOneWidget, reason: id);
    }
    await close(tester);
  });

  testWidgets(
    'K10: each tile has its symbol, the amount with the food name and a '
    'weight',
    (tester) async {
      await openGuide(tester, harness, assignedRecipe(), 1);

      const expected = {
        'line-1': ('1 Zwiebel', ShoppingItemIcon.vegetable),
        'line-2': ('1 Dose Thunfisch', ShoppingItemIcon.fish),
        'line-3': ('1 Dose Mais', ShoppingItemIcon.can),
        'line-4': ('2 EL Mayonnaise', ShoppingItemIcon.spice),
      };
      for (final MapEntry(key: id, value: (name, icon)) in expected.entries) {
        final tile = find.byKey(tileKey(id));
        expect(iconsIn(tester, tile), [icon], reason: '$id symbol');
        expect(
          find.descendant(of: tile, matching: textExactly(name)),
          findsOneWidget,
          reason: '$id amount and name',
        );
        expect(
          joined(tester, tile),
          matches(RegExp(r'\d[\d.,]*\s*(g|ml)\b')),
          reason: '$id weight',
        );
      }
      await close(tester);
    },
  );

  testWidgets('K10: below the tiles reads the tip about tapping or '
      'saying what you take', (tester) async {
    await openGuide(tester, harness, assignedRecipe(), 1);

    expect(textExactly(_hint), findsOneWidget);
    await close(tester);
  });

  testWidgets('K10: a step to which the AI assigned no line shows no '
      'tile', (tester) async {
    await openGuide(tester, harness, assignedRecipe(), 0);

    expect(allTiles, findsNothing);
    await close(tester);
  });
}
