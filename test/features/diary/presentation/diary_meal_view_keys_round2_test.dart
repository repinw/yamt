import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_bar_keys.dart';

import '../acceptance/acceptance_contract.dart';

/// The keys of the second round of #1015 step 2 (M53 to M56): the acceptance
/// tests find the widgets by the keys of their contract; the app must use the
/// very same values. The builder adds `card`, `divider`, `emptyLine`,
/// `openedEaten`, `openedPlanned` and `upArrow` to `DiaryMealBarKeys` and
/// removes `paleImages` (M15 is retired).
void main() {
  test('the keys of the calmer bars have the values of the contract', () {
    expect(DiaryMealBarKeys.card, MealBarKeys.card);
    for (final meal in MealType.values) {
      final name = meal.name;
      expect(DiaryMealBarKeys.divider(meal), MealBarKeys.divider(name));
      expect(DiaryMealBarKeys.emptyLine(meal), MealBarKeys.emptyLine(name));
      expect(DiaryMealBarKeys.openedEaten(meal), MealBarKeys.openedEaten(name));
      expect(
        DiaryMealBarKeys.openedPlanned(meal),
        MealBarKeys.openedPlanned(name),
      );
      expect(DiaryMealBarKeys.upArrow(meal), MealBarKeys.upArrow(name));
    }
  });
}
