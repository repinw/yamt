import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/food_estimate.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'eat_dock_handles.dart';
import 'eat_dock_harness.dart';
import 'eat_head_pages.dart' show phone;
import 'search_plan_support.dart' show openSearchFoodEatPage;

// Source: K105 in lib/features/inventory/CRITERIA.md (#1062, changed
// 2026-12-25, second phone test, finding 15: "Butterbrot" offered "¼ Packung
// (15 g)", "½ Packung (30 g)", "Packung (60 g)", shot l2-163): the weight of
// an AI estimate is no pack size, so its list has no package rows. The rows
// with own portions and with "Alles" are a session proposal, user may object.

const _new = '+ Neue Portion';
const _name = 'Butterbrot';
const _packageRows = ['¼ Packung', '½ Packung', 'Packung'];

const _estimate = FoodEstimate(
  name: _name,
  portionGrams: 60,
  kcalLean: 120,
  kcalRich: 180,
  per100: GlobalFoodNutrition(
    qualityStatus: GlobalFoodNutritionQualityStatus.unverified,
    per100Kcal: 250,
    per100Protein: 8,
    per100Carbs: 40,
    per100Fat: 6,
  ),
  ingredients: [FoodEstimateIngredient(name: 'Brot', grams: 60, kcal: 150)],
);

/// An estimate kept in the Vorrat, 60 g left, as the Vorrat stores one: the
/// weight "60 g" is the estimate's portion, not a pack.
InventoryItem _butterbrot() {
  final item = InventoryItem.create(
    id: 'item-brot',
    name: _name,
    entryDate: DateTime.utc(2026, 12, 1),
    storeName: 'Store',
    quantity: 1,
    initialAmount: 60,
    currentAmount: 60,
    amountUnit: InventoryAmountUnit.gram,
    weight: '60 g',
    nutrition: _estimate.per100,
    aiEstimated: true,
  );
  return item.copyWith(
    productSnapshot: item.productSnapshot.copyWith(
      aiEstimate: const SavedFoodEstimate(
        estimate: _estimate,
        level: FoodEstimateLevel.normal,
        description: 'Butterbrot',
      ),
    ),
  );
}

void _noPackageRows(List<String> rows) {
  for (final prefix in _packageRows) {
    expect(
      rows.where((row) => row.startsWith(prefix)),
      isEmpty,
      reason: 'no "$prefix" for an estimate: $rows',
    );
  }
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('K105: "Butterbrot", 60 g, from the search, never eaten: '
      'Gramm, + Neue Portion; no package rows', (tester) async {
    phone(tester);
    await openSearchFoodEatPage(
      tester,
      now: DateTime(2026, 12, 12, 9),
      name: _name,
      aiEstimated: true,
      grams: 60,
    );
    expectDock(tester);
    final rows = await listOf(tester);
    _noPackageRows(rows);
    expect(rows, ['Gramm', _new]);
  });

  testWidgets('K105: "Butterbrot", an estimate kept in the Vorrat, 60 g '
      'left: Gramm, Alles (60 g), + Neue Portion; no package rows', (
    tester,
  ) async {
    phone(tester);
    await openItemPage(tester, _butterbrot());
    expectDock(tester);
    final rows = await listOf(tester);
    _noPackageRows(rows);
    expect(rows, ['Gramm', 'Alles (60 g)', _new]);
  });

  testWidgets('K105: the same, eaten 50 g last time: Gramm, Zuletzt (50 g), '
      'Alles (60 g), + Neue Portion; no package rows', (tester) async {
    phone(tester);
    await openItemPage(
      tester,
      _butterbrot(),
      before: [ateBefore(_name, amount: 50)],
    );
    final rows = await listOf(tester);
    _noPackageRows(rows);
    expect(rows, ['Gramm', 'Zuletzt (50 g)', 'Alles (60 g)', _new]);
  });

  testWidgets('K105: the same, with my own portion "Scheibe (30 g)": Gramm, '
      'Scheibe (30 g), Alles (60 g), + Neue Portion; no package rows', (
    tester,
  ) async {
    phone(tester);
    await openItemPage(
      tester,
      _butterbrot(),
      memory: EatMemory()..seedOwn(_name, label: 'Scheibe', weight: 30),
    );
    final rows = await listOf(tester);
    _noPackageRows(rows);
    expect(rows, ['Gramm', 'Scheibe (30 g)', 'Alles (60 g)', _new]);
  });

  // K110/K105: without a pack the page of an estimate still starts with the
  // whole weight of the estimate, counted in grams.
  testWidgets('K110: "Butterbrot", 60 g, from the search, never eaten: the '
      'page starts with 60, "Gramm"', (tester) async {
    phone(tester);
    await openSearchFoodEatPage(
      tester,
      now: DateTime(2026, 12, 12, 9),
      name: _name,
      aiEstimated: true,
      grams: 60,
    );
    expectDock(tester);
    expect(numberText(tester), '60');
    expect(portionFieldText(tester), 'Gramm');
  });

  testWidgets('K110: "Butterbrot", an estimate kept in the Vorrat, 60 g '
      'left, never eaten: the page starts with 60, "Gramm"', (tester) async {
    phone(tester);
    await openItemPage(tester, _butterbrot());
    expectDock(tester);
    expect(numberText(tester), '60');
    expect(portionFieldText(tester), 'Gramm');
  });
}
