// K18 (D), G15: centilitres read as millilitres, like every other size. Since
// Zeile K2 the size stands at the right end of line 2, "330 ml" (K50).
import 'package:flutter_test/flutter_test.dart';

import 'a2_support.dart';
import 'r3_rows_helpers.dart';
import 'search_hub_scenario.dart';

void main() {
  // size from the source -> what the Vorrat row shows
  final sizes = <String, String>{
    '33 cl': '330 ml',
    '33cl': '330 ml',
    '33 CL': '330 ml',
    '75 cl': '750 ml',
    '37,5 cl': '375 ml',
    '100 cl': '1 l',
    '150 cl': '1500 ml',
    '0,33 l': '330 ml',
  };
  for (final entry in sizes.entries) {
    searchTest('K18 (D): Vorrat, size "${entry.key}" shows "${entry.value}" '
        'at the right end of line 2', (tester) async {
      await openSearch(
        tester,
        ways['Vorrat']!,
        hits: [
          foodHit(
            'Saft',
            brand: 'Vergro',
            size: entry.key,
            nutrition: fullLabel(45),
          ),
        ],
      );
      await typeSearch(tester, 'Saft');
      final row = rowWith('Vergro');
      expect(row, findsOneWidget);
      expectTitle(tester, row, ['Saft', 'Vergro'], exact: 'Vergro');
      expect(endOf(tester, row, ['Saft', 'Vergro']), entry.value);
      expect(
        plainSpaces(rowText(tester, row)),
        isNot(matches(RegExp(r'.*\d ?[cC][lL].*'))),
        reason: 'no "cl" anywhere a size shows',
      );
    });
  }
}
