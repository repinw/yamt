import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';

import '../../product_search_hub/acceptance/search_hub_scenario.dart'
    show fullLabel, hit, searchTest, vorratFood;
import 'eat_dock_handles.dart';
import 'eat_dock_harness.dart';

// Source: K102 in lib/features/inventory/CRITERIA.md (#1062): "opens ready"
// is: the number has the focus, its whole text is selected, and the keyboard
// for numbers is open.

void main() {
  searchTest('K102: search: tap the generic food Apfel: opens ready', (
    tester,
  ) async {
    await openApfelPage(tester);
    expectOpensReady(tester);
  });

  searchTest('K102: search: tap the brand food "Skyr Natur", not in the '
      'Vorrat: opens ready', (tester) async {
    await openSearchPage(
      tester,
      'Skyr Natur Milbona',
      typed: 'Skyr',
      hits: [
        hit(
          'Skyr Natur',
          brand: 'Milbona',
          serving: 150,
          nutrition: fullLabel(62),
        ),
      ],
    );
    expectOpensReady(tester);
  });

  searchTest('K102: search: tap an own pack with a rest in the Vorrat (S55): '
      'opens ready', (tester) async {
    await openSearchPage(
      tester,
      'Skyr Natur',
      vorrat: [vorratFood('Skyr Natur', left: 97, manual: true)],
    );
    expectOpensReady(tester);
  });

  searchTest('K102: search while collecting: tap a food that lies in the '
      'Vorrat (S12): opens ready', (tester) async {
    await openSearchPage(
      tester,
      'Skyr Natur',
      vorrat: [vorratFood('Skyr Natur', left: 97)],
      hits: [
        hit('Apfel', brand: 'Vergro', serving: 90, nutrition: fullLabel(58)),
      ],
      collectingFirst: true,
    );
    expectOpensReady(tester);
  });

  searchTest('K102: a page opened to plan a later day opens ready', (
    tester,
  ) async {
    await openApfelPage(
      tester,
      args: ProductSearchHubRouteArgs.diary(
        preselectedMealType: MealType.lunch,
        preselectedLoggedAt: today.add(const Duration(days: 1)),
      ),
    );
    expectOpensReady(tester);
  });

  testWidgets(
    'K102: Vorrat: tap the item "Bio Magerquark Natur": opens ready',
    (tester) async {
      await openItemPage(tester, magerquark());
      expectOpensReady(tester);
    },
  );

  testWidgets('K102: Vorrat: tap the cooked meal "Chili sin Carne": opens '
      'ready', (tester) async {
    await openMealPage(tester, chili());
    expectOpensReady(tester);
  });

  testWidgets('K102: Vorrat: tap an item with nothing left: no number, no '
      'keyboard; the page as today', (tester) async {
    await openItemPage(tester, magerquark(left: 0));
    expect(find.byKey(eatDockNumberKey), findsNothing);
    expect(keyboardOpen(tester), isFalse);
  });
}
