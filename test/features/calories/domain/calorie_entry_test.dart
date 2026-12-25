import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_nutrient_details.dart';

void main() {
  test('create calculates totals from per100 and consumed amount', () {
    final entry = CalorieEntry.create(
      id: 'entry-1',
      userId: 'user-1',
      name: 'Skyr',
      mealType: MealType.breakfast,
      consumedAmount: 250,
      consumedUnit: ConsumedUnit.grams,
      per100Kcal: 62,
      per100Protein: 11,
      per100Carbs: 4,
      per100Fat: 0.2,
      loggedAt: DateTime(2026, 2, 25, 9),
      createdAt: DateTime(2026, 2, 25, 9),
      updatedAt: DateTime(2026, 2, 25, 9),
    );

    expect(entry.totalKcal, closeTo(155, 0.0001));
    expect(entry.totalProtein, closeTo(27.5, 0.0001));
    expect(entry.totalCarbs, closeTo(10, 0.0001));
    expect(entry.totalFat, closeTo(0.5, 0.0001));
    expect(entry.isValid, isTrue);
  });

  test('recalculateTotals updates derived values', () {
    final base = CalorieEntry.create(
      id: 'entry-2',
      userId: 'user-1',
      name: 'Oats',
      mealType: MealType.breakfast,
      consumedAmount: 100,
      consumedUnit: ConsumedUnit.grams,
      per100Kcal: 350,
      per100Protein: 12,
      per100Carbs: 55,
      per100Fat: 7,
      loggedAt: DateTime(2026, 2, 25, 9),
      createdAt: DateTime(2026, 2, 25, 9),
      updatedAt: DateTime(2026, 2, 25, 9),
    );

    final updated = base
        .copyWith(consumedAmount: 60, per100Kcal: 380)
        .recalculateTotals(updatedAt: DateTime(2026, 2, 25, 10));

    expect(updated.totalKcal, closeTo(228, 0.0001));
    expect(updated.totalProtein, closeTo(7.2, 0.0001));
    expect(updated.totalCarbs, closeTo(33, 0.0001));
    expect(updated.totalFat, closeTo(4.2, 0.0001));
    expect(updated.updatedAt, DateTime(2026, 2, 25, 10));
  });

  test('json conversion keeps persisted values stable', () {
    final original = CalorieEntry.create(
      id: 'entry-3',
      userId: 'user-1',
      name: 'Apple',
      brand: 'Bio',
      imageUrl: 'https://images.example.com/apple.jpg',
      imageAssetId: 'asset-1',
      sourceInventoryItemId: 'inventory-1',
      sourceInventoryAmountToRestore: 150,
      mealType: MealType.snack,
      consumedAmount: 150,
      consumedUnit: ConsumedUnit.grams,
      per100Kcal: 52,
      per100Protein: 0.3,
      per100Carbs: 14,
      per100Fat: 0.2,
      loggedAt: DateTime(2026, 2, 25, 15),
      createdAt: DateTime(2026, 2, 25, 15),
      updatedAt: DateTime(2026, 2, 25, 15),
    );

    final decoded = CalorieEntry.fromJson(original.toJson());

    expect(decoded.id, original.id);
    expect(decoded.userId, original.userId);
    expect(decoded.name, original.name);
    expect(decoded.brand, original.brand);
    expect(decoded.imageUrl, original.imageUrl);
    expect(decoded.imageAssetId, original.imageAssetId);
    expect(decoded.sourceInventoryItemId, original.sourceInventoryItemId);
    expect(
      decoded.sourceInventoryAmountToRestore,
      original.sourceInventoryAmountToRestore,
    );
    expect(decoded.mealType, original.mealType);
    expect(decoded.consumedAmount, original.consumedAmount);
    expect(decoded.consumedUnit, original.consumedUnit);
    expect(decoded.totalKcal, closeTo(original.totalKcal, 0.0001));
  });

  group('copyWith nutrientDetails', () {
    final withDetails = CalorieEntry.create(
      id: 'entry-3',
      userId: 'user-1',
      name: 'Skyr mit Hafer',
      mealType: MealType.lunch,
      consumedAmount: 100,
      consumedUnit: ConsumedUnit.grams,
      per100Kcal: 248,
      per100Protein: 17.5,
      per100Carbs: 33.5,
      per100Fat: 3.7,
      nutrientDetails: const CalorieNutrientDetails(
        per100Sugar: 4.5,
        per100Fiber: 5,
        atLeast: {Nutrient.fiber},
      ),
      loggedAt: DateTime(2026, 2, 25, 12),
      createdAt: DateTime(2026, 2, 25, 12),
      updatedAt: DateTime(2026, 2, 25, 12),
    );

    test('keeps the details and their minimums when not named', () {
      final renamed = withDetails.copyWith(name: 'Mittagessen');

      expect(renamed.nutrientDetails?.per100Sugar, 4.5);
      expect(renamed.nutrientDetails?.atLeast, {Nutrient.fiber});
    });

    test('clears the details when set to null', () {
      expect(
        withDetails.copyWith(nutrientDetails: null).nutrientDetails,
        isNull,
      );
    });
  });
}
