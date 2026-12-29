// K57 (A1, Fund G, round 4 KORREKTUR "Große Zahlen müssen in die Spalten
// passen"): with a typed amount the values can be wider than "88,8" ("KH
// 234" for "2 kg apfel"). Each column is as wide as its widest value among
// the rows of its group, so F stands under F, KH under KH and E under E in
// the card and, separately, in the group below it (the card has its own
// inset, so the two groups are not compared with each other); the values and
// the kcal show whole and nothing overflows, on 360 and 384 dp at text size
// 1.0. Measured with the app fonts.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../support/fake_search_vorrat.dart';
import 'collect_scenario.dart';
import 'generic_scenario.dart';
import 'k62_a1_support.dart';
import 'k85_support.dart';
import 'r3_rows_helpers.dart';
import 'search_hub_scenario.dart';

void main() {
  setUpAll(loadAppFonts);

  for (final width in [360.0, 384.0]) {
    searchTest('K57 (A1): "2 kg apfel" on ${width.round()} dp: the generic '
        'Apfel and the brand Vergro show 1.160 and 1.040 kcal, KH 234 and '
        '224 whole, and the columns line up', (tester) async {
      final off = await serverWith(
        eaten: [fixtureApfel],
        hits: [
          foodHit(
            'Apfel',
            brand: 'Vergro',
            nutrition: label(kcal: 52, fat: 0.5, carbs: 11.2, protein: 0.5),
          ),
          foodHit(
            'Apfel',
            brand: 'Edeka',
            nutrition: label(kcal: 7, fat: 0.1, carbs: 1.2, protein: 0.1),
          ),
        ],
      );
      await openCollecting(
        tester,
        essen,
        off: off,
        width: width,
        theme: AppTheme.light(),
      );
      await typeSearch(tester, '2 kg apfel');

      final apfel = rowOf('Apfel');
      final vergro = rowWith('Vergro');
      expect(rowText(tester, apfel), contains('1.160 kcal'));
      expect(rowText(tester, apfel), contains('KH 234'));
      expect(rowText(tester, vergro), contains('1.040 kcal'));
      expect(rowText(tester, vergro), contains('KH 224'));
      for (final row in [apfel, vergro]) {
        final m = macros(
          tester,
          row,
          row == apfel ? ('10', '234', '8') : ('10', '224', '10'),
        );
        expect(m.kh.top, m.f.top, reason: 'F, KH, E in one line (K57)');
        expect(m.e.top, m.f.top, reason: 'F, KH, E in one line (K57)');
        final bar = barRect(tester, row);
        expect(m.f.center.dy, inInclusiveRange(bar.top, bar.bottom));
      }
      final edeka = rowWith('Edeka');
      for (final letters in ['F', 'KH', 'E']) {
        expect(
          columnX(tester, vergro, letters),
          closeTo(columnX(tester, edeka, letters), 0.5),
          reason: '"$letters" stands under "$letters" in the brand group',
        );
      }
      expect(tester.takeException(), isNull, reason: 'no overflow');
    });

    searchTest('K57 (A1): "2 kg apfel" on ${width.round()} dp: an own pack '
        '"Apfel", "3 Stück da", shows all values and the stock text whole', (
      tester,
    ) async {
      final off = await serverWith(
        hits: [
          foodHit(
            'Apfel',
            brand: 'Vergro',
            nutrition: label(kcal: 52, fat: 0.5, carbs: 11.2, protein: 0.5),
          ),
        ],
      );
      await openCollecting(
        tester,
        essen,
        off: off,
        width: width,
        theme: AppTheme.light(),
        vorrat: [
          vorratFood(
            'Apfel',
            left: 3,
            unit: InventoryAmountUnit.piece,
            nutrition: label(kcal: 58, fat: 0.5, carbs: 11.7, protein: 0.4),
          ),
        ],
      );
      await typeSearch(tester, '2 kg apfel');

      final own = rowOf('Apfel');
      final text = rowText(tester, own);
      for (final part in [
        '1.160 kcal',
        'F 10',
        'KH 234',
        'E 8',
        '3 Stück da',
      ]) {
        expect(text, contains(part), reason: 'whole: $part in "$text"');
      }
      expect(tester.takeException(), isNull, reason: 'no overflow');
      final m = macros(tester, own, ('10', '234', '8'));
      expect(m.kh.top, m.f.top, reason: 'the values on one line');
      expect(m.e.top, m.f.top, reason: 'the values on one line');
      final stock = tester.getRect(find.text('3 Stück da'));
      expect(stock.bottom, lessThanOrEqualTo(m.f.top + 1), reason: 'line 1');
    });
  }
}
