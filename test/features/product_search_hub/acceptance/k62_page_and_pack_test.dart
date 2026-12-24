// K62 (S92) with K54, K33: the page of a food starts with the typed amount and
// saves it; a food without a package takes the typed amount as what is
// added, but never as a package size.
import 'package:flutter/widgets.dart' show EditableText, Key, Text;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_collection_bar.dart';

import '../support/fake_product_search_sources.dart';
import 'a2_support.dart';
import 'collect_scenario.dart';
import 'generic_scenario.dart';
import 'k62_a1_support.dart';
import 'r3_rows_helpers.dart';
import 'search_hub_scenario.dart';

const _amountKey = Key('eat_page_amount_field');
const _eatConfirmKey = Key('inventory_item_amount_dialog_confirm_button');
const _stockConfirmKey = Key('inventory_stock_add_confirm');

String _amount(WidgetTester tester) => tester
    .widget<EditableText>(
      find.descendant(
        of: find.byKey(_amountKey),
        matching: find.byType(EditableText),
      ),
    )
    .controller
    .text;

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

FakeOffProductSearchRepository _skyr({String? size = '500 g'}) =>
    FakeOffProductSearchRepository(
      results: [
        foodHit(
          'Skyr',
          brand: 'Milbona',
          size: size,
          serving: 150,
          nutrition: fullLabel(63),
        ),
      ],
    );

Future<void> _tapRow(WidgetTester tester, String name) async {
  await tester.tap(
    find
        .descendant(of: rowWith(name), matching: find.textContaining(name))
        .first,
  );
  await settle(tester);
}

void main() {
  group('Essen: the page starts with the typed amount', () {
    searchTest('K62: a brand hit with a package size: the page starts with '
        '200', (tester) async {
      await openCollecting(tester, essen, off: _skyr());
      await typeSearch(tester, 'skyr 200 g');
      await _tapRow(tester, 'Milbona');

      expect(_amount(tester), '200');
    });

    searchTest('K62: a brand hit without a package size: the page starts '
        'with 200 and saves 200 g', (tester) async {
      final app = await openCollecting(tester, essen, off: _skyr(size: null));
      await typeSearch(tester, 'skyr 200 g');
      await _tapRow(tester, 'Milbona');

      expect(_amount(tester), '200');
      await tester.tap(find.byKey(_eatConfirmKey));
      await settle(tester);
      expect(app.diary.entries.single.consumedAmount, 200);
    });

    searchTest('K62: an own pack: the page starts with 200', (tester) async {
      await openCollecting(
        tester,
        essen,
        off: await serverWith(),
        vorrat: [vorratFood('Skyr')],
      );
      await typeSearch(tester, 'skyr 200 g');
      await _tapRow(tester, 'Skyr');

      expect(_amount(tester), '200');
    });

    searchTest('K62: while collecting, a tap on an own pack starts the page '
        'with 200', (tester) async {
      await openCollecting(
        tester,
        essen,
        off: await serverWith(eaten: [serverApfel]),
        vorrat: [vorratFood('Skyr')],
      );
      await typeSearch(tester, 'apfel');
      await collect(tester, 'Apfel');
      await typeSearch(tester, 'skyr 200 g');
      await _tapRow(tester, 'Skyr');

      expect(_amount(tester), '200');
    });

    searchTest('K62: while collecting, a tap on a brand hit starts the page '
        'with 200', (tester) async {
      final off = await serverWith(eaten: [serverApfel], hits: _skyr().results);
      await openCollecting(tester, essen, off: off);
      await typeSearch(tester, 'apfel');
      await collect(tester, 'Apfel');
      await typeSearch(tester, 'skyr 200 g');
      await _tapRow(tester, 'Milbona');

      expect(_amount(tester), '200');
    });

    for (final grams in [200, 80]) {
      searchTest('K62: while collecting, a brand hit without a size: the '
          'plus and a tap on the row both enter $grams g', (tester) async {
        final off = await serverWith(
          eaten: [serverApfel],
          hits: _skyr(size: null).results,
        );
        final app = await openCollecting(tester, essen, off: off);
        await typeSearch(tester, 'apfel');
        await collect(tester, 'Apfel');
        await typeSearch(tester, 'skyr $grams g');
        await _tapRow(tester, 'Milbona');
        await tester.tap(find.byKey(_eatConfirmKey));
        await settle(tester);
        await tester.tap(find.textContaining('Ins Tagebuch'));
        await settle(tester);

        expect(app.diary.entries, hasLength(2));
        expect(app.diary.entries.map((e) => e.consumedAmount), contains(grams));
      });
    }
  });

  group('Vorrat: a brand hit without a package size', () {
    searchTest('K62: the row says 200 g (the line says "je 100 g/ml") '
        'and the plus takes 200 g', (tester) async {
      await openCollecting(tester, ways['Vorrat']!, off: _skyr(size: null));
      await typeSearch(tester, 'skyr 200 g');

      expectLines(tester, brand: 'je 100 g/ml');
      expect(kcalOf(tester, rowWith('Milbona')), '63 kcal');
      expect(
        endOf(tester, rowWith('Milbona'), ['Skyr', 'Milbona']),
        '200 g',
        reason:
            'the right end says what the plus takes (K50, Review '
            '2026-12-24); the values stay per 100',
      );
      await collect(tester, 'Milbona');
      expect(
        _inBarExactly('200 g'),
        findsOneWidget,
        reason: 'the bar: the amount below the name (K24)',
      );
    });

    searchTest('K62: a tap on the row shows 200 g and saves 200 g', (
      tester,
    ) async {
      final app = await openCollecting(
        tester,
        ways['Vorrat']!,
        off: _skyr(size: null),
      );
      await typeSearch(tester, 'skyr 200 g');
      await _tapRow(tester, 'Milbona');

      expect(find.textContaining('200 g'), findsWidgets, reason: 'the page');
      await tester.tap(find.byKey(_stockConfirmKey));
      await settle(tester);
      expect(app.vorrat.items.single.currentAmount, 200);
    });

    searchTest('K62/K54: "Bearbeiten" on the Vorrat page does not take the '
        '200 g as a package size', (tester) async {
      await openCollecting(tester, ways['Vorrat']!, off: _skyr(size: null));
      await typeSearch(tester, 'skyr 200 g');
      await _tapRow(tester, 'Milbona');
      expect(find.textContaining('200 g'), findsWidgets, reason: 'the page');

      await tester.tap(find.text('Bearbeiten'));
      await settle(tester);

      final weight = find.byKey(
        const Key('receipt_review_manual_weight_field'),
      );
      expect(weight, findsOneWidget, reason: 'the editor is open');
      expect(
        tester
            .widget<EditableText>(
              find.descendant(of: weight, matching: find.byType(EditableText)),
            )
            .controller
            .text,
        isNot(contains('200')),
        reason: 'the typed amount is not a package size',
      );
    });
  });
}
