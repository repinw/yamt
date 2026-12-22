// K14, K44 (S52): "Keine passenden Produkte gefunden." shows only when
// nothing at all was found: no own pack, no generic food, no product.
import 'package:flutter/widgets.dart' show Text;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/generic_food.dart';

import '../support/fake_product_search_sources.dart';
import 'collect_scenario.dart';
import 'generic_scenario.dart';
import 'recipe_plain_food_harness.dart';
import 'recipe_search_harness.dart';
import 'search_hub_scenario.dart';

const _nothing = 'Keine passenden Produkte gefunden.';

void main() {
  searchTest('K14 (S52): Essen: typed "Apfel", a generic food and no product: '
      'no such text, Apfel shows', (tester) async {
    await openCollecting(
      tester,
      essen,
      off: await serverWith(eaten: [serverApfel], perWord: true),
    );
    await typeSearch(tester, 'Apfel');

    expect(rowOf('Apfel'), findsOneWidget);
    expect(find.text(_nothing), findsNothing);
  });

  searchTest('K14 (S52): Essen: typed "Xyzq", nothing at all: the text '
      'shows (K5)', (tester) async {
    await openCollecting(
      tester,
      essen,
      off: await serverWith(eaten: [serverApfel], perWord: true),
    );
    await typeSearch(tester, 'Xyzq');

    expect(find.text(_nothing), findsOneWidget);
  });

  searchTest('K44 (S52): recipe search: typed "Reis", plain foods and no '
      'product: no such text, Reis, roh shows', (tester) async {
    final off = FakeOffProductSearchRepository(
      genericFoods: {
        GenericFoodOrder.raw: await foodsOf([serverReisRoh, serverReisGekocht]),
      },
    );
    await openRecipeSearch(
      tester,
      args: recipeLineArgs('200 g Reis'),
      off: off,
    );
    await typeSearch(tester, 'Reis');

    expect(
      find.byWidgetPredicate((w) => w is Text && w.data == 'Reis, roh'),
      findsOneWidget,
    );
    expect(find.text(_nothing), findsNothing);
  });

  searchTest('K44 (S52): recipe search: typed "Xyzq", nothing at all: the '
      'text shows', (tester) async {
    final off = FakeOffProductSearchRepository();
    await openRecipeSearch(
      tester,
      args: recipeLineArgs('200 g Reis'),
      off: off,
    );
    await typeSearch(tester, 'Xyzq');

    expect(find.text(_nothing), findsOneWidget);
  });
}
