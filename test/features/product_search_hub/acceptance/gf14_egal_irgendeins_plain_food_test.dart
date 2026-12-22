import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/cook_line_food.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/models/recipe_food_pick.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';

import 'recipe_plain_food_harness.dart';

typedef _Row = ({
  // The recipe line as the cook sees it.
  String line,
  // The weight of one piece or spoon that the recipe gives, in grams.
  int? recipeGrams,
  // The foods the search server knows by name, always with the wrong
  // neighbour; null: just the food under the noun of the line.
  Map<String, Map<String, Object?>>? server,
  // The food that must be taken.
  Map<String, Object?> food,
  // The measure word the AI is asked with when it only weighs one piece.
  String? measure,
  // The weight of one portion the AI gives; null: the AI is not asked.
  double? aiPortionGrams,
  // What the line takes, in g or ml.
  double grams,
  // The count of pieces and the weight of one: only where the table says
  // "Stück of".
  double? pieces,
  double? pieceGrams,
  // The kcal of the line, exact, from the table.
  double kcal,
});

// One row per row of the table of GF14.
const List<_Row> _rows = [
  (
    line: '240 g Reis',
    server: null,
    recipeGrams: null,
    food: serverReisRoh,
    measure: null,
    aiPortionGrams: null,
    grams: 240,
    pieces: null,
    pieceGrams: null,
    kcal: 842.4,
  ),
  (
    line: '200 ml Milch',
    server: null,
    recipeGrams: null,
    food: serverMilch,
    measure: null,
    aiPortionGrams: null,
    grams: 200,
    pieces: null,
    pieceGrams: null,
    kcal: 124,
  ),
  (
    line: '50 ml Olivenöl',
    server: null,
    recipeGrams: null,
    food: serverOlivenoel,
    measure: null,
    aiPortionGrams: null,
    grams: 50,
    pieces: null,
    pieceGrams: null,
    kcal: 449.5,
  ),
  (
    line: '2 EL Olivenöl',
    server: null,
    recipeGrams: null,
    food: serverOlivenoel,
    measure: null,
    aiPortionGrams: null,
    grams: 30,
    pieces: null,
    pieceGrams: null,
    kcal: 269.7,
  ),
  (
    line: '2 EL Olivenöl',
    server: null,
    recipeGrams: 12,
    food: serverOlivenoel,
    measure: null,
    aiPortionGrams: null,
    grams: 24,
    pieces: null,
    pieceGrams: null,
    kcal: 215.76,
  ),
  (
    line: '2 Eier',
    server: null,
    recipeGrams: null,
    food: serverEi,
    measure: null,
    aiPortionGrams: null,
    grams: 110,
    pieces: 2,
    pieceGrams: 55,
    kcal: 148.5,
  ),
  (
    line: '2 Äpfel',
    server: null,
    recipeGrams: null,
    food: serverApfel,
    measure: null,
    aiPortionGrams: null,
    grams: 250,
    pieces: 2,
    pieceGrams: 125,
    kcal: 145,
  ),
  (
    line: '1 Zwiebel',
    server: null,
    recipeGrams: null,
    food: serverZwiebel,
    measure: null,
    aiPortionGrams: null,
    grams: 160,
    pieces: 1,
    pieceGrams: 160,
    kcal: 54.4,
  ),
  (
    line: '1 Zwiebel',
    server: null,
    recipeGrams: 80,
    food: serverZwiebel,
    measure: null,
    aiPortionGrams: null,
    grams: 80,
    pieces: 1,
    pieceGrams: 80,
    kcal: 27.2,
  ),
  (
    line: '3 Zehen Knoblauch',
    server: null,
    recipeGrams: 5,
    food: serverKnoblauch,
    measure: null,
    aiPortionGrams: null,
    grams: 15,
    pieces: null,
    pieceGrams: null,
    kcal: 14.55,
  ),
  (
    line: '2 Scheiben Baguette',
    server: null,
    recipeGrams: 30,
    food: serverBaguette,
    measure: null,
    aiPortionGrams: null,
    grams: 60,
    pieces: null,
    pieceGrams: null,
    kcal: 151.2,
  ),
  (
    line: '3 Zehen Knoblauch',
    server: null,
    recipeGrams: null,
    food: serverKnoblauch,
    measure: 'Zehen',
    aiPortionGrams: 4,
    grams: 12,
    pieces: null,
    pieceGrams: null,
    kcal: 11.64,
  ),
  (
    line: '2 Scheiben Baguette',
    server: null,
    recipeGrams: null,
    food: serverBaguette,
    measure: 'Scheiben',
    aiPortionGrams: 35,
    grams: 70,
    pieces: null,
    pieceGrams: null,
    kcal: 176.4,
  ),
  (
    line: '1 Knoblauch',
    server: null,
    recipeGrams: null,
    food: serverKnoblauch,
    measure: null,
    aiPortionGrams: 50,
    grams: 50,
    pieces: null,
    pieceGrams: null,
    kcal: 48.5,
  ),
  (
    line: '240 g Reis, gekocht',
    server: {'Reis, gekocht': serverReisGekocht, 'Reis': serverReisRoh},
    recipeGrams: null,
    food: serverReisGekocht,
    measure: null,
    aiPortionGrams: null,
    grams: 240,
    pieces: null,
    pieceGrams: null,
    kcal: 280.8,
  ),
  (
    line: '240 g Reis (gekocht)',
    server: {'Reis (gekocht)': serverReisGekocht, 'Reis': serverReisRoh},
    recipeGrams: null,
    food: serverReisGekocht,
    measure: null,
    aiPortionGrams: null,
    grams: 240,
    pieces: null,
    pieceGrams: null,
    kcal: 280.8,
  ),
  (
    line: '240 g gekochter Reis',
    server: {'gekochter Reis': serverReisGekocht, 'Reis': serverReisRoh},
    recipeGrams: null,
    food: serverReisGekocht,
    measure: null,
    aiPortionGrams: null,
    grams: 240,
    pieces: null,
    pieceGrams: null,
    kcal: 280.8,
  ),
  (
    line: '200 g saure Sahne',
    server: {'saure Sahne': serverSaureSahne, 'Sahne': serverSahne},
    recipeGrams: null,
    food: serverSaureSahne,
    measure: null,
    aiPortionGrams: null,
    grams: 200,
    pieces: null,
    pieceGrams: null,
    kcal: 238,
  ),
  (
    line: '100 g rote Linsen',
    server: {'rote Linsen': serverLinsenRot, 'Linsen': serverLinsenBraun},
    recipeGrams: null,
    food: serverLinsenRot,
    measure: null,
    aiPortionGrams: null,
    grams: 100,
    pieces: null,
    pieceGrams: null,
    kcal: 334,
  ),
  (
    line: '2 große Eier',
    server: {'Eier': serverEi},
    recipeGrams: null,
    food: serverEi,
    measure: null,
    aiPortionGrams: null,
    grams: 110,
    pieces: 2,
    pieceGrams: 55,
    kcal: 148.5,
  ),
  (
    line: '1 Zwiebel, fein gewürfelt',
    server: {'Zwiebel': serverZwiebel},
    recipeGrams: null,
    food: serverZwiebel,
    measure: null,
    aiPortionGrams: null,
    grams: 160,
    pieces: 1,
    pieceGrams: 160,
    kcal: 54.4,
  ),
];

