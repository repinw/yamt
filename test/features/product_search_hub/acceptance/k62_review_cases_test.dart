// K62 and K51 (review of 2026-12-23): a typed amount on an own pack counted in
// pieces, exact small amounts, and an own pack whose stored weight is empty.
import 'package:flutter/widgets.dart' show EditableText, Key;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import '../support/fake_product_search_sources.dart';
import '../support/fake_search_vorrat.dart';
import 'collect_scenario.dart';
import 'generic_scenario.dart';
import 'k51_code_support.dart';
import 'k62_a1_support.dart';
import 'r3_rows_helpers.dart';
import 'search_hub_scenario.dart';

const _confirmKey = Key('inventory_item_amount_dialog_confirm_button');

void main() {
  searchTest('K62: "200g apfel" with the own pack Apfel, 3 Stück of 125 g: a '
      'tap on the row opens the page with 200 g of pieces, saving eats 200 g', (
    tester,
  ) async {
    final app = await openCollecting(
      tester,
      essen,
      off: await serverWith(),
      vorrat: [
        vorratFood(
          'Apfel',
          left: 3,
          unit: InventoryAmountUnit.piece,
          serving: 125,
          nutrition: label(kcal: 52, fat: 0.2, carbs: 14, protein: 0.3),
        ),
      ],
    );
    await typeSearch(tester, '200g apfel');
    await tester.tap(
      find
          .descendant(
            of: rowWith('Apfel'),
            matching: find.textContaining('Apfel'),
          )
          .first,
    );
    await settle(tester);

    final amount = find.byKey(const Key('eat_page_amount_field'));
    expect(amount, findsOneWidget, reason: 'the page of the food');
    final shown = tester
        .widget<EditableText>(
          find.descendant(of: amount, matching: find.byType(EditableText)),
        )
        .controller
        .text;
    expect(shown, '125', reason: 'the field holds the weight of one piece');
    expect(find.text('1,6'), findsWidgets, reason: 'the count on the wheel');
    await tester.tap(find.byKey(_confirmKey));
    await settle(tester);

    expect(app.diary.entries, hasLength(1));
    final entry = app.diary.entries.single;
    expect(entry.totalKcal, closeTo(104, 0.001));
    expect(entry.consumedAmount, closeTo(200, 0.000001));
  });

  for (final (typed, word, bar) in [
    ('nüsse 12,5 g', 'nüsse', '12,5 g'),
    ('0,4 g salz', 'salz', '0,4 g'),
  ]) {
    searchTest('K62: "$typed" searches "$word" and the plus takes exactly '
        '$bar', (tester) async {
      final off = FakeOffProductSearchRepository(
        results: [
          foodHit(
            word == 'salz' ? 'Salz' : 'Nüsse',
            brand: 'Bio',
            nutrition: fullLabel(600),
          ),
        ],
      );
      await openCollecting(tester, essen, off: off);
      await typeSearch(tester, typed);

      expect(
        off.searchedQueries.map((query) => query.toLowerCase().trim()),
        contains(word),
      );
      expect(find.text('für $bar'), findsOneWidget, reason: 'the line');
      await collect(tester, 'Bio');
      expect(inBar(bar), findsOneWidget, reason: 'the bar, not the line');
    });
  }

  searchTest('K51/K33: Vorrat, an own pack whose stored weight is an empty '
      'string takes the size of the hit under a searched code', (tester) async {
    final values = label(kcal: 61, fat: 1, carbs: 10, protein: 5);
    final app = await openForCode(
      tester,
      ways['Vorrat']!,
      hits: [
        codeHit('Skyr', brand: 'Milbona', size: '500 g', nutrition: values),
      ],
      stock: [skyrPack(nutrition: values, weight: '')],
    );
    await scanCode(tester);
    await collect(tester, 'Skyr Milbona');

    expect(textWithAnySpace('1 Packung, 500 g'), findsOneWidget);
    expect(
      find.textContaining('Wie viel'),
      findsNothing,
      reason: 'no question',
    );
    await tester.tap(find.text('In den Vorrat'));
    await settle(tester);
    final added = app.vorrat.items.where((item) => item.id != skyrPack().id);
    expect(added.single.initialAmount, 500);
  });
}
