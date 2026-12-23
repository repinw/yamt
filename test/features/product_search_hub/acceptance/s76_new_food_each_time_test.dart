// K13 (S76): an AI estimate and an own product are always a new food in the
// collection, also with the same name. Plus, scan and a tap on the row stay
// as before: the same food only once (S62). The second tap on a plus is
// the check mark that takes the food out (K22, S10); k22_k24_collect_test.dart
// covers it.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/product_search_hub/data/'
    'food_estimate_repository.dart';

import 'acceptance_harness.dart';
import 'collect_scenario.dart';
import 'r3_rows_helpers.dart';
import 'search_hub_scenario.dart';

const _code = '4000000000001';

void main() {
  searchTest('K13 (S76): two AI estimates with the same name count 2 and '
      'both reach the diary', (tester) async {
    final app = await openCollecting(
      tester,
      essen,
      hits: appleAndRice(),
      moreOverrides: [
        foodEstimateRepositoryProvider.overrideWithValue(
          const FixedEstimates('Gemischter Salat'),
        ),
      ],
    );
    await typeSearch(tester, 'Apfel');
    await collect(tester, 'Vergro');
    await askTheAi(tester, description: 'Gemischter Salat');
    await confirmByAdding(tester);
    expect(barOf(2), findsWidgets, reason: 'Apfel and the first estimate');
    await askTheAi(tester, description: 'Gemischter Salat');
    await confirmByAdding(tester);
    expect(barOf(3), findsWidgets, reason: 'the second one is a new food');

    await tester.tap(find.text('Ins Tagebuch'));
    await settle(tester);
    expect(
      app.diary.entries.map((e) => e.name),
      unorderedEquals(['Apfel', 'Gemischter Salat', 'Gemischter Salat']),
    );
  });

  searchTest('K13 (S76): an own "Skyr" by Milbona beside the collected hit '
      '"Skyr" by Milbona counts 2 and both reach the diary', (tester) async {
    final app = await openCollecting(
      tester,
      essen,
      hits: [
        hit(
          'Skyr',
          brand: 'Milbona',
          code: _code,
          serving: 150,
          nutrition: fullLabel(63),
        ),
      ],
    );
    await typeSearch(tester, 'Skyr');
    await collect(tester, 'Milbona');
    expect(barOf(1), findsWidgets);

    await enterOwnFood(tester, 'Skyr', brand: 'Milbona');
    await confirmByAdding(tester);
    expect(barOf(2), findsWidgets, reason: 'the own product is a new food');

    await tester.tap(find.text('Ins Tagebuch'));
    await settle(tester);
    expect(app.diary.entries.map((e) => e.name), ['Skyr', 'Skyr']);
  });

  searchTest('K13 (S62): a scan of a collected food does not collect it '
      'again', (tester) async {
    final app = await openCollecting(
      tester,
      essen,
      hits: [
        hit(
          'Skyr',
          brand: 'Milbona',
          code: _code,
          serving: 150,
          nutrition: fullLabel(63),
        ),
      ],
      scanBarcode: ({required context}) async => _code,
    );
    await typeSearch(tester, 'Skyr');
    await collect(tester, 'Milbona');
    await tester.tap(find.bySemanticsLabel('Scannen').first);
    await settle(tester);
    expect(barOf(1), findsWidgets, reason: 'Skyr only once');
    expect(barOf(2), findsNothing);

    await tester.tap(find.text('Ins Tagebuch'));
    await settle(tester);
    expect(app.diary.entries.map((e) => e.name), ['Skyr']);
  });
}
