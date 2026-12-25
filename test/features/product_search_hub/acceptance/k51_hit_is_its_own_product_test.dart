// K51 (Fund F25) with K22, K23, K29, K30, K33: under a searched code a hit
// whose values differ from the own pack is a product of its own, not the own
// pack. Its plus collects it with its own values and takes nothing from the
// Vorrat; the own pack's plus takes from the Vorrat; for typed words S37
// stays.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import '../../inventory/acceptance/eat_dock_handles.dart';
import '../support/fake_search_vorrat.dart';
import 'collect_scenario.dart';
import 'k51_code_support.dart';
import 'r3_rows_helpers.dart';
import 'search_hub_scenario.dart';

const Key _amountFieldKey = eatDockNumberKey;
const Key _confirmKey = eatDockMainButtonKey;
const _diaryButtonKey = Key('eat_page_diary_button');

/// The hit "Skyr Milbona", 65 kcal per 100 g, serving 150 g, pack 500 g.
OffProductSearchResult _hit() => foodHit(
  'Skyr',
  brand: 'Milbona',
  code: scannedCode,
  serving: 150,
  size: '500 g',
  nutrition: label(kcal: 65, fat: 1, carbs: 10, protein: 5),
);

/// The own pack "Skyr Milbona", 61 kcal per 100 g, 300 g left.
final InventoryItem _pack = vorratFood(
  'Skyr',
  brand: 'Milbona',
  left: 300,
  initial: 500,
  barcode: scannedCode,
  serving: 150,
  nutrition: label(kcal: 61, fat: 1, carbs: 10, protein: 5),
);

const _plus = 'Skyr Milbona dazunehmen';
const _tick = 'Skyr Milbona ist dabei';

/// The own pack is the first row, the hit the second (K51, S33). The finders
/// count what stands inside that row, so that a miss reads as a count.
int _inRow(int index, String label) {
  final rows = searchRows.evaluate().length;
  if (index >= rows) return -1;
  return find
      .descendant(
        of: searchRows.at(index),
        matching: find.bySemanticsLabel(label),
      )
      .evaluate()
      .length;
}

int _plusCount(int index) => _inRow(index, _plus);
int _tickCount(int index) => _inRow(index, _tick);

Finder _plusIn(int index) => find.descendant(
  of: searchRows.at(index),
  matching: find.bySemanticsLabel(_plus),
);
Finder _tickIn(int index) => find.descendant(
  of: searchRows.at(index),
  matching: find.bySemanticsLabel(_tick),
);

Future<CollectApp> _scanned(WidgetTester tester, {String way = 'Essen'}) async {
  final app = await openForCode(
    tester,
    ways[way]!,
    hits: [_hit()],
    stock: [_pack],
  );
  await scanCode(tester);
  expect(searchRows, findsNWidgets(2), reason: 'own pack and hit, both');
  expect(
    rowText(tester, searchRows.at(0)),
    contains('300 g da'),
    reason: 'the own pack stands on top',
  );
  return app;
}

Future<void> _tap(WidgetTester tester, Finder finder, String what) async {
  var count = -1;
  try {
    count = finder.evaluate().length;
  } on Object {
    count = -1; // the row is not there
  }
  expect(count, 1, reason: what);
  await tester.tap(finder);
  await settle(tester);
}

/// The field is emptied after a tap (K22), so the code is searched again to
/// see the rows with their plus or check mark.
Future<void> _tapAndScan(WidgetTester tester, Finder f, String what) async {
  await _tap(tester, f, what);
  await scanCode(tester);
}

int _left(CollectApp app) => [
  for (final item in app.vorrat.items)
    if (item.name == 'Skyr') item.currentAmount,
].fold(0, (sum, amount) => sum + amount);

CalorieEntry _entryWith(CollectApp app, double kcal) {
  final found = app.diary.entries.where((e) => e.per100Kcal == kcal).toList();
  expect(
    found,
    hasLength(1),
    reason: 'one diary entry at $kcal kcal per 100 g',
  );
  return found.single;
}

