// K63 (Fund F8): F, KH and E stand apart, also behind the widest values and
// beside "3 Stück da" or "12 Stück da", on the user's 384 dp phone at text
// size 1.0. Measured with the app fonts, because the test font is wider than
// the real one.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../support/fake_search_vorrat.dart';
import 'r3_rows_helpers.dart';
import 'search_hub_scenario.dart';

void main() {
  setUpAll(loadAppFonts);

  for (final left in [3, 12]) {
    searchTest('K63: at least 8 dp stand between F, KH and E, on one line with '
        '"$left Stück da"', (tester) async {
      await openSearch(
        tester,
        ways['Essen']!,
        width: 384,
        theme: AppTheme.light(),
        vorrat: [
          vorratFood(
            'Apfel',
            left: left,
            unit: InventoryAmountUnit.piece,
            nutrition: label(kcal: 888, fat: 88.8, carbs: 88.8, protein: 88.8),
          ),
        ],
      );
      await typeSearch(tester, 'Apfel');

      final own = rowWith('Apfel');
      Rect placeOf(String text) => tester.getRect(
        find.descendant(of: own, matching: find.textContaining(text)),
      );
      final fat = placeOf('F 88,8');
      final carbs = placeOf('KH 88,8');
      final protein = placeOf('E 88,8');
      final stock = placeOf('$left Stück da');

      expect(carbs.left - fat.right, greaterThanOrEqualTo(8 - 0.01));
      expect(protein.left - carbs.right, greaterThanOrEqualTo(8 - 0.01));
      expect(carbs.top, fat.top, reason: 'one line');
      expect(protein.top, fat.top, reason: 'one line');
      expect(stock.center.dy, closeTo(fat.center.dy, 2), reason: 'beside them');
    });
  }
}
