// R6: amounts from 1000 g and 1000 ml read as kg and l (one test per row of
// the table).
//
// Red for the right reason: today the row of "1 kg Kartoffeln" reads
// "1000 g" and "1,5 l Milch" reads "1500 ml".
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/recipe_ingredient_harness.dart';
import 'acceptance_harness.dart';

/// (line, portions saved, portions shown, amount on the row)
const _rows = <(String, int, int, String)>[
  ('1 kg Kartoffeln', 2, 2, '1 kg'),
  ('1000 g Kartoffeln', 2, 2, '1 kg'),
  ('999 g Kartoffeln', 2, 2, '999 g'),
  ('1 l Gemüsebrühe', 2, 2, '1 l'),
  ('1000 ml Gemüsebrühe', 2, 2, '1 l'),
  ('1500 ml Milch', 2, 2, '1,5 l'),
  ('1,5 l Milch', 2, 2, '1,5 l'),
  ('200 ml Sahne', 2, 2, '200 ml'),
  ('2 kg Mehl', 2, 2, '2 kg'),
  ('1250 g Kartoffeln', 2, 2, '1,25 kg'),
  ('1333 g Kartoffeln', 2, 2, '1,33 kg'),
  ('2100 g Mehl', 2, 2, '2,1 kg'),
  ('1750 ml Milch', 2, 2, '1,75 l'),
  ('500 g Mehl', 2, 4, '1 kg'),
  ('1 kg Kartoffeln', 4, 1, '250 g'),
  ('2 Zwiebeln', 2, 2, '2'),
];

void main() {
  for (final (line, saved, shown, amount) in _rows) {
    final suffix = saved == shown
        ? 'as saved'
        : 'saved for $saved, shown for $shown';
    testWidgets('R6: "$line" ($suffix) reads "$amount"', (tester) async {
      final app = await CookbookAcceptance.open(
        recipes: [
          savedRecipe(id: 'r', portions: saved, lines: [line]),
        ],
      );
      await app.start(tester);
      await app.openRecipe(tester, 'r');
      for (var i = saved; i < shown; i++) {
        await app.tapLabel(tester, 'Eine Portion mehr');
      }
      for (var i = saved; i > shown; i--) {
        await app.tapLabel(tester, 'Eine Portion weniger');
      }

      final row = find.byKey(const ValueKey<String>('recipe-ingredient-0'));
      expect(row, findsOneWidget);
      expect(recipeRowAmount(tester), amount);
    });
  }
}
