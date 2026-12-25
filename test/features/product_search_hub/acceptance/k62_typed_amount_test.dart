// K62 (S92, Fund F26): an amount with g, kg, ml or l before or after the
// name is not searched: only the name is. The plus and the page start with
// that amount, and the row shows it. In Beleg and Kombinieren the whole text
// is searched.
import 'package:flutter/widgets.dart' show EditableText;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/utils/no_break_space.dart';
import 'package:yamt/features/inventory/domain/generic_food_item.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_collection_bar.dart';

import '../../inventory/acceptance/eat_dock_handles.dart';
import '../support/fake_product_search_sources.dart';
import 'a2_support.dart';
import 'collect_scenario.dart';
import 'generic_pick_scenario.dart';
import 'generic_scenario.dart';
import 'k62_a1_support.dart';
import 'r3_rows_helpers.dart';
import 'search_hub_scenario.dart';

Iterable<String> _asked(FakeOffProductSearchRepository off) =>
    off.searchedQueries.map((query) => query.toLowerCase().trim());

void _expectSearchedFor(FakeOffProductSearchRepository off, String word) {
  expect(_asked(off), contains(word), reason: 'the search asks for "$word"');
  for (final query in _asked(off)) {
    expect(
      query,
      isNot(matches(RegExp(r'\d+ ?(g|kg|ml|l)\b'))),
      reason: 'no amount in a question to the server: "$query"',
    );
  }
}

