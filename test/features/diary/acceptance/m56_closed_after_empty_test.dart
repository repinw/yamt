// M54 and M56 together (review finding after the second round of #1015 step
// 2): a meal time that was opened, lost its only entry (it is the one line of
// M54) and gets a food again shows closed, with its image row; it does not
// come back opened.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/application/calorie_entry_saver.dart';
import 'package:yamt/features/inventory/application/inventory_entry_delete_service.dart';

import 'acceptance_harness.dart';
import 'meal_views_harness.dart';

void main() {
  testWidgets('M56: "Frühstück" opened, its only entry deleted (one line), a '
      'food added again: it shows closed with its image row', (tester) async {
    final harness = await mealDay(
      eaten: [food('b1', 'Müsli', MealType.breakfast, kcal: 200, hour: 8)],
      view: FoodListView.bars,
    );
    await harness.pumpDiary(tester);
    await tapImageRow(tester, 'breakfast');
    expect(
      find.byKey(MealBarKeys.openedEaten('breakfast')),
      findsOneWidget,
      reason: 'setup: it is open',
    );

    // Through the app's own services, as the delete and the eat flows do.
    final gone = harness.log.entries.firstWhere((entry) => entry.id == 'b1');
    await tester.runAsync(
      () => harness.container
          .read(inventoryEntryDeleteServiceProvider)
          .delete(gone, restoreToInventory: false),
    );
    await settle(tester);
    expect(
      find.byKey(MealBarKeys.emptyLine('breakfast')),
      findsOneWidget,
      reason: 'setup: the one line of an empty meal time (M54)',
    );

    await tester.runAsync(
      () => harness.container.read(calorieEntrySaverProvider)(
        food('b2', 'Brot', MealType.breakfast, kcal: 150, hour: 9),
      ),
    );
    await settle(tester);

    expect(
      find.byKey(MealBarKeys.imageRow('breakfast')),
      findsOneWidget,
      reason: 'closed: its image row stands there',
    );
    expect(find.byKey(MealBarKeys.openedEaten('breakfast')), findsNothing);
    expect(find.byKey(MealBarKeys.emptyLine('breakfast')), findsNothing);
  });
}
