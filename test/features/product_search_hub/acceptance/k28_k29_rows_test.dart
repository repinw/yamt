import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';

import '../support/fake_search_vorrat.dart';
import 'search_hub_harness.dart';
import 'search_hub_scenario.dart';

/// A food whose label has every nutrient, so that a tap opens the eat page
/// and not the editor (which needs the router of the app).
const _complete = GlobalFoodNutrition(
  qualityStatus: GlobalFoodNutritionQualityStatus.unverified,
  per100Kcal: 52,
  per100Protein: 1,
  per100Carbs: 10,
  per100Fat: 1,
  per100Salt: 0.1,
  per100SaturatedFat: 0.2,
  per100Sugar: 5,
  per100Fiber: 2,
);

void main() {
  final withPlus = <String, ProductSearchHubRouteArgs>{
    'Essen': ways['Essen']!,
    'Vorrat': ways['Vorrat']!,
  };
  for (final entry in withPlus.entries) {
    searchTest('K28: ${entry.key} has the plus on rows with kcal, none on a '
        'hit without kcal', (tester) async {
      await openSearch(
        tester,
        entry.value,
        vorrat: [vorratFood('Bauernbrot', left: 320)],
        hits: [
          hit('Brot', brand: 'Vergro', nutrition: label(kcal: 52)),
          hit('Brot', brand: 'Lidl'),
        ],
      );
      await typeSearch(tester, 'Brot');
      expect(rowOf('Lidl'), findsOneWidget);
      expect(plusOf('Bauernbrot'), findsOneWidget);
      expect(plusOf('Vergro'), findsOneWidget);
      expect(plusOf('Lidl'), findsNothing);
    });
  }

  final withoutPlus = <String, ProductSearchHubRouteArgs>{
    'Beleg': beleg('HAFERFL ZART'),
    'Kombinieren': ways['Kombinieren']!,
  };
  for (final entry in withoutPlus.entries) {
    searchTest('K28: ${entry.key} has no plus on any row', (tester) async {
      await openSearch(
        tester,
        entry.value,
        vorrat: [vorratFood('Bauernbrot', left: 320)],
        hits: [hit('Brot', brand: 'Vergro', nutrition: label(kcal: 52))],
      );
      await typeSearch(tester, 'Brot');
      expect(rowOf('Vergro'), findsOneWidget, reason: 'the hit shows');
      expect(find.bySemanticsLabel(RegExp('dazunehmen')), findsNothing);
    });
  }

  searchTest('K28: Rezept has no plus', (tester) async {
    await openSearch(
      tester,
      rezept('250 g Haferflocken'),
      hits: [hit('Haferflocken', brand: 'Vergro', nutrition: label(kcal: 372))],
    );
    expect(find.bySemanticsLabel(RegExp('dazunehmen')), findsNothing);
  });

  for (final way in ['Essen', 'Vorrat']) {
    searchTest('K29: a tap on a row outside its plus opens a page ($way)', (
      tester,
    ) async {
      final routes = PushedRoutes();
      await openSearch(
        tester,
        ways[way]!,
        hits: [hit('Brot', brand: 'Vergro', nutrition: _complete)],
        routes: routes,
      );
      await typeSearch(tester, 'Brot');
      expect(rowOf('Vergro'), findsOneWidget);
      final before = routes.pushed.length;

      await tester.tap(
        find.descendant(of: rowOf('Vergro'), matching: find.text('Vergro')),
      );
      await tester.pump(const Duration(milliseconds: 500));

      expect(routes.pushed.length, greaterThan(before));
      expect(find.bySemanticsLabel(RegExp('Liste öffnen')), findsNothing);
      tester.takeException();
    });
  }
}