void main() {
  // (way, typed, searched word, bar text, line above the card, kcal)
  final rows = <(String, String, String, String, String, String)>[
    ('Essen', '200g apfel', 'apfel', 'Apfel, 200 g', 'für 200 g', '116'),
    ('Essen', 'apfel 200 g', 'apfel', 'Apfel, 200 g', 'für 200 g', '116'),
    ('Essen', '200G apfel', 'apfel', 'Apfel, 200 g', 'für 200 g', '116'),
    // The unit does not fit: the plus takes the usual amount, the row stays
    // per 100.
    ('Essen', 'apfel 200 ml', 'apfel', 'Apfel, 90 g', 'je 100 g/ml', '58'),
  ];
  for (final (way, typed, word, bar, line, kcal) in rows) {
    searchTest('K62: $way, "$typed": searched "$word", the plus takes '
        '"$bar", the line says "$line"', (tester) async {
      final off = await serverWith(eaten: [fixtureApfel], raw: [fixtureApfel]);
      await openCollecting(tester, ways[way]!, off: off);
      await typeSearch(tester, typed);

      _expectSearchedFor(off, word);
      expect(rowOf('Apfel'), findsOneWidget, reason: 'the row Apfel');
      expectLines(tester, card: line);
      expect(kcalOf(tester, rowOf('Apfel')), '$kcal kcal', reason: 'the bar');
      expect(
        endOf(tester, rowOf('Apfel'), ['Apfel']),
        bar.split(', ').last,
        reason: 'the right end of the second line: what the plus takes (K50)',
      );
      await collect(tester, 'Apfel');
      expect(find.text(barTextOf(bar)), findsOneWidget, reason: 'the bar');
    });
  }

  searchTest('K62: Essen, "milch 400ml": searched "milch", the plus takes '
      '400 ml, the line says "für 400 ml"', (tester) async {
    final off = await serverWith(eaten: [fixtureMilch]);
    await openCollecting(tester, essen, off: off);
    await typeSearch(tester, 'milch 400ml');

    _expectSearchedFor(off, 'milch');
    expectLines(tester, card: 'für 400 ml');
    expect(kcalOf(tester, rowOf('Milch')), '248 kcal');
    expect(endOf(tester, rowOf('Milch'), ['Milch']), '400 ml');
    await collect(tester, 'Milch');
    expect(inBar('400 ml'), findsOneWidget, reason: 'the bar');
  });

  searchTest('K62: Essen, "milch 1,5 l": searched "milch", the plus takes '
      '1500 ml, the line says "für 1500 ml"', (tester) async {
    final off = await serverWith(eaten: [fixtureMilch]);
    await openCollecting(tester, essen, off: off);
    await typeSearch(tester, 'milch 1,5 l');

    _expectSearchedFor(off, 'milch');
    expectLines(tester, card: 'für 1500 ml');
    expect(kcalOf(tester, rowOf('Milch')), '930 kcal');
    expect(endOf(tester, rowOf('Milch'), ['Milch']), '1500 ml');
    await collect(tester, 'Milch');
    expect(inBar('1500 ml'), findsOneWidget, reason: 'the bar');
  });

  for (final typed in ['2 eier', 'milch 3,5 %']) {
    searchTest('K62: Essen, "$typed": a number without a unit and a '
        'percentage stay in the search word', (tester) async {
      final off = await serverWith(eaten: [serverMilch]);
      await openCollecting(tester, essen, off: off);
      await typeSearch(tester, typed);
      expect(_asked(off), contains(typed), reason: 'the whole text');
    });
  }

  searchTest('K62: Essen, "skyr 200 g" and an own pack Skyr with 100 g left: '
      'searched "skyr", the plus takes 100 g, the row says "100 g da" in '
      'line 1 and "100 g" in line 2, as the plus takes it (P1)', (
    tester,
  ) async {
    final off = await serverWith();
    await openCollecting(
      tester,
      essen,
      off: off,
      vorrat: [vorratFood('Skyr', left: 100, initial: 500)],
    );
    await typeSearch(tester, 'skyr 200 g');

    _expectSearchedFor(off, 'skyr');
    expect(stockOf(tester, rowWith('Skyr'), ['Skyr']), '100 g da');
    expect(endOf(tester, rowWith('Skyr'), ['Skyr']), '100 g');
    expectLines(tester, card: 'für 200 g');
    expect(kcalOf(tester, rowWith('Skyr')), '120 kcal');
    await collect(tester, 'Skyr');
    expect(
      find.text(barText('Skyr', '100 g')),
      findsOneWidget,
      reason: 'at most what is left: what the row said',
    );
  });

  searchTest('K62: Essen, "200g apfel" and the own pack Apfel with 1 Stück '
      'left at 125 g: the row says "1 Stück" and the plus takes 1 Stück, '
      '125 g, not 200 g (P1)', (tester) async {
    final off = await serverWith(eaten: [fixtureApfel], raw: [fixtureApfel]);
    await openCollecting(
      tester,
      essen,
      off: off,
      vorrat: [
        await stockedGeneric(
          fixtureApfel,
          name: 'Apfel',
          amount: const GenericFoodPieces(1, 125),
        ),
      ],
    );
    await typeSearch(tester, '200g apfel');

    expect(stockOf(tester, rowOf('Apfel'), ['Apfel']), '1 Stück da');
    expect(endOf(tester, rowOf('Apfel'), ['Apfel']), '1 Stück');
    expect(kcalOf(tester, rowOf('Apfel')), '116 kcal');
    expectLines(tester, card: 'für 200 g');
    await collect(tester, 'Apfel');

    final bar = find.descendant(
      of: find.byType(ProductSearchCollectionBar),
      matching: find.textContaining(keepTogether('1 Stück')),
    );
    expect(bar, findsWidgets, reason: 'the bar names what the row said');
    expect(
      find.descendant(
        of: find.byType(ProductSearchCollectionBar),
        matching: find.textContaining('200 g'),
      ),
      findsNothing,
      reason: 'the plus took no 200 g',
    );
  });

  searchTest('K62: Vorrat, "mehl 1kg": the plus takes Mehl, 1000 g without '
      'the sheet', (tester) async {
    final off = await serverWith(raw: [fixtureMehl]);
    final app = await openCollecting(tester, ways['Vorrat']!, off: off);
    await typeSearch(tester, 'mehl 1kg');

    _expectSearchedFor(off, 'mehl');
    expectLines(tester, card: 'für 1 kg');
    expect(rowText(tester, rowOf('Mehl')), contains('3.480 kcal'));
    expect(
      endOf(tester, rowOf('Mehl'), ['Mehl']),
      '1 kg',
      reason: 'the typed amount at the right end of line 2 (K50)',
    );
    await tester.tap(plusOf('Mehl'));
    await settle(tester);
    expect(find.text('Wie viel Mehl?'), findsNothing, reason: 'no question');
    await tester.tap(find.text('In den Vorrat'));
    await settle(tester);
    expect(app.vorrat.items.single.currentAmount, 1000);
  });

  searchTest('K62: Vorrat, "apfel 500 g": the plus takes Apfel, 500 g '
      'without a question, the line says "für 500 g"', (tester) async {
    final off = await serverWith(raw: [fixtureApfel]);
    final app = await openCollecting(tester, ways['Vorrat']!, off: off);
    await typeSearch(tester, 'apfel 500 g');

    _expectSearchedFor(off, 'apfel');
    expectLines(tester, card: 'für 500 g');
    expect(rowText(tester, rowOf('Apfel')), contains('290 kcal'));
    expect(
      endOf(tester, rowOf('Apfel'), ['Apfel']),
      '500 g',
      reason: 'the typed amount at the right end of line 2 (K50)',
    );
    await collect(tester, 'Apfel');
    expect(
      textWithAnySpace('1 Stück, 125 g'),
      findsNothing,
      reason: 'not a piece',
    );
    await tester.tap(find.text('In den Vorrat'));
    await settle(tester);
    expect(app.vorrat.items.single.currentAmount, 500);
  });

  searchTest('K62: Vorrat, "skyr 200 g" and a brand hit with a pack of 500 g: '
      'the plus takes 1 Packung, 500 g, the line says "je 100 g/ml"', (
    tester,
  ) async {
    final off = FakeOffProductSearchRepository(
      results: [
        foodHit(
          'Skyr',
          brand: 'Milbona',
          size: '500 g',
          serving: 150,
          nutrition: fullLabel(63),
        ),
      ],
    );
    await openCollecting(tester, ways['Vorrat']!, off: off);
    await typeSearch(tester, 'skyr 200 g');

    _expectSearchedFor(off, 'skyr');
    expectLines(tester, brand: 'je 100 g/ml');
    expect(rowText(tester, rowWith('Milbona')), contains('63 kcal'));
    // Zeile K2: no size behind the name; the pack size ends line 2 (K50).
    expectTitle(tester, rowWith('Milbona'), [
      'Skyr',
      'Milbona',
    ], exact: 'Milbona');
    expect(endOf(tester, rowWith('Milbona'), ['Skyr', 'Milbona']), '500 g');
    await collect(tester, 'Milbona');
    expect(textWithAnySpace('1 Packung, 500 g'), findsOneWidget);
  });

  searchTest('K62: Essen, "200g apfel": the field keeps the text as typed, '
      'and a tap on the row starts the page with 200 g', (tester) async {
    final off = await serverWith(eaten: [serverApfel]);
    await openCollecting(tester, essen, off: off);
    await typeSearch(tester, '200g apfel');
    final field = tester.widget<EditableText>(
      find.descendant(
        of: find.byKey(searchFieldKey),
        matching: find.byType(EditableText),
      ),
    );
    expect(field.controller.text, '200g apfel');

    await tester.tap(
      find.descendant(of: rowOf('Apfel'), matching: find.text('Apfel')).first,
    );
    await settle(tester);
    final amount = find.byKey(eatDockNumberKey);
    expect(amount, findsOneWidget, reason: 'the page of the food');
    expect(
      tester
          .widget<EditableText>(
            find.descendant(of: amount, matching: find.byType(EditableText)),
          )
          .controller
          .text,
      '200',
    );
  });

  for (final way in ['Beleg', 'Kombinieren']) {
    searchTest('K62: $way, "200g apfel": the whole text is searched, as '
        'today', (tester) async {
      final off = await serverWith(eaten: [serverApfel], raw: [serverApfel]);
      await openCollecting(
        tester,
        way == 'Beleg' ? beleg('HAFERFL ZART 500G') : ways[way]!,
        off: off,
      );
      await typeSearch(tester, '200g apfel');
      expect(_asked(off), contains('200g apfel'));
    });
  }

  searchTest('K62: a receipt line "HAFERFL ZART 500G" is searched whole in '
      'Beleg', (tester) async {
    final off = await serverWith();
    await openCollecting(tester, beleg('HAFERFL ZART 500G'), off: off);
    await tester.pump(const Duration(seconds: 1));
    expect(
      _asked(off).where((query) => query.contains('500g')),
      isNotEmpty,
      reason: 'the amount stays in the receipt line',
    );
  });
}