double _per100(Map<String, Object?> food, String key) =>
    ((food['nutrition']! as Map<String, Object?>)[key]! as num).toDouble();

CookLineConversion? _conversion(int? grams) => grams == null
    ? null
    : CookLineConversion(
        amountPerPiece: grams,
        unit: TemplateIngredientUnit.gram,
      );

String _label(_Row row) {
  final recipe = row.recipeGrams == null
      ? ''
      : ', the recipe gives ${row.recipeGrams} g for one';
  final estimate = row.aiPortionGrams == null
      ? ''
      : ', no weight; the estimate says ${row.aiPortionGrams} g for one';
  return '"${row.line}"$recipe$estimate';
}

void main() {
  for (final row in _rows) {
    testWidgets('GF14: ${_label(row)} takes ${row.food['name']} from the '
        'list: ${row.grams} g, ${row.kcal} kcal', (tester) async {
      final args = recipeLineArgs(
        row.line,
        conversion: _conversion(row.recipeGrams),
      );
      final run = await openRecipePick(
        tester,
        args: args,
        server: ServerWord.knows(
          row.server ?? {cookLineFoodName(row.line): row.food},
        ),
        ai: row.aiPortionGrams == null
            ? null
            : aiEstimate(args.initialQuery!, portionGrams: row.aiPortionGrams!),
      );

      await tapAnything(tester);

      expect(run.closed, isTrue, reason: 'the page handed the food back');
      // A new food that goes into the Vorrat.
      expect(run.popped, isA<RecipeFoodNew>());
      // The name the server gives, without its addition.
      expect(run.item.name, row.food['name']);
      expect(run.item.aiEstimated, isFalse);
      expect(run.grams, closeTo(row.grams, 0.0001));
      expect(run.kcal, closeTo(row.kcal, 0.001));
      expect(
        run.fat,
        closeTo(_per100(row.food, 'fat') * row.grams / 100, 0.001),
      );
      expect(
        run.carbs,
        closeTo(_per100(row.food, 'carbohydrates') * row.grams / 100, 0.001),
      );
      expect(
        run.protein,
        closeTo(_per100(row.food, 'proteins') * row.grams / 100, 0.001),
      );
      if (row.pieces != null) {
        expect(run.item.amountUnit, InventoryAmountUnit.piece);
        expect(run.pieces, closeTo(row.pieces!, 0.0001));
        expect(run.item.servingQuantity, closeTo(row.pieceGrams!, 0.0001));
      }
      // Exactly one request to the search server, with the line's food.
      expect(run.foods.requests, hasLength(1));
      // The AI is asked only for the weight of one piece, and never for a
      // line that has a weight.
      expect(
        run.estimates.descriptions,
        row.aiPortionGrams == null ? isEmpty : hasLength(1),
      );
      // For the weight of one piece the AI gets the measure of the line too,
      // not only the food: else it answers a whole portion.
      if (row.measure != null) {
        expect(run.estimates.descriptions.single, contains(row.measure));
        expect(
          run.estimates.descriptions.single,
          contains(cookLineFoodName(row.line)),
        );
      }
    });
  }

  testWidgets('GF14: one request names the readings of the line in order: '
      'the whole text, the phrase, the noun, without doubles', (tester) async {
    final run = await openRecipePick(
      tester,
      args: recipeLineArgs('240 g gekochter Reis'),
      server: const ServerWord.knows({
        'gekochter Reis': serverReisGekocht,
        'Reis': serverReisRoh,
      }),
    );

    await tapAnything(tester);

    expect(run.foods.requests, [
      ['gekochter Reis', 'Reis'],
    ]);
  });

  testWidgets('GF14: the first known name wins, though a later one is known '
      'too', (tester) async {
    final run = await openRecipePick(
      tester,
      args: recipeLineArgs('240 g Reis, gekocht'),
      server: const ServerWord.knows({
        'Reis, gekocht': serverReisGekocht,
        'Reis': serverReisRoh,
      }),
    );

    await tapAnything(tester);

    expect(run.foods.requests, hasLength(1));
    expect(run.foods.requests.single.first, 'Reis, gekocht');
    expect(run.kcal, closeTo(280.8, 0.001));
  });

  testWidgets('GF14: a Reis in the Vorrat does not stop it: the tap still '
      'gives a new food, never the Vorrat item', (tester) async {
    final reis = InventoryItem.create(
      id: 'vorrat-reis',
      name: 'Reis',
      entryDate: DateTime(2026, 12, 20),
      storeName: 'Store',
      quantity: 1,
      initialAmount: 1000,
      currentAmount: 1000,
      amountUnit: InventoryAmountUnit.gram,
    );
    final run = await openRecipePick(
      tester,
      args: recipeLineArgs('240 g Reis', takesFromStock: true),
      server: const ServerWord.knows({'Reis': serverReisRoh}),
      stock: [reis],
    );

    await tapAnything(tester);

    expect(run.popped, isA<RecipeFoodNew>());
    expect(run.item.id, isNot('vorrat-reis'));
    expect(run.kcal, closeTo(842.4, 0.001));
  });

  testWidgets('GF14: 1 Pandanblatt (not in the list) is the AI estimate as '
      'today', (tester) async {
    final args = recipeLineArgs('1 Pandanblatt');
    final run = await openRecipePick(
      tester,
      args: args,
      server: const ServerWord.knowsNothing(),
      ai: aiEstimate('Pandanblatt', portionGrams: 20),
    );

    await tapAnything(tester);

    expect(run.popped, isA<RecipeFoodNew>());
    expect(run.item.aiEstimated, isTrue);
    expect(run.foods.requests, hasLength(1));
    expect(run.estimates.descriptions, hasLength(1));
    // The values are the estimate's (999 kcal per 100 g, 20 g).
    expect(run.kcal, closeTo(199.8, 0.001));
  });
}
