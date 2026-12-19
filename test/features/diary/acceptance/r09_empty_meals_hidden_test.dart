// R9 of lib/features/diary/CRITERIA.md: empty meal times stay hidden in the
// view "Liste" of "Essensliste". Since #1015 step 2 a new install shows
// "Balken" (M3), which shows every meal time (M6), so this test sets "Liste".
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';

import 'acceptance_harness.dart';
import 'meal_views_harness.dart';

void main() {
  testWidgets('R9: meal times without entries show no header', (tester) async {
    final harness = await mealDay(
      eaten: [
        food('lunch', 'Nudeln', MealType.lunch, kcal: 700),
        food('dinner', 'Suppe', MealType.dinner, kcal: 400, hour: 19),
      ],
      view: FoodListView.list,
    );
    await harness.pumpDiary(tester);

    expect(find.text('Mittagessen'), findsOneWidget);
    expect(find.text('Abendessen'), findsOneWidget);
    expect(find.text('Frühstück'), findsNothing);
    expect(find.text('Snack'), findsNothing);
    expect(find.text('Snacks'), findsNothing);
  });
}
