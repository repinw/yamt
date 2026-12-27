import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/application/prepared_meal_edit.dart';
import 'package:yamt/features/inventory/application/'
    'prepared_meal_mutation_models.dart';
import 'package:yamt/features/inventory/domain/eat_meal_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_rules.dart';

import '../../../helpers/prepared_meal_edit_harness.dart';

// K160 (#1062): the weight the table of the meal editor shows is the weight
// the saved meal has.

final InventoryItem _rice = gramItem('reis', 'Reis', grams: 1000);
final InventoryItem _butter = gramItem('butter', 'Butter', grams: 1000);

/// "Reis" 80 g and "Butter" 60 g (the sum is 140 g), 1 portion.
PreparedMeal _meal({
  int portions = 1,
  num? left,
  int? weight,
  int? tare,
  bool inPot = false,
  bool inPieces = false,
}) => mealOf([componentOf(_rice, 80), componentOf(_butter, 60)]).copyWith(
  totalPortions: portions,
  remainingPortions: left ?? portions,
  finalNetWeight: weight,
  potTareWeight: tare,
  inPot: inPot ? true : null,
  servedInPieces: inPieces ? true : null,
);

/// "Gewicht ändern": the weight of the whole meal changes with it.
PreparedMeal _weighed(PreparedMeal meal, int grams, num portions) =>
    meal.withWeightLeft(grams, portions, editedAt);

/// The pot weighed on the eat page: the weight from "Gekocht" stays.
PreparedMeal _potWeighed(PreparedMeal meal, int grams) =>
    meal.withFoodWeighed(grams, editedAt);

/// The weight of the whole meal that a saved meal has: a weighing of the
/// food left counts for all portions, otherwise the weight from "Gekocht".
double? _wholeWeight(PreparedMeal meal) {
  final weighing = meal.potWeighing;
  return weighing == null
      ? meal.finalNetWeight?.toDouble()
      : weighing.netWeight * meal.totalPortions / weighing.remainingPortions;
}

PreparedMeal _saved(PreparedMeal meal, int portions) =>
    buildPreparedMealEditResult(
      currentMeal: meal,
      currentItems: [_rice, _butter],
      now: editedAt,
      name: meal.name,
      imageChanged: false,
      imageAssetId: null,
      totalPortions: portions,
      inputs: const [
        PreparedMealItemInput(itemId: 'reis', usedAmount: 80),
        PreparedMealItemInput(itemId: 'butter', usedAmount: 60),
      ],
    ).preparedMeal;

