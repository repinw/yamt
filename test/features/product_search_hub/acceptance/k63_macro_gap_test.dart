// K63 (Fund F8, changed 2026-12-24 for the row of Zeile K2): F, KH and E stand
// apart, also behind the widest values, and the three stand on one line
// beside the amount at the right end of the second line, on 360 and 384 dp at
// text size 1.0. The stock text stands in the first line now (K50). Measured
// with the app fonts, because the test font is wider than the real one.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../support/fake_search_vorrat.dart';
import 'k85_support.dart';
import 'r3_rows_helpers.dart';
import 'search_hub_scenario.dart';

void main() {
  setUpAll(loadAppFonts);

  for (final width in [360.0, 384.0]) {
    for (final (way, name, stock, size) in [
      ('Essen', 'Apfel', '12 Stück da', null),
      ('Vorrat', 'Eier', null, '10 Stück'),
    ]) {
      searchTest('K63: ${width.round()} dp, $way, "$name": at least 8 dp '
          'between F, KH and E, one line beside the amount', (tester) async {
        final widest = label(kcal: 888, fat: 88.8, carbs: 88.8, protein: 88.8);
        await openSearch(
          tester,
          ways[way]!,
          width: width,
          theme: AppTheme.light(),
          vorrat: [
            if (stock != null)
              vorratFood(
                name,
                left: 12,
                unit: InventoryAmountUnit.piece,
                nutrition: widest,
              ),
          ],
          hits: [
            if (size != null)
              hit(name, brand: 'Hof', size: size, nutrition: widest),
          ],
        );
        await typeSearch(tester, name);

        final row = rowWith(stock != null ? name : 'Hof');
        final m = macros(tester, row, ('88,8', '88,8', '88,8'));
        expect(m.kh.left - m.f.right, greaterThanOrEqualTo(8 - 0.01));
        expect(m.e.left - m.kh.right, greaterThanOrEqualTo(8 - 0.01));
        expect(m.kh.top, m.f.top, reason: 'one line');
        expect(m.e.top, m.f.top, reason: 'one line');
        final amount = amountIn(tester, row);
        if (size == null) {
          // K50: a pack in pieces without a piece weight: the plus opens its
          // page, so nothing stands at the right end of line 2.
          expect(amount, isNull, reason: 'no amount at the right end');
        } else {
          expect(amount, isNotNull, reason: 'the amount stands beside them');
          expect(amount!.rect.left - m.e.right, greaterThanOrEqualTo(4 - 0.01));
          expect(amount.rect.center.dy, closeTo(m.f.center.dy, 2));
          expect(amount.text, size);
        }
        if (stock != null) {
          final text = tester.getRect(
            find.descendant(of: row, matching: find.text(stock)),
          );
          expect(text.bottom, lessThanOrEqualTo(m.f.top + 1), reason: 'line 1');
        }
        expectRowWhole(tester, row, width);
      });
    }
  }
}
