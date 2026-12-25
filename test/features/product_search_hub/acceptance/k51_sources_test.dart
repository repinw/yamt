// K51, Barcode lookup rule: a scan asks every source; when one cannot be
// reached the others still show their products. Equal hits merge into the
// first one, and the basis per 100 ml that the search server knows stays.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/utils/no_break_space.dart';
import 'package:yamt/features/inventory/domain/global_food_item.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';

import '../../../helpers/fake_barcode_sources.dart';
import '../support/fake_product_search_sources.dart';
import '../support/fake_search_vorrat.dart';
import 'a2_support.dart';
import 'collect_scenario.dart';
import 'k51_code_support.dart';
import 'k51_scenario.dart';
import 'r3_rows_helpers.dart';
import 'search_hub_scenario.dart';

GlobalFoodItem _catalogCola(GlobalFoodNutrition values) =>
    GlobalFoodItem.create(
      id: 'catalog-cola',
      name: 'Cola Zero',
      brand: 'Coca',
      barcode: scannedCode,
      now: DateTime.utc(2026, 10),
      nutrition: values,
    );

void main() {
  final values = label(kcal: 45, fat: 0, carbs: 11, protein: 0);

  searchTest('K51: the yamt catalog cannot be reached, the search server '
      'knows the code: its row shows', (tester) async {
    await openScanning(
      tester,
      ways['Essen']!,
      code: scannedCode,
      off: FakeOffProductSearchRepository(
        results: [codeHit('Cola Zero', brand: 'Coca', nutrition: values)],
      ),
      catalog: FakeGlobalFoodItemRepository(fails: true),
    );
    await tester.tap(find.bySemanticsLabel('Scannen').first);
    await settle(tester);

    expect(searchRows, findsOneWidget);
    expect(find.text('Keine passenden Produkte gefunden.'), findsNothing);
  });

  searchTest('K51: the codes that others learned cannot be read, the search '
      'server knows the code: its row shows', (tester) async {
    await openScanning(
      tester,
      ways['Essen']!,
      code: scannedCode,
      off: FakeOffProductSearchRepository(
        results: [codeHit('Cola Zero', brand: 'Coca', nutrition: values)],
      ),
      learned: FakeGlobalBarcodeCandidateRepository(
        error: Exception('learned codes failed'),
      ),
    );
    await tester.tap(find.bySemanticsLabel('Scannen').first);
    await settle(tester);

    expect(searchRows, findsOneWidget);
    expect(find.text('Keine passenden Produkte gefunden.'), findsNothing);
  });

  searchTest('K51: the search server cannot be reached, the yamt catalog '
      'knows the code: its row shows', (tester) async {
    await openScanning(
      tester,
      ways['Essen']!,
      code: scannedCode,
      off: FakeOffProductSearchRepository(fails: true, barcodeFails: true),
      catalog: FakeGlobalFoodItemRepository(results: [_catalogCola(values)]),
    );
    await tester.tap(find.bySemanticsLabel('Scannen').first);
    await settle(tester);

    expect(searchRows, findsOneWidget);
    expect(find.text('Keine passenden Produkte gefunden.'), findsNothing);
  });

  searchTest('K51 (A2): the catalog (per 100 g) and the search server (per '
      '100 ml) know the code with equal values: one row, it counts per 100 '
      'ml (the plus takes 100 ml), the row says no "ml"', (tester) async {
    await openScanning(
      tester,
      ways['Essen']!,
      code: scannedCode,
      off: FakeOffProductSearchRepository(
        results: [
          foodHit(
            'Cola Zero',
            brand: 'Coca',
            code: scannedCode,
            per100Ml: true,
            nutrition: values,
          ),
        ],
      ),
      catalog: FakeGlobalFoodItemRepository(results: [_catalogCola(values)]),
    );
    await tester.tap(find.bySemanticsLabel('Scannen').first);
    await settle(tester);

    expect(searchRows, findsOneWidget, reason: 'equal values: one row');
    expect(
      endOf(tester, searchRows, ['Cola Zero', 'Coca']),
      '100 ml',
      reason:
          'a drink per 100 ml without a serving: the plus takes 100 ml '
          '(K50), never a single "ml"',
    );
    final plus = find.bySemanticsLabel(RegExp(r'dazunehmen$'));
    expect(plus, findsOneWidget);
    await tester.tap(plus);
    await settle(tester);
    expect(
      find.textContaining(', ${keepTogether('100 ml')}'),
      findsOneWidget,
      reason:
          'the basis of the search server stays: the plus takes 100 ml '
          '(K23)',
    );
  });
}
