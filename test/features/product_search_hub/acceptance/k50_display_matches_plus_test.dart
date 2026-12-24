// K50, K23, K33: what the right end of a row's second line says is what the
// plus takes. For the rows of the K50 table, in Essen and Vorrat, the plus is
// tapped and the collection names exactly that amount (the rule of the display
// stands beside the rule of the plus in the code and must not drift apart).
import 'package:flutter/widgets.dart' show EditableText, Key, Text;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_collection_bar.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../support/fake_search_vorrat.dart';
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

/// The text in the collection bar that names exactly [amount] ("200 g" or
/// "Skyr, 200 g"); after the plus the search is empty, so only the bar says it.
Finder _inBarExactly(String amount) => find.descendant(
  of: find.byType(ProductSearchCollectionBar),
  matching: find.byWidgetPredicate(
    (widget) =>
        widget is Text &&
        ((widget.data ?? '') == amount ||
            (widget.data ?? '').endsWith(', $amount')),
    description: 'a bar text that names exactly $amount',
  ),
);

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

  group(
    'K50 (Review 2026-12-24): a brand hit "Skyr", 500 g, in the Vorrat',
    () {
      searchTest('K50: without a barcode the right end says nothing and the '
          'plus opens the form', (tester) async {
        await openCollecting(
          tester,
          ways['Vorrat']!,
          width: 384,
          hits: [
            foodHit(
              'Skyr',
              brand: 'Milbona',
              size: '500 g',
              code: '',
              nutrition: fullLabel(63),
            ),
          ],
        );
        await typeSearch(tester, 'Skyr');

        expect(
          endOf(tester, rowWith('Milbona'), ['Skyr', 'Milbona']),
          '',
          reason: 'the plus takes no amount, so none stands there',
        );
        await collect(tester, 'Milbona');

        expect(
          find.byKey(const Key('receipt_review_manual_weight_field')),
          findsOneWidget,
          reason: 'the plus opens the form',
        );
        expect(barOf(1), findsNothing, reason: 'nothing is collected');
      });

      searchTest('K50: with a barcode the right end says "500 g" and the plus '
          'takes 1 Packung, 500 g', (tester) async {
        await openCollecting(
          tester,
          ways['Vorrat']!,
          width: 384,
          hits: [
            foodHit(
              'Skyr',
              brand: 'Milbona',
              size: '500 g',
              code: '4000000000001',
              nutrition: fullLabel(63),
            ),
          ],
        );
        await typeSearch(tester, 'Skyr');

        expect(endOf(tester, rowWith('Milbona'), ['Skyr', 'Milbona']), '500 g');
        await collect(tester, 'Milbona');
        expect(find.text('1 Packung, 500 g'), findsOneWidget);
      });

      for (final way in ['Beleg', 'Kombinieren', 'Produkt ersetzen']) {
        searchTest('K50: $way, the same hit without a barcode still says '
            '"500 g"', (tester) async {
          final args = switch (way) {
            'Beleg' => beleg('SKYR'),
            'Kombinieren' => ways['Kombinieren']!,
            _ => ProductSearchHubRouteArgs.selection(
              replacesProduct: true,
              item: InventoryItem.create(
                id: 'ersetzen',
                name: 'Etwas',
                entryDate: DateTime.utc(2026, 12, 20),
                storeName: 'Aldi',
                quantity: 1,
              ),
            ),
          };
          await openSearch(
            tester,
            args,
            width: 384,
            hits: [
              foodHit(
                'Skyr',
                brand: 'Milbona',
                size: '500 g',
                code: '',
                nutrition: fullLabel(63),
              ),
            ],
          );
          await typeSearch(tester, 'Skyr');

          expect(
            endOf(tester, rowWith('Milbona'), ['Skyr', 'Milbona']),
            '500 g',
          );
        });
      }
    },
  );

  searchTest('K50, K62: Vorrat, "skyr 200 g", an own pack "Skyr" without a '
      'package size: "200 g", the plus takes 200 g without a question, the '
      'kcal stay per 100 g', (tester) async {
    await openCollecting(
      tester,
      ways['Vorrat']!,
      width: 384,
      vorrat: [vorratFood('Skyr', left: 300, initial: 300)],
    );
    await typeSearch(tester, 'skyr 200 g');

    final row = rowWith('Skyr');
    expect(endOf(tester, row, ['Skyr', ' da']), '200 g');
    expect(kcalOf(tester, row), '60 kcal', reason: 'per 100 g, not for 200 g');
    await collect(tester, 'Skyr');

    expect(
      find.textContaining('Wie viel'),
      findsNothing,
      reason: 'no question',
    );
    expect(barOf(1), findsWidgets, reason: 'collected at once');
    expect(
      _inBarExactly('200 g'),
      findsOneWidget,
      reason: 'the bar names exactly 200 g',
    );
    expect(find.textContaining('Packung'), findsNothing, reason: 'no new pack');
  });

  searchTest(
    'K50, K62: Vorrat, "skyr 200 g", a brand hit without a barcode and '
    'without a size: nothing at the right end, the plus opens the form',
    (tester) async {
      await openCollecting(
        tester,
        ways['Vorrat']!,
        width: 384,
        hits: [
          foodHit('Skyr', brand: 'Milbona', code: '', nutrition: fullLabel(63)),
        ],
      );
      await typeSearch(tester, 'skyr 200 g');

      expect(endOf(tester, rowWith('Milbona'), ['Skyr', 'Milbona']), '');
      await collect(tester, 'Milbona');

      expect(
        find.byKey(const Key('receipt_review_manual_weight_field')),
        findsOneWidget,
        reason: 'the plus opens the form',
      );
      expect(barOf(1), findsNothing, reason: 'nothing is collected');
    },
  );

  group('K50, K62 (Review 2026-12-24): Vorrat, "olivenöl 500 ml", two brand '
      'hits per 100 ml', () {
    Future<void> open(WidgetTester tester) async {
      await openCollecting(
        tester,
        ways['Vorrat']!,
        width: 384,
        hits: [
          foodHit(
            'Olivenöl',
            brand: 'Bertolli',
            per100Ml: true,
            nutrition: label(kcal: 828, fat: 92, carbs: 0, protein: 0),
          ),
          foodHit(
            'Olivenöl',
            brand: 'Filippo',
            size: '750 ml',
            per100Ml: true,
            nutrition: label(kcal: 828, fat: 92, carbs: 0, protein: 0),
          ),
        ],
      );
      await typeSearch(tester, 'olivenöl 500 ml');
    }

    searchTest('K50: the one without a size says "500 ml", the plus takes '
        '500 ml without a question', (tester) async {
      await open(tester);

      expect(
        endOf(tester, rowWith('Bertolli'), ['Olivenöl', 'Bertolli']),
        '500 ml',
      );
      await collect(tester, 'Bertolli');

      expect(find.textContaining('Wie viel'), findsNothing);
      expect(barOf(1), findsWidgets);
      expect(
        _inBarExactly('500 ml'),
        findsOneWidget,
        reason: 'the bar names exactly 500 ml',
      );
    });

    searchTest('K50: the one of 750 ml says "750 ml", the plus takes '
        '1 Packung, 750 ml', (tester) async {
      await open(tester);

      expect(
        endOf(tester, rowWith('Filippo'), ['Olivenöl', 'Filippo']),
        '750 ml',
      );
      await collect(tester, 'Filippo');

      expect(find.text('1 Packung, 750 ml'), findsOneWidget);
    });
  });

  searchTest('K62, K23: Essen, "200 g brötchen", an own pack in pieces without '
      'a piece weight: the page the plus opens starts as without a typed '
      'amount', (tester) async {
    Future<List<String>> pageStart(String typed) async {
      await openCollecting(
        tester,
        essen,
        width: 384,
        vorrat: [
          vorratFood(
            'Brötchen',
            left: 4,
            unit: InventoryAmountUnit.piece,
            nutrition: label(kcal: 270, fat: 2, carbs: 52, protein: 9),
          ),
        ],
      );
      await typeSearch(tester, typed);
      await tester.tap(plusOf('Brötchen'));
      await settle(tester);
      expect(
        find.byKey(const Key('eat_page_amount_field')),
        findsOneWidget,
        reason: 'the plus opens the page of the food',
      );
      return [
        for (final field in tester.widgetList<EditableText>(
          find.byType(EditableText),
        ))
          field.controller.text,
      ];
    }

    final plain = await pageStart('Brötchen');
    final typed = await pageStart('200 g brötchen');

    expect(typed, plain, reason: 'the same start as without "200 g"');
  });
}
