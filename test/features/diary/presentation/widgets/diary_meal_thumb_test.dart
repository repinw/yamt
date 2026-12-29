import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/diary/domain/diary_meal_section.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_thumb.dart';

const _frameKey = Key('frame');

void main() {
  const entry = DiaryMealEntry(
    id: 'food_1',
    mealType: MealType.breakfast,
    name: 'Haferflocken',
    totalKcal: 200,
    totalProtein: 10,
    totalCarbs: 30,
    totalFat: 5,
  );

  Widget buildTestWidget() {
    return ProviderScope(
      child: MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              key: _frameKey,
              width: 60,
              height: 36,
              child: MealThumb(entry: entry),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('MealThumb fills its frame and falls back to the initial', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestWidget());

    expect(
      tester.getSize(find.byType(MealThumb)),
      tester.getSize(find.byKey(_frameKey)),
    );
    expect(find.text('H'), findsOneWidget);
  });
}
