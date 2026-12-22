import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_receipt_manual_product_models.dart';
import 'package:yamt/features/product_search_hub/domain/collected_amount.dart';
import 'package:yamt/features/product_search_hub/domain/collected_food.dart';

import '../acceptance/search_hub_scenario.dart';
import '../support/fake_search_vorrat.dart';

CollectedNewFood _newFood() => CollectedNewFood(
  InventoryReceiptManualProductResult(
    item: InventoryItem.create(
      id: 'new',
      name: 'Apfel',
      entryDate: DateTime.utc(2026, 12, 22),
      storeName: 'Aldi',
      quantity: 1,
    ),
    action: InventoryReceiptManualProductAction.eatNow,
  ),
);

CollectedFood _food(
  CollectedAmount amount, {
  CollectedSource? source,
  bool withNutrition = true,
}) => CollectedFood(
  key: 'apfel',
  name: 'Apfel',
  amount: amount,
  source: source ?? _newFood(),
  nutrition: withNutrition
      ? label(kcal: 58, fat: 10, carbs: 20, protein: 30)
      : null,
);

const InventoryAmountUnit _g = InventoryAmountUnit.gram;

void main() {
  group('the values of the amount (K24, K26)', () {
    test('kcal, fat, carbs and protein follow the amount', () {
      final food = _food(const CollectedMeasure(90, _g));
      expect(food.kcal, closeTo(52.2, 0.001));
      expect(food.fat, closeTo(9, 0.001));
      expect(food.carbs, closeTo(18, 0.001));
      expect(food.protein, closeTo(27, 0.001));
    });

    test(
      'a food without values has none; packs and pieces have no measure',
      () {
        expect(
          _food(const CollectedMeasure(90, _g), withNutrition: false).kcal,
          isNull,
        );
        final packs = _food(const CollectedPacks(2));
        expect(packs.measure, isNull);
        expect(packs.kcal, isNull);
      },
    );

    test('the sum comes from the exact values and rounds once (K24)', () {
      final foods = [
        _food(const CollectedMeasure(90, _g)),
        CollectedFood(
          key: 'reis',
          name: 'Reis',
          amount: const CollectedMeasure(160, _g),
          source: _newFood(),
          nutrition: label(kcal: 117),
        ),
      ];
      final sum = collectedSum(foods, (food) => food.kcal)!;
      expect(sum, closeTo(239.4, 0.001));
      expect(sum.round(), 239);
    });

    test('no food with a value: no sum', () {
      expect(collectedSum(const [], (food) => food.kcal), isNull);
      expect(
        collectedSum([
          _food(const CollectedMeasure(90, _g), withNutrition: false),
        ], (food) => food.kcal),
        isNull,
      );
    });
  });

  group('the Vorrat limit of an own pack (K26, S21)', () {
    CollectedFood skyr(double grams) => _food(
      CollectedMeasure(grams, _g),
      source: CollectedStockFood([vorratFood('Skyr', left: 100, initial: 500)]),
    );

    test('100 g left: up to 100 g can be saved, 150 g cannot', () {
      expect(skyr(100).stockLimit, 100);
      expect(skyr(100).isOverStock, isFalse);
      expect(skyr(100).isReady, isTrue);
      expect(skyr(150).isOverStock, isTrue);
      expect(skyr(150).isReady, isFalse);
    });

    test('a new food has no limit', () {
      final food = _food(const CollectedMeasure(5000, _g));
      expect(food.stockLimit, isNull);
      expect(food.isReady, isTrue);
    });

    test('an empty amount is not ready (K30)', () {
      expect(skyr(0).isReady, isFalse);
      expect(_food(const CollectedMeasure(0, _g)).isReady, isFalse);
    });
  });

  test('a new amount keeps the food and marks the change', () {
    final food = _food(const CollectedMeasure(90, _g));
    expect(food.isAmountChanged, isFalse);
    final changed = food.withAmount(const CollectedMeasure(180, _g));
    expect(changed.key, 'apfel');
    expect(changed.name, 'Apfel');
    expect(changed.measure, 180);
    expect(changed.isAmountChanged, isTrue);
  });
}
