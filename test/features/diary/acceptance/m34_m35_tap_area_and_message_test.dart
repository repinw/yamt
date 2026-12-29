// M34 and M35 of lib/features/diary/CRITERIA.md (#1015 step 2): the tap area
// of the image row, and a message on the meal page that must not cover
// "Hinzufügen".
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/widgets/app_snack_bar_card.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meals_section_keys.dart';

import 'acceptance_harness.dart';
import 'meal_views_harness.dart';
import 'tile_edit_harness.dart';

void main() {
  group('M34', () {
    testWidgets('M34: the image row is at least 48 dp high; heading and bar '
        'do not overlap its tap area', (tester) async {
      final harness = await mealDay(
        eaten: [
          food('e1', 'Putenbrust', MealType.lunch, kcal: 200),
          food('e2', 'Reis', MealType.lunch, kcal: 100),
        ],
        view: FoodListView.bars,
      );
      await harness.pumpDiary(tester);

      final row = tester.getRect(find.byKey(MealBarKeys.imageRow('lunch')));
      final heading = tester.getRect(find.byKey(MealBarKeys.heading('lunch')));
      final bar = tester.getRect(find.byKey(MealBarKeys.bar('lunch')));

      expect(row.height, greaterThanOrEqualTo(48));
      expect(row.overlaps(heading), isFalse, reason: 'heading $heading');
      expect(row.overlaps(bar), isFalse, reason: 'bar $bar');
    });

    testWidgets('M34: a tap at the top and at the bottom edge of the row '
        'opens it, and its first line closes it again', (tester) async {
      final harness = await mealDay(
        eaten: [food('e1', 'Putenbrust', MealType.lunch, kcal: 200)],
        view: FoodListView.bars,
      );
      await harness.pumpDiary(tester);
      await tester.ensureVisible(find.byKey(MealBarKeys.imageRow('lunch')));
      await settle(tester);
      final row = tester.getRect(find.byKey(MealBarKeys.imageRow('lunch')));
      final entry = find.byKey(DiaryMealsSectionKeys.entryTile('e1'));

      for (final y in [row.top + 2, row.bottom - 2]) {
        await tester.tapAt(Offset(row.center.dx, y));
        await settle(tester);
        expect(entry, findsOneWidget, reason: 'a tap at $y opens the row');
        // The image row is gone now; the first line closes it (M56).
        await closeOpened(tester, 'lunch');
        expect(entry, findsNothing, reason: 'and closes it again');
      }
    });
  });

  group('M35', () {
    testWidgets('M35: ticking off a planned entry on the meal page shows a '
        'message, and "Hinzufügen" stays visible and tappable', (tester) async {
      final harness = await mealDay(
        eaten: [food('e1', 'Putenbrust', MealType.lunch, kcal: 200)],
        planned: [food('p1', 'Skyr', MealType.lunch, kcal: 100)],
        view: FoodListView.bars,
      );
      await harness.pumpHome(tester, signedIn: true);
      await tester.ensureVisible(find.byKey(MealBarKeys.heading('lunch')));
      await settle(tester);
      await tester.tap(find.byKey(MealBarKeys.heading('lunch')));
      await settle(tester);

      await tester.ensureVisible(
        find.byKey(DiaryMealsSectionKeys.planAcceptButton('p1')),
      );
      await tester.tap(
        find.byKey(DiaryMealsSectionKeys.planAcceptButton('p1')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      // The message rises from behind the bar first.
      await tester.pump(const Duration(seconds: 1));

      final message = find.byType(AppSnackBarCard);
      expect(message, findsOneWidget, reason: 'the app shows a message');
      final add = find.byKey(MealPageKeys.addButton);
      expect(add.hitTestable(), findsOneWidget, reason: 'it can be tapped');
      expect(
        tester.getRect(add).overlaps(tester.getRect(message)),
        isFalse,
        reason: 'the message does not cover "Hinzufügen"',
      );
    });
  });
}
