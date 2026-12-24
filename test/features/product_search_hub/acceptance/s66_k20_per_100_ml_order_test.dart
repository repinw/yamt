// S66 (K20): below the plain food "Milch" (per 100 ml) a brand hit without
// size whose values are per 100 ml counts as a hit in the unit of the plain
// food. Own file: needs `OffProductSearchResult.per100Ml`.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';

import 'a2_support.dart';
import 'generic_scenario.dart';
import 'search_hub_scenario.dart';

OffProductSearchResult _hit(
  String brand,
  double kcal, {
  required bool per100Ml,
}) => OffProductSearchResult(
  code: 's66-order-$brand',
  name: 'Milch',
  brand: brand,
  score: 1,
  nutrition: fullLabel(kcal),
  per100Ml: per100Ml,
);

void main() {
  searchTest('S66 (K20): "Milch" per 100 ml, 44 kcal: a brand hit without '
      'size per 100 ml stands in group 1 or 2, before one per 100 g', (
    tester,
  ) async {
    final off = await serverWith(
      eaten: [serverMilchFettarm],
      hits: [
        // In a scrambled order of the search.
        _hit('Penny', 45, per100Ml: false), // other unit, close: group 3
        _hit('Fern', 100, per100Ml: true), // own unit, far: group 2
        _hit('Alpro', 46, per100Ml: true), // own unit, close: group 1
      ],
    );
    await openSearch(tester, ways['Essen']!, off: off);
    await typeSearch(tester, 'Milch');

    expect(rowOf('Milch'), findsOneWidget, reason: 'the plain food Milch');
    expect(rowOrder(tester, ['Milch', 'Alpro', 'Fern', 'Penny']), [
      'Milch',
      'Alpro',
      'Fern',
      'Penny',
    ]);
    // The order goes by the basis, though no row shows it (A2, K20, K50).
    expectNoBasisInRows(tester);
  });
}
