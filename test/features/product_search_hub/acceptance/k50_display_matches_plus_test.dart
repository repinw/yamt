// K50, K23, K33: what the right end of a row's second line says is what the
// plus takes. For the rows of the K50 table, in Essen and Vorrat, the plus is
// tapped and the collection names exactly that amount (the rule of the display
// stands beside the rule of the plus in the code and must not drift apart).
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'a2_support.dart';
import 'collect_scenario.dart';
import 'generic_scenario.dart';
import 'k62_a1_support.dart';
import 'r3_rows_helpers.dart';
import 'search_hub_scenario.dart';

typedef _Case = ({
  String what,
  String way,
  String typed,
  String title,
  String end,
  List<InventoryItem> vorrat,
  List<OffProductSearchResult> hits,
  bool generic,
});

_Case _c(
  String what,
  String way,
  String typed,
  String title,
  String end, {
  List<InventoryItem> vorrat = const [],
  List<OffProductSearchResult> hits = const [],
  bool generic = false,
}) => (
  what: what,
  way: way,
  typed: typed,
  title: title,
  end: end,
  vorrat: vorrat,
  hits: hits,
  generic: generic,
);

final _cases = <_Case>[
  _c('generic "Apfel"', 'Essen', 'Apfel', 'Apfel', '90 g', generic: true),
  _c(
    'brand hit "Booster Exotic", per 100 ml, no serving',
    'Essen',
    'Booster',
    'Exotic',
    '100 ml',
    hits: [
      foodHit(
        'Booster',
        brand: 'Exotic',
        size: '330 ml',
        per100Ml: true,
        nutrition: fullLabel(45),
      ),
    ],
  ),
  _c(
    'brand hit "Birne", Dole, pack 460 g, serving 150 g',
    'Essen',
    'Birne',
    'Dole',
    '150 g',
    hits: [
      foodHit(
        'Birne',
        brand: 'Dole',
        size: '460 g',
        serving: 150,
        nutrition: fullLabel(58),
      ),
    ],
  ),
  _c(
    'own pack "Skyr", serving 150 g, 500 g left',
    'Essen',
    'Skyr',
    'Skyr',
    '150 g',
    vorrat: [vorratFood('Skyr', serving: 150, weight: '500 g')],
  ),
  _c(
    'own pack "Skyr", serving 150 g, 100 g left',
    'Essen',
    'Skyr',
    'Skyr',
    '100 g',
    vorrat: [vorratFood('Skyr', left: 100, initial: 500, serving: 150)],
  ),
  _c(
    'own pack "Reis", no serving, 60 g left',
    'Essen',
    'Reis',
    'Reis',
    '60 g',
    vorrat: [vorratFood('Reis', left: 60, initial: 500)],
  ),
  _c(
    'brand hit "Skyr", pack 500 g',
    'Vorrat',
    'Skyr',
    'Milbona',
    '500 g',
    hits: [
      foodHit(
        'Skyr',
        brand: 'Milbona',
        size: '500 g',
        nutrition: fullLabel(63),
      ),
    ],
  ),
  _c(
    'brand hit "Eier", pack of 10 Stück',
    'Vorrat',
    'Eier',
    'Hof',
    '10 Stück',
    hits: [
      foodHit(
        'Eier',
        brand: 'Hof',
        size: '10 Stück',
        nutrition: fullLabel(154),
      ),
    ],
  ),
  _c(
    'own pack "Milch", pack 1 l, 231 ml left',
    'Vorrat',
    'Milch',
    'Milch',
    '1 l',
    vorrat: [
      vorratFood(
        'Milch',
        left: 231,
        initial: 1000,
        unit: InventoryAmountUnit.milliliter,
        weight: '1 l',
      ),
    ],
  ),
  _c('generic "Apfel"', 'Vorrat', 'Apfel', 'Apfel', '1 Stück', generic: true),
];

void main() {
  setUpAll(loadAppFonts);

  for (final c in _cases) {
    searchTest('K50: ${c.way}, ${c.what}: the right end says "${c.end}" and '
        'the plus takes exactly that', (tester) async {
      await openCollecting(
        tester,
        ways[c.way]!,
        width: 384,
        theme: AppTheme.light(),
        vorrat: c.vorrat,
        hits: c.hits,
        off: c.generic
            ? await serverWith(eaten: [fixtureApfel], raw: [fixtureApfel])
            : null,
      );
      await typeSearch(tester, c.typed);

      final row = rowWith(c.title);
      final end = endOf(tester, row, [c.title, c.typed, ' da']);
      expect(end, c.end, reason: 'the right end of line 2');
      await collect(tester, c.title);

      expect(
        find.textContaining(c.end),
        findsWidgets,
        reason: 'the collection names "${c.end}", what the row said',
      );
    });
  }
}
