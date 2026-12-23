// K53: how a collected food goes into the plan: an own pack, a new product,
// and an exact amount.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_receipt_manual_product_models.dart';
import 'package:yamt/features/product_search_hub/domain/collected_amount.dart';
import 'package:yamt/features/product_search_hub/domain/collected_eat.dart';
import 'package:yamt/features/product_search_hub/domain/collected_food.dart';

import '../acceptance/search_hub_scenario.dart';

final ({DateTime loggedAt, MealType mealType}) _when = (
  loggedAt: DateTime(2026, 12, 24, 12),
  mealType: MealType.snack,
);
final List<DateTime> _days = [DateTime(2026, 12, 24), DateTime(2026, 12, 26)];

CollectedFood _newFood(double grams) => CollectedFood(
  key: 'apfel',
  name: 'Apfel',
  amount: CollectedMeasure(grams, InventoryAmountUnit.gram),
  source: CollectedNewFood(
    InventoryReceiptManualProductResult(
      item: InventoryItem.create(
        id: 'apfel',
        name: 'Apfel',
        entryDate: DateTime.utc(2026, 12, 22),
        storeName: 'Aldi',
        quantity: 1,
      ),
      action: InventoryReceiptManualProductAction.eatNow,
    ),
  ),
);

CollectedFood _ownPack(double grams) => CollectedFood(
  key: 'skyr',
  name: 'Skyr',
  amount: CollectedMeasure(grams, InventoryAmountUnit.gram),
  source: CollectedStockFood([vorratFood('Skyr', left: 100, initial: 500)]),
);

void main() {
  group('K53 collectedEat as a plan', () {
    test('a new product without asPlan is no plan', () {
      final eat = collectedEat(_newFood(90), when: _when);
      expect(eat, isA<CollectedProductEat>());
      expect(eat.request.isPlan, isFalse);
      expect(eat.request.planDays, isEmpty);
    });

    test('a new product as a plan: a plan on the day and meal, its amount', () {
      final eat = collectedEat(_newFood(90), when: _when, asPlan: true);
      expect(eat, isA<CollectedProductEat>());
      expect(eat.request.isPlan, isTrue);
      expect(eat.request.inventoryAmount, 90);
      expect(eat.request.loggedAt, _when.loggedAt);
      expect(eat.request.mealType, MealType.snack);
      expect(eat.request.planDays, isEmpty);
    });

    test('a new product on several days carries the days', () {
      final eat = collectedEat(
        _newFood(90),
        when: _when,
        asPlan: true,
        planDays: _days,
      );
      expect(eat.request.isPlan, isTrue);
      expect(eat.request.planDays, _days);
    });

    test('a precise amount stays precise in a plan (S64)', () {
      final eat = collectedEat(_newFood(12.5), when: _when, asPlan: true);
      expect(eat.request.isPlan, isTrue);
      expect(eat.request.calorieAmount, 12.5, reason: 'not rounded');
    });

    test('an own pack as a plan: from the pack, a plan, its amount; the '
        'stock limit does not stop the request', () {
      final eat = collectedEat(
        _ownPack(150),
        when: _when,
        asPlan: true,
        planDays: _days,
      );
      expect(eat, isA<CollectedPackEat>());
      expect(eat.request.isPlan, isTrue);
      expect(eat.request.planDays, _days);
      expect(eat.request.mealType, MealType.snack);
      expect(
        eat.request.calorieAmount ?? eat.request.inventoryAmount,
        150,
        reason: 'the amount typed, not what is left',
      );
    });

    test('an own pack without asPlan is no plan', () {
      final eat = collectedEat(_ownPack(100), when: _when);
      expect(eat, isA<CollectedPackEat>());
      expect(eat.request.isPlan, isFalse);
    });
  });
}
