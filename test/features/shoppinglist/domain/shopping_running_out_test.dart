import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_running_out.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_suggestion.dart';

void main() {
  test('GP16: "Geht aus" puts a plan without a meal before breakfast of its '
      'day', () {
    final wednesday = DateTime(2026, 12, 23);
    ShoppingSuggestion planned(String name, int day, MealType? mealType) =>
        ShoppingSuggestion(
          name: name,
          plannedFor: (day: DateTime(2026, 12, day), mealType: mealType),
        );

    final tiles = shoppingRunningOut(const [], [
      planned('Eier', 24, MealType.breakfast),
      planned('Milch', 23, MealType.breakfast),
      planned('Reis', 24, null),
    ], today: wednesday);

    expect(tiles.map((tile) => tile.name), ['Milch', 'Reis', 'Eier']);
  });
}
