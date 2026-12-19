import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';

void main() {
  group('NutritionFacts.plus', () {
    test('adds every nutrient that both sides know', () {
      const a = NutritionFacts(
        kcal: 100,
        fat: 1,
        saturatedFat: 0.5,
        polyunsaturatedFat: 0.2,
        carbs: 20,
        sugar: 4,
        fiber: 2,
        protein: 5,
        salt: 0.1,
      );
      const b = NutritionFacts(
        kcal: 50,
        fat: 2,
        saturatedFat: 1,
        polyunsaturatedFat: 0.3,
        carbs: 10,
        sugar: 1,
        fiber: 1,
        protein: 7,
        salt: 0.4,
      );

      final sum = a.plus(b);

      expect(sum.kcal, 150);
      expect(sum.fat, 3);
      expect(sum.saturatedFat, 1.5);
      expect(sum.polyunsaturatedFat, closeTo(0.5, 1e-9));
      expect(sum.carbs, 30);
      expect(sum.sugar, 5);
      expect(sum.fiber, 3);
      expect(sum.protein, 12);
      expect(sum.salt, closeTo(0.5, 1e-9));
    });

    test('a nutrient that only one side knows keeps its value', () {
      const a = NutritionFacts(kcal: 100, protein: 5);
      const b = NutritionFacts(kcal: 50, fat: 2);

      final sum = a.plus(b);

      expect(sum.kcal, 150);
      expect(sum.protein, 5);
      expect(sum.fat, 2);
    });

    test('a nutrient that neither side knows stays unknown', () {
      const a = NutritionFacts(kcal: 100);

      final sum = a.plus(const NutritionFacts(kcal: 1));

      expect(sum.sugar, isNull);
      expect(sum.salt, isNull);
      expect(sum.protein, isNull);
    });

    test('empty facts are the identity', () {
      const a = NutritionFacts(kcal: 100, fat: 3);

      final sum = const NutritionFacts().plus(a);

      expect(sum.kcal, 100);
      expect(sum.fat, 3);
      expect(sum.carbs, isNull);
    });
  });
}
