import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/domain/eat_portion.dart';
import 'package:yamt/features/inventory/domain/eat_portions.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/global_food_serving_suggestion.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

// The portion list and the start of the eat page (K105, K110, K108), tested
// on the functions themselves.

const EatPortionNames _names = (
  portion: 'Portion',
  piece: 'Stück',
  package: 'Packung',
  halfPackage: '½ Packung',
  quarterPackage: '¼ Packung',
  decimalSeparator: ',',
);

InventoryItem _item({
  required int left,
  InventoryAmountUnit unit = InventoryAmountUnit.gram,
  double? serving,
}) {
  final scale = unit == InventoryAmountUnit.piece ? 1000 : 1;
  return InventoryItem.create(
    id: 'a',
    name: 'Food',
    entryDate: DateTime.utc(2026, 11),
    storeName: 'Aldi',
    quantity: 1,
    initialAmount: left * scale,
    currentAmount: left * scale,
    amountScale: scale,
    amountUnit: unit,
    servingSize: serving == null ? null : '${serving.round()} g',
    servingQuantity: serving,
    servingQuantityUnit: serving == null ? null : 'g',
    nutrition: const GlobalFoodNutrition(
      qualityStatus: GlobalFoodNutritionQualityStatus.verified,
      per100Kcal: 100,
    ),
  );
}

({ConsumedUnit? unit, List<EatPortion> portions}) _list(
  InventoryItem item, {
  GlobalFoodServingSuggestionSet learned =
      const GlobalFoodServingSuggestionSet.empty(),
  int? packageSize,
  bool countsPieces = false,
}) => eatPortions(
  item: item,
  learned: learned,
  names: _names,
  packageSize: packageSize,
  countsPieces: countsPieces,
);

List<(String, double)> _rows(List<EatPortion> portions) => [
  for (final portion in portions) (portion.name, portion.amount),
];

