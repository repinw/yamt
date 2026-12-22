// K17 (S50): a brand that the product name already holds, apart from case, is
// not appended again to the name of a brand hit's row.
import 'package:flutter_test/flutter_test.dart';

import 'search_hub_scenario.dart';

void main() {
  for (final (typed, name, brand, row) in [
    ('Milch', 'Gut & Günstig Milch', 'Gut & Günstig', 'Gut & Günstig Milch'),
    ('Milch', 'Gut & Günstig Milch', 'gut & günstig', 'Gut & Günstig Milch'),
    ('Brot', 'Toastbrot', 'Golden Toast', 'Toastbrot Golden Toast'),
  ]) {
    searchTest('K17 (S50): typed "$typed", product "$name", brand "$brand" '
        'reads "$row"', (tester) async {
      await openSearch(
        tester,
        ways['Essen']!,
        hits: [hit(name, brand: brand, nutrition: fullLabel(60))],
      );
      await typeSearch(tester, typed);

      expect(rowOf(row), findsOneWidget);
      expect(
        find.textContaining(RegExp('$brand\\s*\$', caseSensitive: false)),
        brand == 'Golden Toast' ? findsOneWidget : findsNothing,
        reason: 'the brand is not said twice',
      );
    });
  }
}
