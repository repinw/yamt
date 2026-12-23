// K51: for typed words, two brand hits of one name and brand with other values
// and other barcodes are two products: each plus counts and ticks alone, in
// Essen and in the Vorrat. S37 stays: a typed hit whose barcode lies in the
// Vorrat is taken from there.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';

import '../support/fake_search_vorrat.dart';
import 'collect_scenario.dart';
import 'k51_code_support.dart';
import 'r3_rows_helpers.dart';
import 'search_hub_scenario.dart';

const _codeA = '4000000000017';
const _codeB = '4000000000024';

OffProductSearchResult _cola(String code, double kcal) => foodHit(
  'Cola Zero',
  brand: 'Coca',
  code: code,
  serving: 330,
  size: '330 g',
  nutrition: label(kcal: kcal, fat: 0, carbs: 11, protein: 0),
);

final _plus = RegExp(r'dazunehmen$');
final _tick = RegExp(r'ist dabei$');

Finder _plusIn(int row) => find.descendant(
  of: searchRows.at(row),
  matching: find.bySemanticsLabel(_plus),
);
Finder _tickIn(int row) => find.descendant(
  of: searchRows.at(row),
  matching: find.bySemanticsLabel(_tick),
);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  expect(finder, findsOneWidget);
  await tester.tap(finder);
  await settle(tester);
  await typeSearch(tester, 'Cola'); // the field is emptied after a tap (K22)
}

void main() {
  for (final way in ['Essen', 'Vorrat']) {
    searchTest('K51: $way, typed words: two hits "Cola Zero" Coca with '
        'other values and barcodes: each plus counts and ticks alone', (
      tester,
    ) async {
      await openForCode(
        tester,
        ways[way]!,
        wordHits: [_cola(_codeA, 42), _cola(_codeB, 45)],
      );
      await typeSearch(tester, 'Cola');
      expect(searchRows, findsNWidgets(2), reason: 'two products, two rows');

      await _tap(tester, _plusIn(0));
      expect(barOf(1), findsWidgets, reason: 'count 1');
      expect(_tickIn(0), findsOneWidget, reason: 'the first is ticked');
      expect(_tickIn(1), findsNothing, reason: 'the second is not');

      await _tap(tester, _plusIn(1));
      expect(barOf(2), findsWidgets, reason: 'count 2');
      expect(_tickIn(0), findsOneWidget);
      expect(_tickIn(1), findsOneWidget);

      await _tap(tester, _tickIn(0));
      expect(barOf(1), findsWidgets, reason: 'count 1 after one is out');
      expect(_tickIn(0), findsNothing);
      expect(_tickIn(1), findsOneWidget);
    });
  }

  searchTest('K51/S37: typed words: a hit whose barcode lies in the Vorrat '
      'is still taken from there, also beside another hit of the same name', (
    tester,
  ) async {
    final pack = vorratFood(
      'Cola Zero',
      brand: 'Coca',
      left: 1000,
      barcode: _codeA,
      nutrition: label(kcal: 42, fat: 0, carbs: 11, protein: 0),
    );
    final app = await openForCode(
      tester,
      essen,
      wordHits: [_cola(_codeA, 42), _cola(_codeB, 45)],
      stock: [pack],
    );
    await typeSearch(tester, 'Cola');
    await tester.tap(_plusIn(0));
    await settle(tester);
    await tester.tap(find.text('Ins Tagebuch'));
    await settle(tester);

    expect(app.diary.entries, hasLength(1));
    expect(
      app.vorrat.items.single.currentAmount,
      lessThan(1000),
      reason: 'taken from the own pack (S37)',
    );
  });
}
