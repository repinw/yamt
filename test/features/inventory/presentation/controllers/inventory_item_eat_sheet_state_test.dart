import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/domain/eat_portion.dart';
import 'package:yamt/features/inventory/domain/eat_portions.dart';
import 'package:yamt/features/inventory/domain/generic_food.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/global_food_serving_suggestion.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_eat_calculator.dart';
import 'package:yamt/features/inventory/presentation/controllers/'
    'inventory_item_eat_sheet_state.dart';

// pieces, stockAmount and isOverStock of the eat page state (K108, K109): in
// a stock of pieces a portion takes as many pieces as it weighs (code review
// 2026-12-24, correction).

const EatPortionNames _names = (
  portion: 'Portion',
  piece: 'Stück',
  package: 'Packung',
  halfPackage: '½ Packung',
  quarterPackage: '¼ Packung',
  decimalSeparator: ',',
);

const _stueck = EatPortion(name: 'Stück', amount: 60);
const _zweiEier = EatPortion(name: 'Zwei Eier', amount: 120);

InventoryItem _eier({int left = 10, double? pieceWeight = 60}) =>
    InventoryItem.create(
      id: 'eier',
      name: 'Eier',
      entryDate: DateTime.utc(2026, 11),
      storeName: 'Aldi',
      quantity: 1,
      initialAmount: 10 * 1000,
      currentAmount: left * 1000,
      amountScale: 1000,
      amountUnit: InventoryAmountUnit.piece,
      servingSize: pieceWeight == null ? null : '${pieceWeight.round()} g',
      servingQuantity: pieceWeight,
      servingQuantityUnit: pieceWeight == null ? null : 'g',
      nutrition: const GlobalFoodNutrition(
        qualityStatus: GlobalFoodNutritionQualityStatus.verified,
        per100Kcal: 140,
      ),
    );

InventoryItemEatSheetState _state(
  InventoryItem item, {
  required List<EatPortion> portions,
  required ConsumedUnit? unit,
  required EatPortion? portion,
  required String number,
}) => InventoryItemEatSheetState(
  calculator: InventoryItemEatCalculator(
    item: item,
    maxAmount: item.currentAmount,
  ),
  names: _names,
  learned: const GlobalFoodServingSuggestionSet.empty(),
  portions: portions,
  unit: unit,
  portion: portion,
  numberText: number,
  didEditAmount: true,
  inedibleAmountText: '',
  isInedibleExpanded: false,
  loggedAt: DateTime(2026, 12, 12, 12),
  today: DateTime(2026, 12, 12),
  mealType: MealType.lunch,
  errors: const {},
);

void main() {
  group('a stock of pieces of 60 g', () {
    InventoryItemEatSheetState counted(
      EatPortion? portion,
      String number, {
      int left = 10,
    }) => _state(
      _eier(left: left),
      portions: const [_stueck, _zweiEier],
      unit: ConsumedUnit.grams,
      portion: portion,
      number: number,
    );

    test('1x "Stück (60 g)" is 1 piece', () {
      final state = counted(_stueck, '1');
      expect(state.pieces, 1);
      expect(state.stockAmount, 1000);
      expect(state.isOverStock, isFalse);
    });

    test('1x "Zwei Eier (120 g)" is 2 pieces, not 1', () {
      final state = counted(_zweiEier, '1');
      expect(state.pieces, 2);
      expect(state.stockAmount, 2000);
      expect(state.isOverStock, isFalse);
    });

    test('120 "Gramm" is the same 2 pieces', () {
      final state = counted(null, '120');
      expect(state.pieces, 2);
      expect(state.stockAmount, 2000);
    });

    test('3x "Zwei Eier" is 6 pieces', () {
      final state = counted(_zweiEier, '3');
      expect(state.pieces, 6);
      expect(state.stockAmount, 6000);
    });

    test('6x "Zwei Eier" is 12 pieces: more than the 10 there, no saving', () {
      final state = counted(_zweiEier, '6');
      expect(state.pieces, 12);
      expect(state.isOverStock, isTrue);
      expect(state.canSubmit, isFalse);
    });

    test('1x "Zwei Eier" with 1 piece left is too much', () {
      final state = counted(_zweiEier, '1', left: 1);
      expect(state.isOverStock, isTrue);
      expect(state.canSubmit, isFalse);
    });

    test('all 10 pieces in grams is not over, 601 g is', () {
      expect(counted(null, '600').isOverStock, isFalse);
      expect(counted(null, '601').isOverStock, isTrue);
    });

    test('an empty number is no amount', () {
      final state = counted(_zweiEier, '');
      expect(state.pieces, isNull);
      expect(state.stockAmount, isNull);
      expect(state.canSubmit, isFalse);
    });
  });

  group('a stock of pieces with no known weight', () {
    InventoryItemEatSheetState counted(String number) => _state(
      _eier(pieceWeight: null),
      portions: const [],
      unit: null,
      portion: null,
      number: number,
    );

    test('the number is the pieces', () {
      final state = counted('2');
      expect(state.pieces, 2);
      expect(state.stockAmount, 2000);
      expect(state.isOverStock, isFalse);
    });

    test('11 of 10 pieces is too much', () {
      expect(counted('11').isOverStock, isTrue);
    });
  });

  group('the plain food "Ei" in pieces, Klein 45 g and Groß 65 g (K108)', () {
    // A plain food names its sizes and the weight of each; a stock of pieces
    // counts only those that are a piece.
    final plainEgg = _eier(pieceWeight: null);
    final egg = plainEgg.copyWith(
      productSnapshot: plainEgg.productSnapshot.copyWith(
        genericFood: const SavedGenericFood(
          id: 'ei',
          unit: InventoryAmountUnit.gram,
          portions: [
            GenericFoodPortion(
              id: 'small',
              name: '1 Stück, klein',
              amount: 45,
              counted: true,
            ),
            GenericFoodPortion(
              id: 'large',
              name: '1 Stück, groß',
              amount: 65,
              counted: true,
            ),
          ],
        ),
      ),
    );
    final offered = eatPortions(
      item: egg,
      learned: const GlobalFoodServingSuggestionSet.empty(),
      names: _names,
      packageSize: null,
      countsPieces: true,
    );

    InventoryItemEatSheetState counted(String name, String number) {
      final portion = offered.portions.firstWhere(
        (portion) => portion.name == name,
      );
      return _state(
        egg,
        portions: offered.portions,
        unit: offered.unit,
        portion: portion,
        number: number,
      );
    }

    test('the list offers "Klein" and "Groß" with their weights', () {
      expect(offered.portions.map((p) => (p.name, p.amount)), [
        ('Klein', 45),
        ('Groß', 65),
      ]);
    });

    test('1x "Groß (65 g)" takes one piece', () {
      final state = counted('Groß', '1');
      expect(state.pieces, 1);
      expect(state.stockAmount, 1000);
      expect(state.isOverStock, isFalse);
    });

    test('1x "Klein (45 g)" takes one piece', () {
      final state = counted('Klein', '1');
      expect(state.pieces, 1);
      expect(state.stockAmount, 1000);
      expect(state.isOverStock, isFalse);
    });

    test('3x "Groß" take three pieces', () {
      final state = counted('Groß', '3');
      expect(state.pieces, 3);
      expect(state.stockAmount, 3000);
    });

    test('11x "Klein" of 10 pieces is too much', () {
      final state = counted('Klein', '11');
      expect(state.isOverStock, isTrue);
      expect(state.canSubmit, isFalse);
    });
  });
}
