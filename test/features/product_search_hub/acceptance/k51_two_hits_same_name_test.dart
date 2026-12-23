// K51 (Fund F25): without an own pack, two hits of one code with other values
// and the same name and brand are two products. Each plus counts and ticks
// alone, both can be on the list, and taking one out leaves the other.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';

import '../support/fake_search_vorrat.dart';
import 'collect_scenario.dart';
import 'k51_code_support.dart';
import 'search_hub_scenario.dart';

OffProductSearchResult _cola(double kcal) => codeHit(
  'Cola Zero',
  brand: 'Coca',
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

Future<CollectApp> _scanned(WidgetTester tester) async {
  final app = await openForCode(tester, essen, hits: [_cola(42), _cola(45)]);
  await scanCode(tester);
  expect(searchRows, findsNWidgets(2), reason: 'two products, two rows');
  return app;
}

Future<void> _tap(WidgetTester tester, Finder finder, String what) async {
  expect(finder, findsOneWidget, reason: what);
  await tester.tap(finder);
  await settle(tester);
  await scanCode(tester); // the field is emptied after a tap (K22)
}

void main() {
  searchTest('K51: the plus of the first row counts and ticks alone', (
    tester,
  ) async {
    await _scanned(tester);

    await _tap(tester, _plusIn(0), 'the plus of the first row');

    expect(barOf(1), findsWidgets, reason: 'count 1');
    expect(_tickIn(0), findsOneWidget, reason: 'the first row is ticked');
    expect(_tickIn(1), findsNothing, reason: 'the second is not');
    expect(_plusIn(1), findsOneWidget, reason: 'the second still has a plus');
  });

  searchTest('K51: then the plus of the second row: count 2, both ticked, '
      'both on the list with their own values', (tester) async {
    final app = await _scanned(tester);
    await _tap(tester, _plusIn(0), 'the plus of the first row');
    await _tap(tester, _plusIn(1), 'the plus of the second row');

    expect(barOf(2), findsWidgets, reason: 'count 2');
    expect(_tickIn(0), findsOneWidget);
    expect(_tickIn(1), findsOneWidget);

    await openList(tester, 2);
    expect(find.bySemanticsLabel('Menge Cola Zero ändern'), findsNWidgets(2));

    await tester.tap(find.textContaining('Ins Tagebuch'));
    await settle(tester);
    expect(app.diary.entries.map((e) => e.per100Kcal).toList()..sort(), [
      42,
      45,
    ], reason: 'each product with its own values');
  });

  searchTest('K51: taking one out with its tick leaves the other', (
    tester,
  ) async {
    await _scanned(tester);
    await _tap(tester, _plusIn(0), 'the plus of the first row');
    await _tap(tester, _plusIn(1), 'the plus of the second row');

    await _tap(tester, _tickIn(0), 'the tick of the first row');

    expect(barOf(1), findsWidgets, reason: 'count 1');
    expect(_tickIn(0), findsNothing, reason: 'the first is out');
    expect(_tickIn(1), findsOneWidget, reason: 'the second stays');
  });
}
