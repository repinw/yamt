// K44: the search for a recipe line shows the typed plain foods, raw first, at
// most three, without a plus, below the Vorrat foods and above the products;
// a tap fills the line with the amount GF14 gives it.
import 'package:flutter/widgets.dart' show Key, Text;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/cook_line_food.dart';
import 'package:yamt/features/inventory/domain/generic_food.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/models/recipe_food_pick.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_hub_recipe_view/product_search_hub_recipe_sections.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_hub_recipe_view/product_search_hub_recipe_view.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';

import '../support/fake_product_search_sources.dart';
import 'generic_scenario.dart';
import 'recipe_plain_food_harness.dart';
import 'recipe_search_harness.dart';
import 'search_hub_scenario.dart';

const _askKey = Key('inventory_stock_amount_apply');

Future<(PickRun, FakeOffProductSearchRepository)> _open(
  WidgetTester tester,
  String line, {
  required List<Map<String, Object?>> foods,
  int? recipeGrams,
  List<InventoryItem> stock = const [],
  bool takesFromStock = false,
  bool pieceWeightEstimated = false,
}) async {
  final off = FakeOffProductSearchRepository(
    genericFoods: {
      GenericFoodOrder.raw: await foodsOf(foods),
      GenericFoodOrder.eaten: await foodsOf(foods.reversed.toList()),
    },
  );
  final run = await openRecipeSearch(
    tester,
    args: _estimated(
      recipeLineArgs(
        line,
        takesFromStock: takesFromStock,
        conversion: recipeGrams == null
            ? null
            : CookLineConversion(
                amountPerPiece: recipeGrams,
                unit: TemplateIngredientUnit.gram,
              ),
      ),
      pieceWeightEstimated,
    ),
    off: off,
    stock: stock,
  );
  await typeSearch(tester, cookLineFoodName(line));
  return (run, off);
}

/// [args] whose piece weight is, or is not, only the AI's estimate (GF14).
ProductSearchHubRouteArgs _estimated(
  ProductSearchHubRouteArgs args,
  bool estimated,
) => ProductSearchHubRouteArgs(
  mode: args.mode,
  ingredient: args.ingredient,
  initialQuery: args.initialQuery,
  ingredientUnit: args.ingredientUnit,
  ingredientNeed: args.ingredientNeed,
  pieceWeight: args.pieceWeight,
  pieceWeightEstimated: estimated,
  takesFromStock: args.takesFromStock,
);

/// The name of a row. Only a `Text` counts, so the search field, which holds
/// the typed word, is never taken for a row.
Finder _row(String name) => find.byWidgetPredicate(
  (widget) => widget is Text && widget.data == name,
  description: 'the row "$name"',
);

Future<void> _tap(WidgetTester tester, String name) async {
  expect(_row(name), findsOneWidget, reason: 'the row $name stands there');
  await tester.tap(_row(name));
  await tester.pumpAndSettle();
}

