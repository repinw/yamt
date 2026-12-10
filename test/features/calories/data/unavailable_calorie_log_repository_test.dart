import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/data/unavailable_calorie_log_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';

void main() {
  test('saving throws, because nothing is stored', () async {
    final loggedAt = DateTime(2026, 2, 25, 9);
    final entry = CalorieEntry.create(
      id: 'entry-1',
      userId: 'user-1',
      name: 'Yogurt',
      mealType: MealType.breakfast,
      consumedAmount: 100,
      consumedUnit: ConsumedUnit.grams,
      per100Kcal: 80,
      per100Protein: 5,
      per100Carbs: 7,
      per100Fat: 3,
      loggedAt: loggedAt,
      createdAt: loggedAt,
      updatedAt: loggedAt,
    );
    const repository = UnavailableCalorieLogRepository();

    await expectLater(repository.saveEntry(entry), throwsStateError);
    await expectLater(
      repository.saveEntryForCurrentUser(entry),
      throwsStateError,
    );
  });
}