void main() {
  searchTest('K51: the plus on the hit collects the hit alone, with its own '
      'values; the hit is ticked, the own pack not', (tester) async {
    final app = await _scanned(tester);

    await _tapAndScan(tester, _plusIn(1), 'the plus of the hit');

    expect(
      find.text('98 kcal'),
      findsOneWidget,
      reason: 'the bar holds the hit with its own 65 kcal: 150 g, 98 kcal',
    );
    expect(barOf(1), findsWidgets, reason: 'count 1');
    expect(
      searchRows.evaluate().length,
      2,
      reason: 'both rows stay: own pack and hit',
    );
    expect(_tickCount(1), 1, reason: 'the hit is ticked');
    expect(_tickCount(0), 0, reason: 'the own pack is not ticked');
    expect(_plusCount(0), 1, reason: 'the own pack still has a plus');

    await tester.tap(find.text('Ins Tagebuch'));
    await settle(tester);

    expect(app.diary.entries, hasLength(1));
    final entry = _entryWith(app, 65);
    expect(entry.consumedAmount, 150);
    expect(_left(app), 300, reason: 'nothing taken from the Vorrat');
  });

  searchTest('K51: then also the plus on the own pack: count 2, both '
      "ticked, both on the list; the Vorrat loses only the own pack's "
      'amount', (tester) async {
    final app = await _scanned(tester);

    await _tapAndScan(tester, _plusIn(1), 'the plus of the hit');
    expect(
      find.text('98 kcal'),
      findsOneWidget,
      reason: 'the bar holds the hit with its own 65 kcal: 150 g, 98 kcal',
    );
    await _tapAndScan(tester, _plusIn(0), 'the plus of the own pack');

    expect(barOf(2), findsWidgets, reason: 'count 2');
    expect(_tickCount(0), 1, reason: 'the own pack is ticked');
    expect(_tickCount(1), 1, reason: 'the hit is ticked');

    await openList(tester, 2);
    expect(
      find.bySemanticsLabel('Menge Skyr ändern'),
      findsNWidgets(2),
      reason: 'the list shows both',
    );
    await tester.tap(find.textContaining('Ins Tagebuch'));
    await settle(tester);

    expect(app.diary.entries, hasLength(2));
    expect(_entryWith(app, 65).consumedAmount, 150);
    expect(_entryWith(app, 61).consumedAmount, 150);
    expect(_left(app), 150, reason: "only the own pack's 150 g taken");
  });

  searchTest('K51: taking one out with its tick leaves the other', (
    tester,
  ) async {
    await _scanned(tester);
    await _tapAndScan(tester, _plusIn(1), 'the plus of the hit');
    await _tapAndScan(tester, _plusIn(0), 'the plus of the own pack');

    await _tapAndScan(tester, _tickIn(1), 'the tick of the hit');

    expect(barOf(1), findsWidgets, reason: 'count 1');
    expect(_tickCount(0), 1, reason: 'the own pack stays ticked');
    expect(_tickCount(1), 0, reason: 'the hit is out');
  });

  searchTest('K51/K29: a tap on the row of the hit while something is '
      'collected opens its own page and joins as its own product', (
    tester,
  ) async {
    final app = await _scanned(tester);
    await _tapAndScan(tester, _plusIn(0), 'the plus of the own pack');

    expect(
      searchRows.evaluate().length,
      2,
      reason: 'both rows stay: own pack and hit',
    );
    await _tap(tester, searchRows.at(1), 'the row of the hit');
    expect(find.byKey(_amountFieldKey), findsOneWidget, reason: 'its page');
    await dockEnterAmount(tester, '150');
    await tester.pump(const Duration(milliseconds: 200));
    final confirm = find.byKey(_confirmKey).evaluate().isNotEmpty
        ? find.byKey(_confirmKey)
        : find.byKey(_diaryButtonKey);
    await _tap(tester, confirm, 'the button of the page');

    expect(barOf(2), findsWidgets, reason: 'own pack and hit are collected');
    await tester.tap(find.text('Ins Tagebuch'));
    await settle(tester);

    expect(app.diary.entries, hasLength(2));
    expect(_entryWith(app, 65).consumedAmount, 150, reason: 'the hit');
    expect(_entryWith(app, 61).consumedAmount, 150, reason: 'the own pack');
    expect(_left(app), 150, reason: 'only the own pack gave 150 g');
  });

  searchTest('K51/K33: in the Vorrat way in the plus on the hit adds a new '
      'pack with its own values', (tester) async {
    final app = await _scanned(tester, way: 'Vorrat');

    await _tap(tester, _plusIn(1), 'the plus of the hit');
    await _tap(tester, find.text('In den Vorrat'), 'the button');

    final added = app.vorrat.items.where((i) => i.id != _pack.id).toList();
    expect(added, hasLength(1), reason: 'one new pack');
    expect(added.single.nutrition?.per100Kcal, 65, reason: "the hit's kcal");
    expect(_pack.currentAmount, 300);
    expect(
      app.vorrat.items.firstWhere((i) => i.id == _pack.id).currentAmount,
      300,
      reason: 'the own pack is unchanged',
    );
  });

  searchTest('K51/K33: in the Vorrat way in the plus on the own pack adds a '
      'new pack like the own pack', (tester) async {
    final app = await _scanned(tester, way: 'Vorrat');

    await _tap(tester, _plusIn(0), 'the plus of the own pack');
    await _tap(tester, find.text('In den Vorrat'), 'the button');

    final added = app.vorrat.items.where((i) => i.id != _pack.id).toList();
    expect(added, hasLength(1), reason: 'one new pack');
    expect(added.single.nutrition?.per100Kcal, 61, reason: "the pack's kcal");
  });

  searchTest('K51/S37: for typed words the plus on a brand hit whose barcode '
      'lies in the Vorrat still takes the own pack, also with other values', (
    tester,
  ) async {
    final app = await openForCode(
      tester,
      essen,
      wordHits: [_hit()],
      stock: [_pack],
    );
    await typeSearch(tester, 'Quark');
    await collect(tester, 'Skyr Milbona');

    await tester.tap(find.text('Ins Tagebuch'));
    await settle(tester);

    expect(app.diary.entries, hasLength(1));
    expect(_left(app), 150, reason: 'the own pack gave 150 g (S37)');
  });
}