void main() {
  group('K44 what the recipe search shows', () {
    searchTest('K44: typing Reis shows Reis, roh then Reis, gekocht, asked '
        'raw first, and no plus', (tester) async {
      final (_, off) = await _open(
        tester,
        '200 g Reis',
        foods: [serverReisRoh, serverReisGekocht],
      );

      expect(_row('Reis, roh'), findsOneWidget);
      expect(_row('Reis, gekocht'), findsOneWidget);
      expect(
        tester.getCenter(_row('Reis, roh')).dy,
        lessThan(tester.getCenter(_row('Reis, gekocht')).dy),
      );
      expect(off.askedOrders, isNotEmpty);
      expect(off.askedOrders.toSet(), {GenericFoodOrder.raw});
      expect(find.bySemanticsLabel(RegExp('dazunehmen')), findsNothing);
    });

    searchTest('K44: never more than three plain foods', (tester) async {
      await _open(
        tester,
        '1 Scheibe Brot',
        foods: [
          serverBrot,
          serverToastbrot,
          serverFiller('Vollkornbrot'),
          serverFiller('Roggenbrot'),
        ],
      );

      for (final name in ['Brot', 'Toastbrot', 'Vollkornbrot']) {
        expect(_row(name), findsOneWidget, reason: 'the row $name');
      }
      expect(_row('Roggenbrot'), findsNothing);
    });

    searchTest('K44: the plain foods stand below the Vorrat foods and above '
        'the products', (tester) async {
      final reis = vorratFood('Reis Vorrat', left: 800);
      final off = FakeOffProductSearchRepository(
        results: [hit('Reis', brand: 'Uncle', code: 'uncle-1')],
        genericFoods: {
          GenericFoodOrder.raw: await foodsOf([
            serverReisRoh,
            serverReisGekocht,
          ]),
        },
      );
      await openRecipeSearch(
        tester,
        args: recipeLineArgs('200 g Reis', takesFromStock: true),
        off: off,
        stock: [reis],
      );
      await typeSearch(tester, 'Reis');

      final stock = find.byKey(ProductSearchHubRecipeView.stockHitKey(reis.id));
      final product = find.byKey(RecipeCatalogHits.resultKey('uncle-1'));
      expect(stock, findsOneWidget, reason: 'the Vorrat food');
      expect(product, findsOneWidget, reason: 'the product');
      final generic = tester.getCenter(_row('Reis, roh')).dy;
      expect(tester.getCenter(stock).dy, lessThan(generic));
      expect(generic, lessThan(tester.getCenter(product).dy));
    });
  });

  group('K44 a tap fills the line', () {
    // (line, recipe grams for one, food name tapped, row shown, grams,
    //  pieces, grams of one piece)
    for (final (line, recipeGrams, foods, row, grams, pieces, one)
        in <
          (
            String,
            int?,
            List<Map<String, Object?>>,
            String,
            double,
            double?,
            double?,
          )
        >[
          (
            '200 g Reis',
            null,
            [serverReisRoh, serverReisGekocht],
            'Reis, roh',
            200,
            null,
            null,
          ),
          (
            '200 g Reis',
            null,
            [serverReisRoh, serverReisGekocht],
            'Reis, gekocht',
            200,
            null,
            null,
          ),
          ('2 Äpfel', null, [serverApfel], 'Apfel', 250, 2, 125),
          ('2 Scheiben Baguette', 30, [serverBaguette], 'Baguette', 60, 2, 30),
        ]) {
      searchTest('K44: "$line" with a tap on "$row" gets $grams g under '
          'that name', (tester) async {
        final (run, _) = await _open(
          tester,
          line,
          foods: foods,
          recipeGrams: recipeGrams,
        );

        await _tap(tester, row);

        expect(run.closed, isTrue, reason: 'the page handed the food back');
        expect(run.popped, isA<RecipeFoodNew>());
        expect(run.item.name, row);
        expect(run.item.genericFood, isNotNull);
        expect(run.grams, closeTo(grams, 0.0001));
        expect(run.pieces, pieces == null ? isNull : closeTo(pieces, 0.0001));
        if (one != null) expect(run.item.servingQuantity, one);
        expect(run.estimates.descriptions, isEmpty, reason: 'no AI request');
      });
    }

    searchTest('K44: a tap never takes the Vorrat food of the same name', (
      tester,
    ) async {
      final reis = vorratFood('Reis', left: 800, id: 'vorrat-reis');
      final (run, _) = await _open(
        tester,
        '200 g Reis',
        foods: [serverReisRoh, serverReisGekocht],
        stock: [reis],
        takesFromStock: true,
      );

      await _tap(tester, 'Reis, roh');

      expect(run.popped, isA<RecipeFoodNew>());
      expect(run.item.id, isNot('vorrat-reis'));
    });

    searchTest('K44: "2 Scheiben Baguette" without a weight for one asks '
        'how much, and no AI request is made', (tester) async {
      final (run, _) = await _open(
        tester,
        '2 Scheiben Baguette',
        foods: [serverBaguette],
      );

      await _tap(tester, 'Baguette');

      expect(find.byKey(_askKey), findsOneWidget, reason: 'the page asks');
      expect(run.closed, isFalse, reason: 'nothing is handed back yet');
      expect(run.estimates.descriptions, isEmpty);
    });

    searchTest('K44: closing the question for Baguette changes nothing', (
      tester,
    ) async {
      final (run, _) = await _open(
        tester,
        '2 Scheiben Baguette',
        foods: [serverBaguette],
      );
      await _tap(tester, 'Baguette');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.byKey(_askKey), findsNothing);
      expect(run.closed, isFalse, reason: 'the line stays as before');
      expect(_row('Baguette'), findsOneWidget, reason: 'still searching');
      expect(run.estimates.descriptions, isEmpty);
    });
  });

  group('GF14 a tap on a plain food and the weight of one piece', () {
    for (final (estimated, grams, one) in <(bool, double, double)>[
      (true, 110, 55),
      (false, 100, 50),
    ]) {
      final source = estimated
          ? 'only estimated by the AI'
          : 'from the recipe or the cook';
      searchTest('GF14: line "2 Eier", 50 g for one piece $source'
          ': a tap on "Ei" takes 2 pieces of $one g', (tester) async {
        final (run, _) = await _open(
          tester,
          '2 Eier',
          foods: [serverEi],
          recipeGrams: 50,
          pieceWeightEstimated: estimated,
        );

        await _tap(tester, 'Ei');

        expect(run.popped, isA<RecipeFoodNew>());
        expect(run.pieces, 2);
        expect(run.item.servingQuantity, one);
        expect(run.grams, closeTo(grams, 0.0001));
      });
    }
  });
}
