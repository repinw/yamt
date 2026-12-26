import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/application/prepared_meal_inventory_math.dart';
import 'package:yamt/features/inventory/application/prepared_meal_mutation_models.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_component.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_pot_weighing.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_rules.dart';

import '../../../helpers/prepared_meal_edit_harness.dart';

// K159 (#1062): the weight of a combined meal that was never weighed is the
// sum of its ingredients.

PreparedMealComponent _in(InventoryAmountUnit unit, int amount) =>
    buildPreparedMealComponent(
      item: gramItem('f$amount${unit.name}', 'Food', grams: 500),
      usedAmount: amount,
      usedUnit: unit,
      nutrition: nutrition,
    );

PreparedMeal _meal(
  List<PreparedMealComponent> components, {
  int? weight,
  bool inPot = false,
  bool inPieces = false,
  bool cooking = false,
  List<String> recipe = const [],
  PreparedMealPotWeighing? weighing,
  int? tare,
}) => mealOf(components).copyWith(
  finalNetWeight: weight,
  inPot: inPot ? true : null,
  servedInPieces: inPieces ? true : null,
  fromCookingMode: cooking ? true : null,
  recipeIngredients: recipe,
  potWeighing: weighing,
  potTareWeight: tare,
);

void main() {
  final grams = [
    _in(InventoryAmountUnit.gram, 80),
    _in(InventoryAmountUnit.gram, 60),
  ];

  group('ingredientsGrams', () {
    test('adds up foods in grams', () {
      expect(_meal(grams).ingredientsGrams, 140);
    });

    test('is null with a food in ml', () {
      final meal = _meal([...grams, _in(InventoryAmountUnit.milliliter, 200)]);
      expect(meal.ingredientsGrams, isNull);
    });

    test('is null with a food in pieces', () {
      final meal = _meal([...grams, _in(InventoryAmountUnit.piece, 1000)]);
      expect(meal.ingredientsGrams, isNull);
    });
  });

  group('hasIngredientsSumWeight', () {
    test('is true for a combined meal that has the sum as its weight', () {
      expect(_meal(grams, weight: 140).hasIngredientsSumWeight, isTrue);
    });

    test('is false when the weight is not the sum', () {
      expect(_meal(grams, weight: 300).hasIngredientsSumWeight, isFalse);
    });

    test('is false with recipe ingredients', () {
      final meal = _meal(grams, weight: 140, recipe: ['80 g Reis']);
      expect(meal.hasIngredientsSumWeight, isFalse);
    });

    test('is false in the pot', () {
      expect(
        _meal(grams, weight: 140, inPot: true).hasIngredientsSumWeight,
        isFalse,
      );
    });

    test('is false in pieces', () {
      // A food in ml gives no sum, so only the pieces rule can say no.
      final meal = _meal([
        ...grams,
        _in(InventoryAmountUnit.milliliter, 200),
      ], inPieces: true);
      expect(meal.hasIngredientsSumWeight, isFalse);
    });

    test('is false from the cooking mode', () {
      expect(
        _meal(grams, weight: 140, cooking: true).hasIngredientsSumWeight,
        isFalse,
      );
    });

    test('is false once a weighing was made', () {
      final meal = _meal(
        grams,
        weight: 140,
        weighing: PreparedMealPotWeighing(
          netWeight: 140,
          weighedAt: editedAt,
          remainingPortions: 1,
        ),
      );
      expect(meal.hasIngredientsSumWeight, isFalse);
    });

    test('is false with a pot weight', () {
      expect(
        _meal(grams, weight: 140, tare: 500).hasIngredientsSumWeight,
        isFalse,
      );
    });

    test('counts no weight as the sum while a food is in ml', () {
      final meal = _meal([...grams, _in(InventoryAmountUnit.milliliter, 200)]);
      expect(meal.hasIngredientsSumWeight, isTrue);
    });
  });

  group('withComponents', () {
    final more = [...grams, _in(InventoryAmountUnit.gram, 30)];

    test('moves a summed weight to the new sum', () {
      final meal = _meal(grams, weight: 140).withComponents(more, editedAt);
      expect(meal.finalNetWeight, 170);
    });

    test('keeps a weighed weight', () {
      final meal = _meal(
        grams,
        weight: 300,
        tare: 500,
      ).withComponents(more, editedAt);
      expect(meal.finalNetWeight, 300);
    });
  });
}
