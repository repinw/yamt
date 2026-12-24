import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import 'eat_dock_handles.dart';
import 'eat_dock_harness.dart';
import 'eat_head_handles.dart';

// Review 1 of #1062, finding 7: an old Vorrat item counted in pieces without
// a unit amount (the stock is 6, not 6000): "Brötchen", 6 left, one portion
// is 60 g. Any amount within the stock must stay eatable: a piece is eaten
// whole, so the number rounds up to the next whole piece.

InventoryItem _broetchen() => InventoryItem.create(
  id: 'broetchen',
  name: 'Brötchen',
  entryDate: DateTime.utc(2026, 11),
  storeName: 'Bäcker',
  quantity: 6,
  initialQuantity: 6,
  amountUnit: InventoryAmountUnit.piece,
  servingSize: '60 g',
  servingQuantity: 60,
  servingQuantityUnit: 'g',
  nutrition: const GlobalFoodNutrition(
    qualityStatus: GlobalFoodNutritionQualityStatus.verified,
    per100Kcal: 270,
    per100Fat: 2,
    per100Carbs: 52,
    per100Protein: 9,
  ),
);

void main() {
  testWidgets('7: Brötchen, 6 left, 60 g each: 1,5 portions can be eaten '
      '(2 pieces)', (tester) async {
    await openItemPage(tester, _broetchen());
    await dockEnterNumber(tester, '1,5');
    expect(
      stripText(tester, eatHeadStrip),
      endsWith('kcal'),
      reason: 'the head has its kcal strip',
    );
    expect(mainText(tester), isNot(contains('kcal')), reason: 'K139');
    expect(mainEnabled(tester), isTrue, reason: '1,5 stays within 6 pieces');
  });

  testWidgets('7: Brötchen, 6 left, 60 g each: 100 g can be eaten (2 pieces)', (
    tester,
  ) async {
    await openItemPage(tester, _broetchen());
    await dockEnterAmount(tester, '100', unit: 'Gramm');
    expect(
      stripText(tester, eatHeadStrip),
      endsWith('kcal'),
      reason: 'the head has its kcal strip',
    );
    expect(mainText(tester), isNot(contains('kcal')), reason: 'K139');
    expect(mainEnabled(tester), isTrue, reason: '100 g are within 6 pieces');
  });
}