void main() {
  group('eatPortions', () {
    test('the serving of the product is one portion, in grams', () {
      final result = _list(_item(left: 320, serving: 150));
      expect(result.unit, ConsumedUnit.grams);
      expect(_rows(result.portions), [('Portion', 150.0)]);
    });

    test('my own portions stay, smallest first, among the others', () {
      final result = _list(
        _item(left: 320, serving: 150),
        learned: const GlobalFoodServingSuggestionSet(
          ownPortions: [
            ServingSizeSuggestion(
              amount: 250,
              unit: ConsumedUnit.grams,
              label: 'Schüssel',
            ),
            ServingSizeSuggestion(
              amount: 15,
              unit: ConsumedUnit.grams,
              label: 'Löffel',
            ),
          ],
        ),
      );
      expect(_rows(result.portions), [
        ('Löffel', 15.0),
        ('Portion', 150.0),
        ('Schüssel', 250.0),
      ]);
    });

    test('an own portion of the same amount as another keeps its row, and '
        'the other shows once', () {
      final result = _list(
        _item(left: 320, serving: 150),
        learned: const GlobalFoodServingSuggestionSet(
          ownPortions: [
            ServingSizeSuggestion(
              amount: 150,
              unit: ConsumedUnit.grams,
              label: 'Teller',
            ),
          ],
        ),
      );
      expect(_rows(result.portions), [('Teller', 150.0)]);
    });

    test('a portion in another unit than the food is left out', () {
      final result = _list(
        _item(left: 320),
        learned: const GlobalFoodServingSuggestionSet(
          ownPortions: [
            ServingSizeSuggestion(
              amount: 200,
              unit: ConsumedUnit.milliliters,
              label: 'Glas',
            ),
          ],
        ),
      );
      expect(result.portions, isEmpty);
    });

    test('a package of 500 g gives a quarter, a half and a whole one', () {
      final result = _list(_item(left: 1000), packageSize: 500);
      expect(_rows(result.portions), [
        ('¼ Packung', 125.0),
        ('½ Packung', 250.0),
        ('Packung', 500.0),
      ]);
      expect(result.portions.every((portion) => portion.isPackage), isTrue);
    });

    test('a stock of pieces with a known piece weight offers "Stück"', () {
      final result = _list(
        _item(left: 10, unit: InventoryAmountUnit.piece, serving: 60),
        countsPieces: true,
      );
      expect(result.unit, ConsumedUnit.grams);
      expect(_rows(result.portions), [('Stück', 60.0)]);
    });

    test('a stock of pieces with no weight at all has no unit and no '
        'portion', () {
      final result = _list(
        _item(left: 10, unit: InventoryAmountUnit.piece),
        countsPieces: true,
      );
      expect(result.unit, isNull);
      expect(result.portions, isEmpty);
    });

    test('a piece weight that others learned is the portion "Stück" of a '
        'stock of pieces', () {
      final result = _list(
        _item(left: 10, unit: InventoryAmountUnit.piece),
        countsPieces: true,
        learned: GlobalFoodServingSuggestionSet(
          globalSuggestions: [
            GlobalFoodServingSuggestion(
              id: 's',
              itemKey: 'k',
              amount: 55,
              unit: ConsumedUnit.grams,
              selectionCount: 3,
              uniqueUserCount: 3,
              createdAt: DateTime.utc(2026, 11),
              updatedAt: DateTime.utc(2026, 11),
            ),
          ],
        ),
      );
      expect(_rows(result.portions), [('Stück', 55.0)]);
    });
  });

  group('eatStart', () {
    const klein = EatPortion(name: 'Klein', amount: 90);
    const mittel = EatPortion(name: 'Mittel', amount: 125);
    const pinch = EatPortion(name: 'Prise', amount: 1);

    test('what was eaten last time, counted in its portion', () {
      final start = eatStart(
        portions: [klein, mittel],
        lastEaten: const ServingSizeSuggestion(
          amount: 180,
          unit: ConsumedUnit.grams,
          label: 'Klein',
        ),
        unit: ConsumedUnit.grams,
        maxAmount: 500,
      );
      expect(start.count, 2);
      expect(start.portion, klein);
    });

    test("last time's amount that is no whole number of tenths of its "
        'portion counts in the unit', () {
      final start = eatStart(
        portions: [klein],
        lastEaten: const ServingSizeSuggestion(
          amount: 100,
          unit: ConsumedUnit.grams,
          label: 'Klein',
        ),
        unit: ConsumedUnit.grams,
        maxAmount: 500,
      );
      expect(start.count, 100);
      expect(start.portion, isNull);
    });

    test("last time's amount never goes over what is left", () {
      final start = eatStart(
        portions: [klein],
        lastEaten: const ServingSizeSuggestion(
          amount: 250,
          unit: ConsumedUnit.grams,
        ),
        unit: ConsumedUnit.grams,
        maxAmount: 97,
      );
      expect(start.count, 97);
      expect(start.portion, isNull);
    });

    test('never eaten: 1 of the smallest portion of 5 or more', () {
      final start = eatStart(
        portions: [pinch, klein, mittel],
        lastEaten: null,
        unit: ConsumedUnit.grams,
        maxAmount: 500,
      );
      expect(start.count, 1);
      expect(start.portion, klein);
    });

    test('never eaten: the usual portion comes before the smallest', () {
      final start = eatStart(
        portions: [klein, mittel],
        lastEaten: null,
        unit: ConsumedUnit.grams,
        maxAmount: 500,
        usual: mittel,
      );
      expect(start.portion, mittel);
      expect(start.count, 1);
    });

    test('never eaten, no portion: the whole package in the unit, else 1', () {
      const package = EatPortion(name: 'Packung', amount: 500, isPackage: true);
      final withPackage = eatStart(
        portions: const [],
        lastEaten: null,
        unit: ConsumedUnit.grams,
        maxAmount: 1000,
        package: package,
      );
      expect(withPackage.count, 500);
      expect(withPackage.portion, isNull);
      final nothing = eatStart(
        portions: const [],
        lastEaten: null,
        unit: ConsumedUnit.grams,
        maxAmount: 1000,
      );
      expect(nothing.count, 1);
      expect(nothing.portion, isNull);
    });

    test('a portion bigger than what is left starts with what is left', () {
      final start = eatStart(
        portions: [mittel],
        lastEaten: null,
        unit: ConsumedUnit.grams,
        maxAmount: 97,
      );
      expect(start.count, 97);
      expect(start.portion, isNull);
    });

    test('pieces of an unknown weight (no unit) start with 1', () {
      final start = eatStart(
        portions: const [],
        lastEaten: null,
        unit: null,
        maxAmount: 10,
      );
      expect(start.count, 1);
      expect(start.portion, isNull);
    });
  });
}
