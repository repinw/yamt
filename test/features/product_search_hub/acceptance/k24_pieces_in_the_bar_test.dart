// K24 (D), K26 (D), K40 (D), G9: an own pack counted in pieces with a known
// piece weight reads "<n> Stück, <grams>" in the list when a whole number of
// pieces is taken, else grams. The bar names the pieces alone (round 5, B4).
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/utils/no_break_space.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/plain_words_layout.dart';
import 'collect_scenario.dart';
import 'search_hub_scenario.dart';

void main() {
  setUpAll(loadAppFonts);

  // (typed, name, piece weight, left, bar line 1, list row amount)
  final rows = <(String, String, double, int, String, String)>[
    ('Eier', 'Frische Eier', 55, 3, 'Frische Eier, 1 Stück', '1 Stück, 55 g'),
    (
      'eier 110 g',
      'Frische Eier',
      55,
      3,
      'Frische Eier, 2 Stück',
      '2 Stück, 110 g',
    ),
    (
      'eier 200 g',
      'Frische Eier',
      55,
      3,
      'Frische Eier, 3 Stück',
      '3 Stück, 165 g',
    ),
    ('200g apfel', 'Apfel', 125, 3, 'Apfel, 200 g', '200 g'),
  ];
  for (final r in rows) {
    searchTest('K24 (D)/K26 (D): "${r.$1}" in Essen: bar "${r.$5}", '
        'list "${r.$6}"', (tester) async {
      await openCollecting(
        tester,
        essen,
        theme: AppTheme.light(),
        vorrat: [
          vorratFood(
            r.$2,
            left: r.$4,
            unit: InventoryAmountUnit.piece,
            serving: r.$3,
          ),
        ],
      );
      await typeSearch(tester, r.$1);
      await collect(tester, r.$2);
      // The name may be cut beside the button (K24 (D)), the amount never.
      final amount = r.$5.substring(r.$2.length + 2);
      // Grams beside pieces show in the list alone.
      final whole = keepTogether(amount);
      if (amount.endsWith('Stück')) {
        expect(find.textContaining('$whole,'), findsNothing);
      }
      expect(
        find.textContaining(whole),
        findsWidgets,
        reason: 'bar line 1 holds "$amount"',
      );
      expectTextWhole(tester, find.textContaining(whole).first);
      expect(tester.takeException(), isNull);
      await openList(tester, 1);
      expect(find.text(r.$6), findsOneWidget, reason: 'list row amount');
      expect(
        find.bySemanticsLabel('Menge ${r.$2} ändern'),
        findsWidgets,
        reason: 'K40: the label stays',
      );
    });
  }

  searchTest('K24 (D): at text size 2.0 on 360 dp the bar keeps '
      '"1 Stück" whole', (tester) async {
    await openCollecting(
      tester,
      essen,
      theme: AppTheme.light(),
      width: 360,
      textScale: 2,
      vorrat: [
        vorratFood(
          'Frische Eier',
          left: 3,
          unit: InventoryAmountUnit.piece,
          serving: 55,
        ),
      ],
    );
    await typeSearch(tester, 'Eier');
    await collect(tester, 'Frische Eier');
    expectTextWhole(tester, find.textContaining(keepTogether('1 Stück')));
    expect(tester.takeException(), isNull);
  });
}
