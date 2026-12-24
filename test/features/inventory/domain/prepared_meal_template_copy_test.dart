import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_component.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_template_copy.dart';

import '../../../support/prepared_meal_test_data.dart';

void main() {
  test('a template has every portion left and was never eaten', () {
    final meal = PreparedMeal(
      id: 'chili',
      name: ' Chili ',
      totalPortions: 4,
      remainingPortions: 1,
      totalKcal: 2000,
      totalProtein: 100,
      totalCarbs: 200,
      totalFat: 80,
      createdAt: DateTime(2026, 10, 7),
      updatedAt: DateTime(2026, 10, 7),
      lastEatenAt: DateTime(2026, 10, 8),
      components: const <PreparedMealComponent>[],
    );
    final now = DateTime(2026, 10, 9);

    final template = meal.asTemplate(id: 'template-1', now: now);

    expect(template.id, 'template-1');
    expect(template.name, 'Chili');
    expect(template.remainingPortions, 4);
    expect(template.lastEatenAt, isNull);
    expect(template.createdAt, now);
  });

  test('K101: a template of a meal from the cooking mode does not carry '
      'the mark, so a meal combined from it never reads "Gekocht"', () {
    final meal = preparedMealTestData().copyWith(fromCookingMode: true);
    expect(meal.fromCookingMode, isTrue);

    final template = meal.asTemplate(id: 'template-1', now: DateTime(2026, 10));

    expect(template.fromCookingMode, isNot(isTrue));
  });

  group('canBeTemplate', () {
    test('a meal with a name, an ingredient and a portion can', () {
      final meal = preparedMealTestData(name: ' Reispfanne ', totalPortions: 1);

      expect(meal.components, isNotEmpty);
      expect(meal.canBeTemplate, isTrue);
    });

    test('a meal with a blank name cannot', () {
      expect(preparedMealTestData(name: '  ').canBeTemplate, isFalse);
    });

    test('a meal without ingredients cannot', () {
      final meal = preparedMealTestData().copyWith(components: const []);

      expect(meal.canBeTemplate, isFalse);
    });

    test('a meal without portions cannot', () {
      final meal = preparedMealTestData(totalPortions: 0, remainingPortions: 0);

      expect(meal.canBeTemplate, isFalse);
    });
  });
}
