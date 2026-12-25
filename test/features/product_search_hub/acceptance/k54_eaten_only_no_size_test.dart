// K54 (S81, Fund F20): a food that was made only to be eaten has no package
// size. The food comes into "Zuletzt" through the real way: the plus on a
// brand hit and "Ins Tagebuch" in Essen. Then the search opens again.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';

import 'a2_support.dart';
import 'collect_scenario.dart';
import 'r3_rows_helpers.dart';
import 'search_hub_scenario.dart';

/// Eats [hit] with the plus in Essen, and opens the search again in [way]
/// over the same Vorrat.
Future<CollectApp> _eatThenOpen(
  WidgetTester tester,
  String typed,
  String brand,
  OffProductSearchResult hit,
  String way,
) async {
  final first = await openCollecting(tester, essen, hits: [hit]);
  await typeSearch(tester, typed);
  await collect(tester, brand);
  await tester.tap(find.text('Ins Tagebuch'));
  await settle(tester);
  expect(first.diary.entries, hasLength(1), reason: 'the food was eaten');
  expect(
    first.vorrat.items,
    isNotEmpty,
    reason: 'the Vorrat keeps the picked food for "Zuletzt"',
  );
  return await openCollecting(tester, ways[way]!, vorratOverride: first.vorrat);
}

void main() {
  for (final way in ['Essen', 'Vorrat']) {
    searchTest('K54: $way, "Birne" by Babylove (pack 190 g on the server), '
        '100 g eaten: "Zuletzt" shows no pack size', (tester) async {
      await _eatThenOpen(
        tester,
        'Birne',
        'Babylove',
        foodHit(
          'Birne',
          brand: 'Babylove',
          size: '190 g',
          nutrition: fullLabel(48),
        ),
        way,
      );
      final row = rowWith('Babylove', or: 'Birne');
      expect(row, findsOneWidget, reason: '"Zuletzt" holds the food');
      final text = rowText(tester, row);
      expect(text, isNot(contains('190 g')), reason: 'the pack');
      expect(
        endOf(tester, row, ['Birne', 'Babylove']),
        // Essen: what the plus takes; Vorrat: the plus asks, nothing (K50).
        way == 'Essen' ? '100 g' : '',
        reason: 'the right end of line 2 (K50, K54)',
      );
      expectTitle(tester, row, [
        'Birne',
        'Babylove',
      ]); // no size behind the name either (K54)
      expect(
        titleOf(tester, row, ['Birne', 'Babylove']),
        isNot(anyOf(contains('100 g'), contains('190 g'))),
      );
    });
  }

  searchTest('K54: Vorrat, the plus on that "Zuletzt" row asks "Wie viel '
      'Birne?" and never takes "1 Packung, 100 g"', (tester) async {
    await _eatThenOpen(
      tester,
      'Birne',
      'Babylove',
      foodHit(
        'Birne',
        brand: 'Babylove',
        size: '190 g',
        nutrition: fullLabel(48),
      ),
      'Vorrat',
    );
    final plus = find.bySemanticsLabel(RegExp('dazunehmen'));
    expect(plus, findsOneWidget, reason: 'the plus of the row');
    await tester.tap(plus);
    await settle(tester);

    expect(find.text('Wie viel Birne?'), findsOneWidget);
    expect(textWithAnySpace('1 Packung, 100 g'), findsNothing);
  });

  for (final way in ['Essen', 'Vorrat']) {
    searchTest('K54 (A2): $way, a drink of 330 ml eaten: "Zuletzt" shows no '
        'single "ml" and no pack size', (tester) async {
      await _eatThenOpen(
        tester,
        'Cola',
        'Zero',
        foodHit('Cola', brand: 'Zero', size: '330 ml', nutrition: fullLabel(1)),
        way,
      );
      final row = rowWith('Zero', or: 'Cola');
      expect(row, findsOneWidget, reason: '"Zuletzt" holds the drink');
      expect(
        endOf(tester, row, ['Cola', 'Zero']),
        way == 'Essen' ? '100 ml' : '',
        reason: 'Essen: what the plus takes; Vorrat: the plus asks (K50)',
      );
      expectTitle(tester, row, ['Cola', 'Zero']);
      expectNoBasisInRows(tester);
    });
  }

  searchTest('K54: Vorrat, the plus on that drink row asks in ml, so '
      '"Zuletzt" still counts per 100 ml though the row shows no "ml"', (
    tester,
  ) async {
    await _eatThenOpen(
      tester,
      'Cola',
      'Zero',
      foodHit('Cola', brand: 'Zero', size: '330 ml', nutrition: fullLabel(1)),
      'Vorrat',
    );
    final plus = find.bySemanticsLabel(RegExp('dazunehmen'));
    expect(plus, findsOneWidget, reason: 'the plus of the row');
    await tester.tap(plus);
    await settle(tester);

    expect(find.text('Wie viel Cola?'), findsOneWidget);
    expect(find.text('500 ml'), findsOneWidget);
    expect(find.text('500 g'), findsNothing);
  });
}
