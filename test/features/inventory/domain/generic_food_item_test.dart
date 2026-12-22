import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/generic_food.dart';
import 'package:yamt/features/inventory/domain/generic_food_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

SavedGenericFood _food(List<GenericFoodPortion> portions) => SavedGenericFood(
  id: 'food',
  unit: InventoryAmountUnit.gram,
  portions: portions,
);

const _small = GenericFoodPortion(
  id: 'small',
  name: '1 Stück, klein',
  amount: 90,
  counted: true,
);
const _medium = GenericFoodPortion(
  id: 'medium',
  name: '1 Stück, mittel',
  amount: 125,
  counted: true,
);
const _large = GenericFoodPortion(
  id: 'large',
  name: '1 Stück, groß',
  amount: 165,
  counted: true,
);
const _spoon = GenericFoodPortion(
  id: 'spoon',
  name: '1 EL',
  amount: 9,
  counted: false,
);

void main() {
  group('genericFoodReceiptSize', () {
    test('a line without a weight counts in pieces of the medium portion', () {
      final size = genericFoodReceiptSize(
        food: _food([_small, _medium, _large]),
        lineWeight: null,
      );

      expect(size.packageSize, '1 ${InventoryAmountUnit.piece.code}');
      expect(size.servingQuantity, 125);
      expect(size.servingQuantityUnit, 'g');
    });

    test('without a portion "medium" it takes the smallest counted one, not '
        'an uncounted one before it', () {
      final size = genericFoodReceiptSize(
        food: _food([_spoon, _small, _large]),
        lineWeight: null,
      );

      expect(size.packageSize, '1 ${InventoryAmountUnit.piece.code}');
      expect(size.servingQuantity, 90);
      expect(size.servingQuantityUnit, 'g');
    });

    test('a line weight in pieces ("10 Stück") wins and brings the weight of '
        'one piece', () {
      final size = genericFoodReceiptSize(
        food: _food([_small, _medium, _large]),
        lineWeight: '10 Stück',
      );

      expect(size.packageSize, '10 Stück');
      expect(size.servingQuantity, 125);
      expect(size.servingQuantityUnit, 'g');
    });

    test('a line weight in grams wins and brings no weight of a piece', () {
      final size = genericFoodReceiptSize(
        food: _food([_small, _medium, _large]),
        lineWeight: '1 kg',
      );

      expect(size.packageSize, '1 kg');
      expect(size.servingQuantity, isNull);
      expect(size.servingQuantityUnit, isNull);
    });

    test('a line text that is no amount counts as no weight: pieces for a '
        'counted food', () {
      final size = genericFoodReceiptSize(
        food: _food([_small, _medium, _large]),
        lineWeight: 'Bio',
      );

      expect(size.packageSize, '1 ${InventoryAmountUnit.piece.code}');
      expect(size.servingQuantity, 125);
    });

    test('a line text that is no amount is no package size for a food '
        'without a counted portion', () {
      final size = genericFoodReceiptSize(
        food: _food([_spoon]),
        lineWeight: 'Bio',
      );

      expect(size.packageSize, isNull);
      expect(size.servingQuantity, isNull);
      expect(size.servingQuantityUnit, isNull);
    });

    test('a food without a counted portion and without a weight has no '
        'size', () {
      final size = genericFoodReceiptSize(
        food: _food([_spoon]),
        lineWeight: null,
      );

      expect(size.packageSize, isNull);
      expect(size.servingQuantity, isNull);
    });
  });
}