void main() {
  group('editedWholeWeight', () {
    test('a pot weighed to exactly the sum keeps it with new portions', () {
      final meal = _meal(weight: 140, tare: 500);

      expect(meal.editedWholeWeight(1), 140);
      expect(meal.editedWholeWeight(3), 140);
    });

    test('a weighing with every portion left, then new portions: the weight '
        'of the meal', () {
      final meal = _weighed(_meal(portions: 2, weight: 140), 300, 2);

      expect(meal.editedWholeWeight(2), 300);
      expect(meal.editedWholeWeight(4), 300);
    });

    test('portions eaten, no later weighing: the weight from "Gekocht"', () {
      final meal = _meal(portions: 4, left: 3, weight: 800, tare: 500);

      expect(meal.editedWholeWeight(4), 800);
      expect(meal.editedWholeWeight(6), 800);
    });

    test('portions eaten, then a weighing of the food left', () {
      final meal = _potWeighed(
        _meal(portions: 4, left: 2, weight: 800, tare: 500),
        300,
      );

      expect(meal.finalNetWeight, 800, reason: 'the weighing leaves it');
      expect(meal.editedWholeWeight(4), 600);
      // New portions void the weighing: the weight from "Gekocht" counts.
      expect(meal.editedWholeWeight(6), 800);
    });

    test('a weighing on the eat page with every portion left: it counts, '
        'also with new portions', () {
      final meal = _potWeighed(_meal(portions: 2, weight: 140, tare: 500), 300);

      expect(meal.editedWholeWeight(2), 300);
      expect(meal.editedWholeWeight(4), 300);
    });

    test('half of the food eaten: the weight is not derived from the '
        'rounded food left', () {
      final meal = _meal(left: 0.5, weight: 401, tare: 500);

      expect(meal.editedWholeWeight(1), 401);
    });

    test('nothing left: the weight from "Gekocht"', () {
      final meal = _meal(left: 0, weight: 800, tare: 500);

      expect(meal.editedWholeWeight(1), 800);
    });

    test('no weight: pieces, still in the pot, none', () {
      expect(_meal(inPieces: true).editedWholeWeight(2), isNull);
      expect(_meal(inPot: true).editedWholeWeight(2), isNull);
      expect(_meal(tare: 500).editedWholeWeight(2), isNull);
    });

    test('never weighed (the weight is the sum): null, the sum counts', () {
      expect(_meal(weight: 140).editedWholeWeight(1), isNull);
      expect(_meal(weight: 140).editedWholeWeight(2), isNull);
    });
  });

  group('withTotalPortions and consumedPortions', () {
    test('what was eaten stays eaten', () {
      final meal = _meal(portions: 4, left: 3);

      expect(meal.consumedPortions, 1);
      final more = meal.withTotalPortions(6);
      expect(more.totalPortions, 6);
      expect(more.remainingPortions, 5);
      expect(more.consumedPortions, 1);
    });

    test('half a portion eaten counts as eaten', () {
      final meal = _meal(left: 0.5);

      expect(meal.consumedPortions, 0.5);
      expect(meal.withTotalPortions(2).remainingPortions, 1.5);
    });

    test('never negative', () {
      expect(_meal(portions: 2, left: 3).consumedPortions, 0);
    });

    test('every portion there: a weighing stays with the new portions, '
        'scaled like "Anders teilen"', () {
      final meal = _weighed(_meal(portions: 2, weight: 140), 300, 2);

      expect(meal.withTotalPortions(2).potWeighing, isNotNull);
      final more = meal.withTotalPortions(3).potWeighing;
      expect(more?.netWeight, 300);
      expect(more?.remainingPortions, 3);
    });

    test('portions eaten and a changed total: the weighing is voided', () {
      final meal = _potWeighed(_meal(portions: 4, left: 2, weight: 800), 300);

      expect(meal.withTotalPortions(4).potWeighing, isNotNull);
      expect(meal.withTotalPortions(6).potWeighing, isNull);
    });
  });

  group('EatMealNutrition.combine with the weight of the meal', () {
    const rice = (
      eaten: NutritionFacts(kcal: 280),
      amount: 80.0,
      unit: ConsumedUnit.grams,
    );
    const milk = (
      eaten: NutritionFacts(kcal: 128),
      amount: 200.0,
      unit: ConsumedUnit.milliliters,
    );
    const egg = (
      eaten: NutritionFacts(kcal: 70),
      amount: 0.0,
      unit: ConsumedUnit.grams,
    );

    test('the weight is the amount, whatever the foods say', () {
      final meal = EatMealNutrition.combine(const [rice, milk], grams: 200);

      expect(meal.amounts, {ConsumedUnit.grams: 200});
      expect(meal.per100?.kcal, 204);
    });

    test('a food in ml has no per 100 without the weight, with it it has', () {
      expect(EatMealNutrition.combine(const [rice, milk]).per100, isNull);
      expect(
        EatMealNutrition.combine(const [rice, milk], grams: 100).per100?.kcal,
        408,
      );
    });

    test('a food in pieces, without an amount, does not hide the per 100', () {
      expect(EatMealNutrition.combine(const [rice, egg]).per100, isNull);
      final meal = EatMealNutrition.combine(const [rice, egg], grams: 200);

      expect(meal.total.kcal, 350);
      expect(meal.per100?.kcal, 175);
    });

    test('without a weight it adds up as before', () {
      final meal = EatMealNutrition.combine(const [rice]);

      expect(meal.amounts, {ConsumedUnit.grams: 80});
      expect(meal.per100?.kcal, 350);
    });
  });

  group('the editor and the save count the same weight', () {
    final cases = <String, ({PreparedMeal meal, int portions})>{
      'a pot weighed to the sum, 3 portions': (
        meal: _meal(weight: 140, tare: 500),
        portions: 3,
      ),
      'a weighing, all portions left, 4 portions': (
        meal: _weighed(_meal(portions: 2, weight: 140), 300, 2),
        portions: 4,
      ),
      'a weighing, the same portions': (
        meal: _weighed(_meal(portions: 2, weight: 140), 300, 2),
        portions: 2,
      ),
      'portions eaten, no weighing, 6 portions': (
        meal: _meal(portions: 4, left: 3, weight: 800, tare: 500),
        portions: 6,
      ),
      'portions eaten, then a weighing, 6 portions': (
        meal: _potWeighed(
          _meal(portions: 4, left: 2, weight: 800, tare: 500),
          300,
        ),
        portions: 6,
      ),
      'portions eaten, then a weighing, the same portions': (
        meal: _potWeighed(
          _meal(portions: 4, left: 2, weight: 800, tare: 500),
          300,
        ),
        portions: 4,
      ),
      'nothing left': (
        meal: _meal(left: 0, weight: 800, tare: 500),
        portions: 1,
      ),
      'a weighing on the eat page, all 4 portions there, 2 portions': (
        meal: _potWeighed(_meal(portions: 4, weight: 800, tare: 500), 300),
        portions: 2,
      ),
      'half eaten, 401 g': (
        meal: _meal(left: 0.5, weight: 401, tare: 500),
        portions: 1,
      ),
      'half a portion eaten': (
        meal: _meal(left: 0.5, weight: 400, tare: 500),
        portions: 2,
      ),
    };

    for (final MapEntry(key: name, value: c) in cases.entries) {
      test(name, () {
        final saved = _saved(c.meal, c.portions);

        expect(c.meal.editedWholeWeight(c.portions), _wholeWeight(saved));
      });
    }

    test('weighed to exactly the sum, new portions: it stays weighed', () {
      final meal = _weighed(_meal(weight: 140), 140, 1);

      final saved = _saved(meal, 2);

      expect(saved.hasIngredientsSumWeight, isFalse);
      expect(saved.potWeighing, isNotNull);
      // A second edit that changes only an ingredient keeps the weight.
      expect(saved.editedWholeWeight(2), 140);
    });

    test('never weighed: no weight of its own, the sum follows', () {
      final saved = _saved(_meal(weight: 140), 2);

      expect(_meal(weight: 140).editedWholeWeight(2), isNull);
      expect(saved.finalNetWeight, 140);
      expect(saved.hasIngredientsSumWeight, isTrue);
    });
  });
}
