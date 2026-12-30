// Acceptance tests of dragging a row to a meal (#1061, GP5, GP6, GP9, GP10 and
// GP11 in lib/features/diary/CRITERIA.md).
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_dashboard_edit_controller.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_meal_kcals_provider.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_row_drag/diary_draggable_row.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_row_drag/diary_meal_drop_zone.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_row_drag/diary_row_drag_copy.dart';

import '../../../helpers/food_snack_bar_test_utils.dart';
import 'acceptance_harness.dart';
import 'entry_macro_line_harness.dart' show germanLinesIn;
import 'meal_views_harness.dart';
import 'open_plans_harness.dart';

Finder _zone(MealType meal) => find.byWidgetPredicate(
  (widget) => widget is DiaryMealDropZone && widget.meal == meal,
);

Finder _frame(MealType meal) => find.byKey(DiaryMealDropZone.frameKey(meal));

/// The words on the copy under the finger.
String _hint(WidgetTester tester) => textUnder(
  tester,
  find.descendant(
    of: find.byKey(DiaryRowDragCopy.key),
    matching: find.byKey(DiaryDraggableRow.hintKey),
  ),
);

bool _isEditing(DiaryAcceptanceHarness harness) =>
    harness.container.read(diaryDashboardEditControllerProvider);

void main() {
  setUpAll(loadRealFonts);

  for (final view in [FoodListView.list, FoodListView.bars]) {
    testWidgets('GP5, GP6: a plan dragged to "Abendessen" belongs to it and '
        'stays planned (${view.name})', (tester) async {
      final harness = await mealDay(
        eaten: [apple()],
        planned: [openLasagne()],
        view: view,
      );
      await harness.pumpDiary(tester);
      final gesture = await lift(tester, planRow('lasagne'));
      expect(find.byKey(DiaryRowDragCopy.key), findsOneWidget);
      expect(find.byKey(DiaryDraggableRow.placeKey('lasagne')), findsOneWidget);
      await dragOver(tester, gesture, _zone(MealType.dinner));
      expect(_frame(MealType.dinner), findsOneWidget);
      expect(_hint(tester), 'Loslassen: Für Abendessen planen');
      await letGo(tester, gesture);

      expect(openPlansSection, findsNothing);
      expect(storedPlan(harness, 'lasagne').mealOrNone, MealType.dinner);
      expectFoodSnackBar(
        tester,
        'Lasagne zum Abendessen verschoben',
        'Lasagne',
      );
      expect(_isEditing(harness), isFalse);
      if (view == FoodListView.bars) {
        expect(
          textUnder(tester, find.byKey(MealBarKeys.barNumber('dinner'))),
          startsWith('105 / '),
        );
        expect(find.byKey(MealBarKeys.barPlanned('dinner')), findsOneWidget);
        expect(find.byKey(MealBarKeys.imageFrame('lasagne')), findsOneWidget);
        expect(
          germanLinesIn(
            tester,
            find.byKey(MealBarKeys.heading('dinner')),
          ).single.values,
          [20, 73, 28],
          reason: 'fat, carbs and protein with the plan',
        );
        expect(
          harness.container
              .read(diaryMealKcalsProvider(runDay(3)))!
              .firstWhere((meal) => meal.mealType == MealType.dinner)
              .planned,
          closeTo(480, 0.5),
        );
      }

      await tester.tap(find.text('Rückgängig'));
      await settle(tester);
      expect(storedPlan(harness, 'lasagne').isWithoutMeal, isTrue);
      expect(openPlansSection, findsOneWidget);
    });
  }

  for (final view in [FoodListView.list, FoodListView.bars]) {
    testWidgets('GP5: at text size 2.0 the words stay whole on the screen, '
        'above the row, and the copy moves only up and down (${view.name})', (
      tester,
    ) async {
      final harness = await mealDay(
        eaten: [apple()],
        planned: [openLasagne()],
        view: view,
      );
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await harness.pumpDiary(tester);
      tester.view.physicalSize = const Size(411, 891);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await settle(tester);
      final gesture = await lift(tester, planRow('lasagne'));
      final copy = find.byKey(DiaryRowDragCopy.key);
      final before = tester.getRect(copy);
      expect(find.byKey(DiaryDraggableRow.hintKey), findsNothing);

      final target = tester.getRect(_zone(MealType.breakfast));
      final finger = Offset(300, target.top + 10);
      await gesture.moveTo(finger);
      await tester.pump();
      final after = tester.getRect(copy);
      expect(after.left, before.left);
      expect(after.right, lessThanOrEqualTo(411));
      expect(_hint(tester), 'Loslassen: Für Frühstück planen');
      final words = tester.getRect(find.byKey(DiaryDraggableRow.hintKey));
      expect(words.top, greaterThanOrEqualTo(0));
      expect(words.bottom, lessThanOrEqualTo(finger.dy));
      expect(
        after.bottom - finger.dy,
        closeTo(before.bottom - before.center.dy, 1),
        reason: 'the words do not push the row away from the finger',
      );
      expect(tester.takeException(), isNull);
      await gesture.cancel();
      await settle(tester);
    });
  }

  testWidgets('GP6: a plan of a meal moves to another meal', (tester) async {
    final harness = await mealDay(
      planned: [openLasagne().copyWith(mealType: MealType.lunch)],
      view: FoodListView.list,
    );
    await harness.pumpDiary(tester);
    final gesture = await lift(tester, planRow('lasagne'));
    await dragOver(tester, gesture, _zone(MealType.snack));
    expect(_hint(tester), 'Loslassen: Für Snack planen');
    await letGo(tester, gesture);
    expect(storedPlan(harness, 'lasagne').mealOrNone, MealType.snack);
  });

  testWidgets('GP9: an eaten entry moves with its time and amount', (
    tester,
  ) async {
    final harness = await mealDay(eaten: [apple()], view: FoodListView.list);
    final before = storedEntry(harness, 'apfel');
    await harness.pumpDiary(tester);
    var gesture = await lift(tester, eatenRow('apfel'));
    await dragOver(tester, gesture, _zone(MealType.snack));
    expect(_hint(tester), 'Loslassen: Zum Snack verschieben');
    await dragOver(tester, gesture, _zone(MealType.lunch));
    await letGo(tester, gesture);
    final moved = storedEntry(harness, 'apfel');
    expect(moved.mealType, MealType.lunch);
    expect(moved.loggedAt, before.loggedAt);
    expect(moved.consumedAmount, before.consumedAmount);
    expectFoodSnackBar(tester, 'Apfel zum Mittagessen verschoben', 'Apfel');
    await tester.tap(find.text('Rückgängig'));
    await settle(tester);
    expect(storedEntry(harness, 'apfel').mealType, MealType.dinner);

    // Over its own meal: no frame, and letting go changes nothing.
    gesture = await lift(tester, eatenRow('apfel'));
    await gesture.moveBy(const Offset(120, 0));
    await tester.pump();
    expect(_frame(MealType.dinner), findsNothing);
    await letGo(tester, gesture);
    expect(storedEntry(harness, 'apfel').mealType, MealType.dinner);
  });

  testWidgets('GP9: when saving fails the entry stays and a message says so', (
    tester,
  ) async {
    final harness = await mealDay(eaten: [apple()], view: FoodListView.list);
    await harness.pumpDiary(tester);
    harness.log.saveShouldFail = true;
    final gesture = await lift(tester, eatenRow('apfel'));
    await dragOver(tester, gesture, _zone(MealType.lunch));
    await letGo(tester, gesture);
    expect(storedEntry(harness, 'apfel').mealType, MealType.dinner);
    expect(
      find.text('Eintrag konnte nicht gespeichert werden.'),
      findsOneWidget,
    );
    expect(find.text('Rückgängig'), findsNothing);
  });

  testWidgets('GP6: when saving fails the plan stays in "Geplant" and a '
      'message says so', (tester) async {
    final harness = await mealDay(
      planned: [openLasagne()],
      view: FoodListView.list,
    );
    await harness.pumpDiary(tester);
    harness.plans.writeShouldFail = true;
    final gesture = await lift(tester, planRow('lasagne'));
    await dragOver(tester, gesture, _zone(MealType.lunch));
    await letGo(tester, gesture);
    expect(storedPlan(harness, 'lasagne').isWithoutMeal, isTrue);
    expect(openPlansSection, findsOneWidget);
    expect(find.text('Plan konnte nicht geändert werden'), findsOneWidget);
  });

  testWidgets('GP9: a merged row moves whole, its sub row alone', (
    tester,
  ) async {
    final harness = await mealDay(
      eaten: [
        apple(id: 'a'),
        apple(id: 'b'),
      ],
      view: FoodListView.list,
    );
    await harness.pumpDiary(tester);
    var gesture = await lift(tester, eatenRow('a'));
    await dragOver(tester, gesture, _zone(MealType.lunch));
    await letGo(tester, gesture);
    expect(storedEntry(harness, 'a').mealType, MealType.lunch);
    expect(storedEntry(harness, 'b').mealType, MealType.lunch);
    await tester.tap(find.text('Rückgängig'));
    await settle(tester);
    expect(storedEntry(harness, 'a').mealType, MealType.dinner);
    expect(storedEntry(harness, 'b').mealType, MealType.dinner);

    await tester.tap(find.text('Apfel'));
    await settle(tester);
    gesture = await lift(tester, eatenRow('b'));
    await dragOver(tester, gesture, _zone(MealType.lunch));
    await letGo(tester, gesture);
    expect(storedEntry(harness, 'a').mealType, MealType.dinner);
    expect(storedEntry(harness, 'b').mealType, MealType.lunch);
  });

  for (final (name, target) in [
    ('the kcal bar', MealBarKeys.bar('dinner')),
    ('the image row', MealBarKeys.imageRow('dinner')),
    ('an empty meal', MealBarKeys.emptyLine('snack')),
  ]) {
    testWidgets('GP10: holding $name edits the tiles as before', (
      tester,
    ) async {
      final harness = await mealDay(eaten: [apple()], view: FoodListView.bars);
      await harness.pumpDiary(tester);
      await tester.longPress(find.byKey(target));
      await settle(tester);
      expect(_isEditing(harness), isTrue);
      expect(find.byKey(DiaryRowDragCopy.key), findsNothing);
    });
  }

  testWidgets('GP10: holding a heading still edits the tiles, and then a row '
      'does not lift', (tester) async {
    final harness = await mealDay(
      eaten: [apple()],
      planned: [openLasagne()],
      view: FoodListView.bars,
    );
    await harness.pumpDiary(tester);
    await tester.longPress(find.byKey(MealBarKeys.heading('dinner')));
    await settle(tester);
    expect(_isEditing(harness), isTrue);
    final gesture = await lift(tester, planRow('lasagne'));
    expect(find.byKey(DiaryRowDragCopy.key), findsNothing);
    await letGo(tester, gesture);
    expect(storedPlan(harness, 'lasagne').isWithoutMeal, isTrue);
  });

  testWidgets('GP11: during a drag "Liste" shows every meal', (tester) async {
    final harness = await mealDay(eaten: [apple()], view: FoodListView.list);
    await harness.pumpDiary(tester);
    int zones() => find.byType(DiaryMealDropZone).evaluate().length;
    expect(zones(), 1);
    final gesture = await lift(tester, eatenRow('apfel'));
    expect(zones(), 4);
    await letGo(tester, gesture);
    expect(zones(), 1);
    expect(storedEntry(harness, 'apfel').mealType, MealType.dinner);
  });
}
