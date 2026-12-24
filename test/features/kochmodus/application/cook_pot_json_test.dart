import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/kitchen_utensils/domain/kitchen_utensil.dart';

import '../../../support/prepared_meal_test_data.dart';

void main() {
  group('KitchenUtensil.lastCookedAt', () {
    final made = DateTime.utc(2026, 1, 1);
    KitchenUtensil utensil({DateTime? cookedAt}) => KitchenUtensil(
      id: 'pot',
      name: 'Topf',
      weightGrams: 800,
      createdAt: made,
      updatedAt: made,
      lastCookedAt: cookedAt,
    );

    test('an old document without it is read, as never used', () {
      final json = utensil().toJson()..remove('last_cooked_at');

      expect(KitchenUtensil.fromJson(json).lastCookedAt, isNull);
    });

    test('a utensil never used writes no key', () {
      expect(utensil().toJson().containsKey('last_cooked_at'), isFalse);
    });

    test('it survives toJson and fromJson', () {
      final at = DateTime.utc(2026, 12, 24, 18, 30);

      final back = KitchenUtensil.fromJson(utensil(cookedAt: at).toJson());

      expect(back.lastCookedAt, at);
      expect(back, utensil(cookedAt: at));
    });

    test('copyWith keeps it and a later one replaces it', () {
      final at = DateTime.utc(2026, 12, 24);
      final later = DateTime.utc(2026, 12, 25);

      expect(utensil(cookedAt: at).copyWith(weightGrams: 900).lastCookedAt, at);
      expect(
        utensil(cookedAt: at).copyWith(lastCookedAt: later).lastCookedAt,
        later,
      );
    });
  });

  group('PreparedMeal.fromCookingMode', () {
    test('an old document without it is read, as not from the mode', () {
      final json = preparedMealTestData().toJson()..remove('from_cooking_mode');

      expect(PreparedMeal.fromJson(json).fromCookingMode, isNull);
    });

    test('a meal not from the mode writes no key', () {
      expect(
        preparedMealTestData().toJson().containsKey('from_cooking_mode'),
        isFalse,
      );
    });

    test('it survives toJson and fromJson', () {
      final meal = preparedMealTestData().copyWith(fromCookingMode: true);

      final back = PreparedMeal.fromJson(meal.toJson());

      expect(back.fromCookingMode, isTrue);
      expect(back, meal);
    });

    test('copyWith of another field keeps it', () {
      final meal = preparedMealTestData().copyWith(fromCookingMode: true);

      expect(meal.copyWith(remainingPortions: 1).fromCookingMode, isTrue);
    });
  });
}
