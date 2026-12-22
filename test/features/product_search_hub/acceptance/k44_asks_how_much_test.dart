// K44: a tap on a generic food whose amount the app cannot know opens the
// page that asks how much, never the AI. Finishing that page hands the food
// back as a generic food, under the name of the row, with what was typed.
import 'package:flutter/widgets.dart' show Key, Text;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/cook_line_food.dart';
import 'package:yamt/features/inventory/domain/generic_food.dart';
import 'package:yamt/features/inventory/presentation/models/recipe_food_pick.dart';
import 'package:yamt/features/inventory/presentation/widgets/stock_amount/'
    'stock_amount_inputs.dart';

import '../support/fake_product_search_sources.dart';
import 'generic_scenario.dart';
import 'recipe_plain_food_harness.dart';
import 'recipe_search_harness.dart';
import 'search_hub_scenario.dart';

const _applyKey = Key('inventory_stock_amount_apply');

/// Salz: a plain food whose line has no unit and no need.
final Map<String, Object?> _salz = serverFood(
  id: 'salz',
  name: 'Salz',
  note: null,
  icon: 'salz',
  kcal: 0,
  fat: 0,
  carbs: 0,
  protein: 0,
);

Future<PickRun> _open(
  WidgetTester tester,
  String line,
  Map<String, Object?> food,
) async {
  final off = FakeOffProductSearchRepository(
    genericFoods: {
      GenericFoodOrder.raw: await foodsOf([food]),
      GenericFoodOrder.eaten: await foodsOf([food]),
    },
  );
  final run = await openRecipeSearch(
    tester,
    args: recipeLineArgs(line),
    off: off,
  );
  await typeSearch(tester, cookLineFoodName(line));
  return run;
}

Future<void> _tapRow(WidgetTester tester, String name) async {
  final row = find.byWidgetPredicate(
    (widget) => widget is Text && widget.data == name,
  );
  expect(row, findsOneWidget, reason: 'the row $name stands there');
  await tester.tap(row);
  await tester.pumpAndSettle();
}

Future<void> _apply(WidgetTester tester) async {
  await tester.tap(find.byKey(_applyKey));
  await tester.pumpAndSettle();
}

void main() {
  searchTest('K44: "2 Scheiben Baguette", weight of one typed: the line gets '
      '2 Stück of that weight, Baguette, still a generic food', (tester) async {
    final run = await _open(tester, '2 Scheiben Baguette', serverBaguette);
    await _tapRow(tester, 'Baguette');
    expect(find.byKey(_applyKey), findsOneWidget, reason: 'the page asks');

    await tester.enterText(find.byKey(StockAmountPieceWeight.fieldKey), '35');
    await tester.pump();
    await _apply(tester);

    expect(run.closed, isTrue, reason: 'the page handed the food back');
    expect(run.popped, isA<RecipeFoodNew>());
    expect(run.item.name, 'Baguette');
    expect(run.item.genericFood, isNotNull);
    expect(run.pieces, 2);
    expect(run.item.servingQuantity, 35);
    expect(run.grams, closeTo(70, 0.0001));
    expect(run.estimates.descriptions, isEmpty, reason: 'no AI request');
  });

  searchTest('K44: "2 Scheiben Baguette", no weight typed: the line gets '
      '2 Stück of Baguette, still a generic food', (tester) async {
    final run = await _open(tester, '2 Scheiben Baguette', serverBaguette);
    await _tapRow(tester, 'Baguette');
    await _apply(tester);

    expect(run.closed, isTrue, reason: 'the page handed the food back');
    expect(run.popped, isA<RecipeFoodNew>());
    expect(run.item.name, 'Baguette');
    expect(run.item.genericFood, isNotNull);
    expect(run.pieces, 2);
    expect(run.estimates.descriptions, isEmpty, reason: 'no AI request');
  });

  searchTest('K44: the line "Salz" has no unit and no need: a tap asks how '
      'much, and the typed weight reaches the line', (tester) async {
    final run = await _open(tester, 'Salz', _salz);
    await _tapRow(tester, 'Salz');
    expect(find.byKey(_applyKey), findsOneWidget, reason: 'the page asks');
    expect(run.closed, isFalse, reason: 'nothing is handed back yet');

    await tester.enterText(find.byKey(StockAmountField.fieldKey), '500');
    await tester.pump();
    await _apply(tester);

    expect(run.closed, isTrue);
    expect(run.popped, isA<RecipeFoodNew>());
    expect(run.item.name, 'Salz');
    expect(run.item.genericFood, isNotNull);
    expect(run.grams, closeTo(500, 0.0001));
    expect(run.estimates.descriptions, isEmpty, reason: 'no AI request');
  });
}
