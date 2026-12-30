// Acceptance tests of the section "Geplant" (#1061, GP1, GP2, GP7, GP8 and
// GP13 in lib/features/diary/CRITERIA.md).
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/widgets/app_sheet.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_after_plan_controller.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_meal_kcals_provider.dart';
import 'package:yamt/features/diary/presentation/diary_plan_details_page.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_copy_sheet.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meals_section_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_plan_meal_sheet.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_plans_without_meal/diary_plans_without_meal_section.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_when_menu.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_when_text.dart';

import 'acceptance_harness.dart';
import 'entry_macro_line_harness.dart' show germanLinesIn;
import 'meal_views_harness.dart';
import 'open_plans_harness.dart';

Finder _acceptOf(String id) =>
    find.byKey(DiaryMealsSectionKeys.planAcceptButton(id));

void main() {
  setUpAll(loadRealFonts);

  for (final view in [FoodListView.list, FoodListView.bars]) {
    testWidgets('GP1: the plans without a meal stand open before "Frühstück" '
        '(${view.name})', (tester) async {
      final harness = await mealDay(
        eaten: [apple(meal: MealType.breakfast)],
        planned: [openLasagne(), openSalad()],
        view: view,
      );
      await harness.pumpDiary(tester);

      expect(openPlansSection, findsOneWidget);
      final heading = find.byKey(DiaryPlansWithoutMealSection.headingKey);
      expect(textUnder(tester, heading), startsWith('Geplant'));
      expect(
        tester.getBottomLeft(openPlansSection).dy,
        lessThanOrEqualTo(tester.getTopLeft(find.text('Frühstück').last).dy),
      );
      final ownCard = find.byKey(DiaryPlansWithoutMealSection.cardKey);
      expect(ownCard, findsOneWidget);
      expect(
        find.descendant(of: ownCard, matching: find.text('Frühstück')),
        findsNothing,
        reason: 'a card of its own',
      );
      if (view == FoodListView.bars) {
        final meals = find.byKey(MealBarKeys.card);
        expect(find.descendant(of: meals, matching: ownCard), findsNothing);
        expect(
          tester.getTopLeft(meals).dy - tester.getBottomLeft(ownCard).dy,
          8,
        );
      }
      final bar = find.byKey(DiaryPlansWithoutMealSection.barKey);
      if (view == FoodListView.bars) {
        expect(germanLinesIn(tester, heading).single.values, [29, 60, 30]);
        expect(textUnder(tester, bar), '621\u00a0kcal');
        expect(tester.getSize(bar).width, tester.getSize(heading).width);
      } else {
        expect(textUnder(tester, heading), 'Geplant 621\u00a0kcal');
        expect(bar, findsNothing);
      }
      for (final id in ['lasagne', 'salat']) {
        expect(planRow(id), findsOneWidget);
        expect(_acceptOf(id), findsOneWidget);
        expect(
          find.byKey(DiaryMealsSectionKeys.planFrame(id)),
          findsNothing,
          reason: 'no dashed frame',
        );
        expect(
          find.descendant(of: planRow(id), matching: find.byType(Opacity)),
          findsNothing,
          reason: 'full colour',
        );
        expect(textUnder(tester, planRow(id)), isNot(contains('Geplant')));
      }
      final all = textUnder(tester, openPlansSection);
      expect(all, isNot(contains('Alle essen')));
      expect(all, isNot(contains('kopieren')));

      await tester.tap(find.text('Lasagne'));
      await settle(tester);
      expect(find.byType(DiaryPlanDetailsPage), findsOneWidget);
    });
  }

  testWidgets('GP1: "Nach Plan" and a plan without values change nothing', (
    tester,
  ) async {
    final harness = await mealDay(
      planned: [openLasagne(), openSalad().copyWith(nutritionPending: true)],
      view: FoodListView.list,
    );
    await harness.pumpDiary(tester);
    final heading = find.byKey(DiaryPlansWithoutMealSection.headingKey);
    expect(textUnder(tester, heading), 'Geplant 480\u00a0kcal');
    expect(planRow('salat'), findsOneWidget);
    harness.container.read(diaryAfterPlanControllerProvider.notifier).toggle();
    await settle(tester);
    expect(textUnder(tester, heading), 'Geplant 480\u00a0kcal');
  });

  for (final (name, plans, isThere) in [
    ('no plan', <CalorieEntry>[], false),
    (
      'only plans with a meal',
      [openLasagne().copyWith(mealType: MealType.lunch)],
      false,
    ),
    ('one plan without a meal', [openLasagne()], true),
  ]) {
    testWidgets('GP2: $name', (tester) async {
      final harness = await mealDay(planned: plans, view: FoodListView.list);
      await harness.pumpDiary(tester);
      expect(openPlansSection, isThere ? findsOneWidget : findsNothing);
    });
  }

  for (final view in [FoodListView.list, FoodListView.bars]) {
    testWidgets('GP7: a plan of a meal has the dashed frame, full colour and '
        'the word "Geplant" (${view.name})', (tester) async {
      final harness = await mealDay(
        eaten: [apple()],
        planned: [openLasagne().copyWith(mealType: MealType.dinner)],
        view: view,
      );
      await harness.pumpDiary(tester);
      if (view == FoodListView.bars) {
        expect(
          find.descendant(
            of: find.byKey(MealBarKeys.image('lasagne')),
            matching: find.byType(Opacity),
          ),
          findsNothing,
          reason: 'the small picture is in full colour',
        );
        await tapImageRow(tester, 'dinner');
        expect(
          textUnder(tester, find.byKey(MealBarKeys.openedEaten('dinner'))),
          'Gegessen und geplant',
        );
        expect(
          find.byKey(MealBarKeys.openedPlanned('dinner')),
          findsNothing,
          reason: 'one plan: the line "Geplant" carries nothing',
        );
      }
      expect(
        find.byKey(DiaryMealsSectionKeys.planFrame('lasagne')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: planRow('lasagne'), matching: find.byType(Opacity)),
        findsNothing,
      );
      expect(textUnder(tester, planRow('lasagne')), contains('Geplant'));
      expect(_acceptOf('lasagne'), findsOneWidget);
    });
  }

  for (final scale in [1.0, 2.0]) {
    testWidgets('GP18: "Alle essen" stands ${scale == 1 ? 'right of' : 'below'}'
        ' "Mahlzeit kopieren", not at the arrow (text size $scale)', (
      tester,
    ) async {
      final harness = await mealDay(
        planned: [
          openLasagne().copyWith(mealType: MealType.dinner),
          openSalad().copyWith(mealType: MealType.dinner),
        ],
        view: FoodListView.bars,
      );
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await harness.pumpDiary(tester);
      tester.view.physicalSize = const Size(360, 1800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await settle(tester);
      await tapImageRow(tester, 'dinner');

      final all = find.byKey(
        DiaryMealsSectionKeys.planAcceptAllButton(MealType.dinner),
      );
      final line = find.byKey(MealBarKeys.openedPlanned('dinner'));
      expect(find.descendant(of: line, matching: all), findsNothing);
      final copy = tester.getRect(
        find.byKey(DiaryMealsSectionKeys.mealCopyButton(MealType.dinner)),
      );
      final button = tester.getRect(all);
      if (scale == 1) {
        expect(button.center.dy, closeTo(copy.center.dy, 1));
        expect(button.left, greaterThan(copy.right));
      } else {
        expect(button.top, greaterThanOrEqualTo(copy.bottom));
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('GP18: one planned entry, nothing eaten: the line "Geplant" has '
      'the arrow, "Mahlzeit kopieren" stands alone', (tester) async {
    final harness = await mealDay(
      planned: [openLasagne().copyWith(mealType: MealType.dinner)],
      view: FoodListView.bars,
    );
    await harness.pumpDiary(tester);
    await tapImageRow(tester, 'dinner');
    expect(
      find.descendant(
        of: find.byKey(MealBarKeys.openedPlanned('dinner')),
        matching: find.byKey(MealBarKeys.upArrow('dinner')),
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(DiaryMealsSectionKeys.mealCopyButton(MealType.dinner)),
      findsOneWidget,
    );
    expect(find.text('Alle essen'), findsNothing);
  });

  testWidgets('GP8: "Wie geplant gegessen" on the page asks for the meal', (
    tester,
  ) async {
    final harness = await mealDay(
      planned: [openSalad()],
      view: FoodListView.list,
    );
    await harness.pumpDiary(tester);
    await tester.tap(find.text('Gurkensalat'));
    await settle(tester);
    await tester.tap(find.byKey(DiaryPlanDetailsPage.acceptButtonKey));
    await settle(tester);
    expect(find.byType(DiaryPlanMealSheet), findsOneWidget);
    await tester.tap(find.byKey(DiaryPlanMealSheet.mealKey(MealType.snack)));
    await settle(tester);
    expect(storedEntry(harness, 'salat').mealType, MealType.snack);
    expect(harness.plans.plans, isEmpty);
  });

  testWidgets('GP8: the check asks for the meal and eats the plan there', (
    tester,
  ) async {
    final harness = await mealDay(
      planned: [openSalad()],
      view: FoodListView.list,
    );
    await harness.pumpDiary(tester);

    await tester.tap(_acceptOf('salat'));
    await settle(tester);
    final sheet = find.byType(DiaryPlanMealSheet);
    expect(
      textUnder(tester, sheet),
      'Zu welcher Mahlzeit? Gurkensalat '
      'Frühstück Mittagessen Abendessen Snack',
    );
    await tester.tap(find.byKey(AppSheet.closeKey));
    await settle(tester);
    expect(storedPlan(harness, 'salat').isWithoutMeal, isTrue);

    await tester.tap(_acceptOf('salat'));
    await settle(tester);
    await tester.tap(find.byKey(DiaryPlanMealSheet.mealKey(MealType.dinner)));
    await settle(tester);
    expect(storedEntry(harness, 'salat').mealType, MealType.dinner);
    expect(harness.plans.plans, isEmpty);
    expect(openPlansSection, findsNothing);
    expect(find.text('Gurkensalat zum Abendessen eingetragen'), findsOneWidget);

    await tester.tap(find.text('Rückgängig'));
    await settle(tester);
    expect(harness.log.entries.where((e) => e.id == 'salat'), isEmpty);
    expect(storedPlan(harness, 'salat').isWithoutMeal, isTrue);
    expect(openPlansSection, findsOneWidget);
  });

  testWidgets('GP8: a plan with a meal keeps the short message', (
    tester,
  ) async {
    final harness = await mealDay(
      planned: [food('salat', 'Gurkensalat', MealType.dinner, kcal: 141)],
      view: FoodListView.list,
    );
    await harness.pumpDiary(tester);
    await tester.tap(_acceptOf('salat'));
    await settle(tester);
    expect(find.byType(DiaryPlanMealSheet), findsNothing);
    expect(find.text('Gurkensalat eingetragen'), findsOneWidget);
  });

  testWidgets('GP8: food that is gone from the Vorrat: the message says so '
      'instead of the meal', (tester) async {
    final harness = await mealDay(
      planned: [openSalad()],
      view: FoodListView.list,
      missedStock: true,
    );
    await harness.pumpDiary(tester);
    await tester.tap(_acceptOf('salat'));
    await settle(tester);
    await tester.tap(find.byKey(DiaryPlanMealSheet.mealKey(MealType.dinner)));
    await settle(tester);
    expect(find.text('Eingetragen – nicht mehr im Vorrat'), findsOneWidget);
    expect(find.textContaining('zum Abendessen'), findsNothing);
  });

  testWidgets('GP12: the page of a plan gives it a meal without dragging', (
    tester,
  ) async {
    final harness = await mealDay(
      planned: [openSalad()],
      view: FoodListView.list,
    );
    await harness.pumpDiary(tester);
    await tester.tap(find.text('Gurkensalat'));
    await settle(tester);
    final menu = find.byKey(EatWhenMenu.buttonKey);
    expect(textUnder(tester, find.byKey(EatWhenText.textKey)), 'Heute');
    await tester.tap(menu);
    await settle(tester);
    await tester.tap(find.byKey(EatWhenMenu.mealKey(MealType.dinner)));
    await settle(tester);
    expect(
      textUnder(tester, find.byKey(EatWhenText.textKey)),
      'Heute Abendessen',
    );
    expect(storedPlan(harness, 'salat').mealOrNone, MealType.dinner);
    expect(
      harness.log.entries.where((e) => e.id == 'salat'),
      isEmpty,
      reason: 'it stays planned',
    );
    await tester.tap(find.text('Rückgängig'));
    await settle(tester);
    expect(storedPlan(harness, 'salat').isWithoutMeal, isTrue);
    expect(textUnder(tester, find.byKey(EatWhenText.textKey)), 'Heute');
  });

  testWidgets('GP13: "Mahlzeit kopieren" leaves plans without a meal out', (
    tester,
  ) async {
    final harness = await mealDay(
      eaten: [apple(meal: MealType.lunch)],
      planned: [openLasagne()],
      view: FoodListView.list,
    );
    await harness.pumpDiary(tester);
    await tester.tap(
      find.byKey(DiaryMealsSectionKeys.mealCopyButton(MealType.lunch)),
    );
    await settle(tester);
    final row = textUnder(
      tester,
      find.byKey(DiaryMealCopySheet.mealKey(MealType.lunch)),
    );
    expect(row, contains('105'));
    expect(row, isNot(contains('585')));
  });

  testWidgets('GP12: a screen reader moves a plan with an action of its row', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final harness = await mealDay(
      planned: [openSalad()],
      view: FoodListView.list,
    );
    await harness.pumpDiary(tester);
    const action = CustomSemanticsAction(label: 'Für Abendessen planen');
    final node = tester.getSemantics(find.text('Gurkensalat'));
    final data = node.getSemanticsData();
    expect(
      data.customSemanticsActionIds,
      contains(CustomSemanticsAction.getIdentifier(action)),
    );
    node.owner!.performAction(
      node.id,
      SemanticsAction.customAction,
      CustomSemanticsAction.getIdentifier(action),
    );
    await settle(tester);
    expect(storedPlan(harness, 'salat').mealOrNone, MealType.dinner);
    semantics.dispose();
  });

  testWidgets('GP13: a plan without a meal counts for the day, in no meal', (
    tester,
  ) async {
    final harness = await mealDay(
      eaten: [apple()],
      planned: [
        openLasagne(),
        food('skyr', 'Skyr', MealType.breakfast, kcal: 99),
      ],
      view: FoodListView.bars,
    );
    await harness.pumpDiary(tester);
    final container = harness.container;
    final plans = container.read(diaryDayPlansProvider(runDay(3)))!;
    expect(plans.kcal, 579);
    List<(MealType, int, int)> kcals() => [
      for (final meal in container.read(diaryMealKcalsProvider(runDay(3)))!)
        (meal.mealType, meal.eaten.round(), meal.planned.round()),
    ];
    expect(plans.counted, isTrue, reason: '"Nach Plan" is on at first');
    expect(kcals(), [
      (MealType.breakfast, 0, 99),
      (MealType.lunch, 0, 0),
      (MealType.dinner, 105, 0),
      (MealType.snack, 0, 0),
    ]);
    container.read(diaryAfterPlanControllerProvider.notifier).toggle();
    await settle(tester);
    expect(kcals(), [
      (MealType.breakfast, 0, 0),
      (MealType.lunch, 0, 0),
      (MealType.dinner, 105, 0),
      (MealType.snack, 0, 0),
    ]);
  });
}
