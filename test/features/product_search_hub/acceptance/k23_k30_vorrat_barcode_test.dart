import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import 'collect_scenario.dart';
import 'search_hub_scenario.dart';

const _code = '4000000000001';

/// The Skyr that Open Food Facts finds: serving 150 g, pack of 500 g.
final OffProductSearchResult _skyrHit = hit(
  'Skyr',
  brand: 'Milbona',
  code: _code,
  serving: 150,
  size: '500 g',
  nutrition: fullLabel(63),
);

int _left(CollectApp app, String name) => [
  for (final item in app.vorrat.items)
    if (item.name == name) item.currentAmount,
].fold(0, (sum, amount) => sum + amount);

List<int> _packs(CollectApp app, String name) => [
  for (final item in app.vorrat.items)
    if (item.name == name && item.currentAmount > 0) item.currentAmount,
]..sort();

void _expectNoQuestion() {
  expect(find.byType(AlertDialog), findsNothing, reason: 'no question');
  expect(find.byType(BottomSheet), findsNothing, reason: 'no question');
}

/// "Quark" is typed, so that the Skyr in the Vorrat is no own pack row and
/// the brand hit "Skyr Milbona" is what the cook taps.
Future<CollectApp> _plusOnTheHit(
  WidgetTester tester,
  List<InventoryItem> vorrat, {
  String way = 'Essen',
}) async {
  final app = await openCollecting(
    tester,
    ways[way]!,
    vorrat: vorrat,
    hits: [_skyrHit],
  );
  await typeSearch(tester, 'Quark');
  await collect(tester, 'Skyr Milbona');
  return app;
}

InventoryItem _skyr(int left, {int initial = 500}) => vorratFood(
  'Skyr',
  brand: 'Milbona',
  left: left,
  initial: initial,
  barcode: _code,
  serving: 150,
  // The values of the hit, so that both are one row (K51).
  nutrition: fullLabel(63),
);

void main() {
  // (Vorrat, bar line, diary amount, what is left in all packs afterwards)
  final plus = <String, (List<InventoryItem>, String, double, List<int>)>{
    'one pack, 500 g left': ([_skyr(500)], 'Skyr Milbona, 150 g', 150, [350]),
    'one pack, 100 g left': ([_skyr(100)], 'Skyr Milbona, 100 g', 100, <int>[]),
    'an opened pack of 100 g and a closed one of 500 g': (
      [_skyr(100), _skyr(500)],
      'Skyr Milbona, 100 g',
      100,
      [500],
    ),
    'nothing in the Vorrat': (
      <InventoryItem>[],
      'Skyr Milbona, 150 g',
      150,
      <int>[],
    ),
  };
  for (final entry in plus.entries) {
    searchTest('K23/K30: in Essen the plus on a brand hit whose barcode lies '
        'in the Vorrat (${entry.key}) takes the own pack', (tester) async {
      final (vorrat, line, eaten, remains) = entry.value;
      final app = await _plusOnTheHit(tester, vorrat);
      expect(find.text(barTextOf(line)), findsOneWidget, reason: 'the bar');

      await tester.tap(find.text('Ins Tagebuch'));
      await settle(tester);

      expect(app.diary.entries.map((e) => (e.name, e.consumedAmount)), [
        ('Skyr', eaten),
      ]);
      expect(_packs(app, 'Skyr'), remains);
      _expectNoQuestion();
    });
  }

  searchTest('K23: the amount of such a plus cannot be raised above what is '
      'left', (tester) async {
    await _plusOnTheHit(tester, [_skyr(100)]);
    await openList(tester, 1);
    await tester.tap(find.bySemanticsLabel('Menge Skyr ändern'));
    await settle(tester);
    await typeInSheet(tester, '150');
    await tester.tap(find.text('Übernehmen'));
    await settle(tester);
    expect(find.text('Nur noch 100 g da'), findsOneWidget);
    expect(buttonEnabled(tester, find.textContaining('Ins Tagebuch')), isFalse);
  });

  searchTest('K51/K30: a scan in Essen shows the own pack for its barcode '
      '(an opened pack and a closed one) and joins nothing; the plus on it '
      'takes the opened pack', (tester) async {
    final app = await openCollecting(
      tester,
      essen,
      vorrat: [
        vorratFood('Quark', left: 200, initial: 500),
        _skyr(100),
        _skyr(500),
      ],
      hits: [_skyrHit],
      scanBarcode: ({required context}) async => _code,
    );
    await typeSearch(tester, 'Quark');
    await collect(tester, 'Quark');
    await tester.tap(find.bySemanticsLabel('Scannen').first);
    await settle(tester);

    expect(barOf(1), findsWidgets, reason: 'the scan joined nothing');
    expect(find.text(barText('Skyr Milbona', '100 g')), findsNothing);
    final plus = find.bySemanticsLabel(RegExp('Skyr.*dazunehmen'));
    expect(plus, findsOneWidget, reason: 'the own pack shows with its plus');
    await tester.tap(plus);
    await settle(tester);
    expect(barOf(2), findsWidgets, reason: 'the plus joined the own pack');
    expect(find.text(barText('Skyr Milbona', '100 g')), findsOneWidget);

    await tester.tap(find.text('Ins Tagebuch'));
    await settle(tester);
    expect(app.diary.entries.map((e) => (e.name, e.consumedAmount)), [
      ('Quark', 100.0),
      ('Skyr', 100.0),
    ]);
    expect(_packs(app, 'Skyr'), [500]);
    _expectNoQuestion();
  });

  searchTest('K33: in the Vorrat way in the plus on such a brand hit adds a '
      'new pack', (tester) async {
    final app = await _plusOnTheHit(tester, [_skyr(100)], way: 'Vorrat');
    expect(textWithAnySpace('1 Packung, 500 g'), findsOneWidget);
    await tester.tap(find.text('In den Vorrat'));
    await settle(tester);
    expect(_left(app, 'Skyr'), 600, reason: 'the old 100 g and a new pack');
    expect(app.diary.entries, isEmpty);
  });
}
