// K9 (S56, S57): the hints of the recipe search and of "Produkt wechseln".
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';

import 'search_hub_scenario.dart';

void main() {
  searchTest('K9 (S56): the recipe search says "Lebensmittel suchen"', (
    tester,
  ) async {
    await openSearch(tester, rezept('250 g Haferflocken'));
    expect(find.text('Lebensmittel suchen'), findsOneWidget);
    expect(find.textContaining('hast du?'), findsNothing);
  });

  searchTest('K9 (S56): "Mehl" in the recipe search: no "Welche Mehl"', (
    tester,
  ) async {
    await openSearch(tester, rezept('500 g Mehl'));
    expect(find.text('Lebensmittel suchen'), findsOneWidget);
    expect(find.textContaining('Welche'), findsNothing);
  });

  // "Produkt wechseln" hands the search a food of the Vorrat, which has no
  // receipt line (no ocrName); a receipt line (Beleg) has one.
  searchTest('K9 (S57): "Produkt wechseln" for "Haferflocken" asks "Welches '
      'Produkt ist es?"', (tester) async {
    await openSearch(
      tester,
      ProductSearchHubRouteArgs.selection(
        item: vorratFood('Haferflocken'),
      ),
    );
    expect(find.text('Welches Produkt ist es?'), findsOneWidget);
    expect(find.text('Was ist Haferflocken?'), findsNothing);
  });

  searchTest('K9 (S57): Beleg keeps "Was ist HAFERFL ZART?"', (tester) async {
    await openSearch(tester, beleg('HAFERFL ZART'));
    expect(find.text('Was ist HAFERFL ZART?'), findsOneWidget);
  });
}
