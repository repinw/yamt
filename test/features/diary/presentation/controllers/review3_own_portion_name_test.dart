import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_entry_details_own_portions.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_entry_details_state.dart';

// Review 3 of #1062, R4: one portion name written two ways is one portion.

void main() {
  test('R4: "Schüssel" 250 and then "schüssel" 300 leave one own portion, '
      'the last one', () {
    final at = DateTime(2026, 12, 13, 8);
    final entry = CalorieEntry.create(
      id: 'e',
      userId: 'u',
      name: 'Skyr',
      mealType: MealType.breakfast,
      consumedAmount: 250,
      consumedUnit: ConsumedUnit.grams,
      per100Kcal: 60,
      per100Protein: 10,
      per100Carbs: 4,
      per100Fat: 0,
      loggedAt: at,
      createdAt: at,
      updatedAt: at,
    );
    final state = DiaryEntryDetailsState.stored(
      entry,
      at,
    ).withOwnPortion('Schüssel', 250).withOwnPortion('schüssel', 300);

    final own = state.food!.ownPortions;
    expect(own, hasLength(1));
    expect(own.single.amount, 300);
  });

  test('R4: a trailing blank does not make a second portion', () {
    final at = DateTime(2026, 12, 13, 8);
    final entry = CalorieEntry.create(
      id: 'e',
      userId: 'u',
      name: 'Skyr',
      mealType: MealType.breakfast,
      consumedAmount: 250,
      consumedUnit: ConsumedUnit.grams,
      per100Kcal: 60,
      per100Protein: 10,
      per100Carbs: 4,
      per100Fat: 0,
      loggedAt: at,
      createdAt: at,
      updatedAt: at,
    );
    final state = DiaryEntryDetailsState.stored(
      entry,
      at,
    ).withOwnPortion('Schüssel', 250).withOwnPortion('Schüssel ', 300);

    expect(state.food!.ownPortions, hasLength(1));
  });
}
