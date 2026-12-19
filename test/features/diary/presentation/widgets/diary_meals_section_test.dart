import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod/src/framework.dart' show Override;
import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/utils/date_utils.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_entry_bundle_component.dart';
import 'package:yamt/features/calories/domain/quick_calorie_entry.dart';
import 'package:yamt/features/calories/presentation/widgets/diary_plan_days_grid.dart';
import 'package:yamt/features/diary/application/diary_day_plans.dart';
import 'package:yamt/features/diary/domain/diary_meal_section.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_after_plan_controller.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_day_dashboard_controller.dart';
import 'package:yamt/features/diary/presentation/diary_calendar_controller.dart';
import 'package:yamt/features/diary/presentation/diary_plan_details_page.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashed_section.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_copy_sheet.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_group.dart';
import 'package:yamt/features/diary/presentation/widgets/'
    'diary_meal_group/diary_meals_skeleton.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meals_section.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meals_section_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_plan_days_sheet.dart';
import 'package:yamt/features/inventory/application/inventory_plan_demand_provider.dart';
import 'package:yamt/features/inventory/application/inventory_quick_eat_data_providers.dart';
import 'package:yamt/features/inventory/application/prepared_meal_diary_entry.dart';
import 'package:yamt/features/inventory/application/prepared_meals.dart';
import 'package:yamt/features/inventory/domain/inventory_plan_demand.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_meal_portions_row.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_when_menu.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../../helpers/fake_vorrat_lists.dart';
import '../../../../helpers/look_text_checks.dart' show paragraphOf, plainWords;
import '../../../../helpers/memory_app_preferences.dart';
import '../../../../helpers/rueckfrage_confirm_dialog_utils.dart';
import '../../../calories/support/fake_planned_entry_repository.dart';
import '../../support/diary_dashboard_test_support.dart';

void main() {
  final selectedDay = DateTime(2026, 4, 27);

  testWidgets('empty day shows a hint instead of meal groups', (tester) async {
    await _pumpMealsSection(
      tester,
      selectedDay: selectedDay,
      sections: [
        for (final mealType in MealType.sectionOrder)
          _mealSection(mealType, const []),
      ],
    );

    expect(find.byType(DiaryMealGroup), findsNothing);
    expect(find.byType(DiaryMealsSkeleton), findsNothing);
    expect(find.byKey(DiaryMealsSectionKeys.emptyState), findsOneWidget);
    expect(find.text('Nothing eaten yet'), findsOneWidget);
  });

  testWidgets('empty future day speaks of planning', (tester) async {
    await _pumpMealsSection(
      tester,
      selectedDay: selectedDay,
      sections: [
        for (final mealType in MealType.sectionOrder)
          _mealSection(mealType, const []),
      ],
      now: selectedDay.subtract(const Duration(hours: 12)),
    );

    expect(find.byKey(DiaryMealsSectionKeys.emptyState), findsOneWidget);
    expect(find.text('Nothing planned yet'), findsOneWidget);
    expect(find.text('Nothing eaten yet'), findsNothing);
  });

  testWidgets('a plan shows below the eaten food; its details remove it', (
    tester,
  ) async {
    final plan = buildQuickCalorieEntry(
      id: 'plan',
      userId: 'user-1',
      name: 'Pasta',
      mealType: MealType.dinner,
      loggedAt: selectedDay.add(const Duration(hours: 19)),
      now: selectedDay,
      kcal: 700,
    );
    final repository = FakePlannedEntryRepository(plans: [plan]);
    DiaryMealEntry row(String id, String name) => _entry(
      id: id,
      day: selectedDay,
      mealType: MealType.dinner,
      name: name,
      kcal: 700,
      protein: 0,
      carbs: 0,
      fat: 0,
    );
    await _pumpMealsSection(
      tester,
      selectedDay: selectedDay,
      sections: [
        _mealSection(
          MealType.dinner,
          [row('eaten', 'Soup')],
          plannedEntries: [row('plan', 'Pasta')],
        ),
      ],
      plannedEntries: [plan],
      overrides: [plannedEntryRepositoryProvider.overrideWithValue(repository)],
    );

    final planRow = find.byKey(DiaryMealsSectionKeys.plannedEntryTile('plan'));
    expect(planRow, findsOneWidget);
    expect(
      tester.getTopLeft(planRow).dy,
      greaterThan(
        tester
            .getTopLeft(find.byKey(DiaryMealsSectionKeys.entryTile('eaten')))
            .dy,
      ),
    );

    await tester.tap(planRow);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(DiaryPlanDetailsPage.removeKey));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(DiaryPlanDetailsPage.removeKey));
    await tester.pumpAndSettle();
    expect(repository.plans, [plan], reason: 'nothing goes before the answer');
    await tapDeed(tester);
    await tester.pumpAndSettle();
    expect(repository.plans, isEmpty);
    expect(find.text('Plan deleted'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(repository.plans, [plan]);
  });

  testWidgets('the plan details move a plan to another meal, with undo', (
    tester,
  ) async {
    final plan = buildQuickCalorieEntry(
      id: 'plan',
      userId: 'user-1',
      name: 'Pasta',
      mealType: MealType.dinner,
      loggedAt: selectedDay.add(const Duration(hours: 19)),
      now: selectedDay,
      kcal: 700,
    );
    final repository = FakePlannedEntryRepository(plans: [plan]);
    await _pumpMealsSection(
      tester,
      selectedDay: selectedDay,
      sections: [
        _mealSection(
          MealType.dinner,
          const [],
          plannedEntries: [
            _entry(
              id: 'plan',
              day: selectedDay,
              mealType: MealType.dinner,
              name: 'Pasta',
              kcal: 700,
              protein: 0,
              carbs: 0,
              fat: 0,
            ),
          ],
        ),
      ],
      plannedEntries: [plan],
      overrides: [plannedEntryRepositoryProvider.overrideWithValue(repository)],
    );

    await tester.tap(
      find.byKey(DiaryMealsSectionKeys.plannedEntryTile('plan')),
    );
    await tester.pumpAndSettle();
    // A plan moves only to today or a later day that can be planned.
    await tester.tap(find.byKey(EatWhenMenu.buttonKey));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(EatWhenMenu.pickDayKey));
    await tester.pumpAndSettle();
    final today = ProviderScope.containerOf(
      tester.element(find.byType(DiaryPlanDetailsPage)),
    ).read(diaryCalendarControllerProvider).today;
    expect(
      tester.widget<DatePickerDialog>(find.byType(DatePickerDialog)).firstDate,
      today,
    );
    await tester.tapAt(Offset.zero);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(EatWhenMenu.buttonKey));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(EatWhenMenu.mealKey(MealType.lunch)));
    await tester.pumpAndSettle();
    expect(find.text('Save plan'), findsOneWidget);

    await tester.tap(find.byKey(DiaryPlanDetailsPage.acceptButtonKey));
    await tester.pumpAndSettle();
    expect(repository.plans.single.mealType, MealType.lunch);
    expect(repository.plans.single.loggedAt, plan.loggedAt);
    expect(find.text('Plan changed'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(repository.plans, [plan]);
  });

  testWidgets('the plan details plan the food on more days, with undo', (
    tester,
  ) async {
    final plan = buildQuickCalorieEntry(
      id: 'plan',
      userId: 'user-1',
      name: 'Pasta',
      mealType: MealType.dinner,
      loggedAt: DateTime(2026, 4, 27, 19),
      now: selectedDay,
      kcal: 700,
    );
    final repository = FakePlannedEntryRepository(plans: [plan]);
    await _pumpMealsSection(
      tester,
      selectedDay: selectedDay,
      sections: [
        _mealSection(
          MealType.dinner,
          const [],
          plannedEntries: [
            _entry(
              id: 'plan',
              day: selectedDay,
              mealType: MealType.dinner,
              name: 'Pasta',
              kcal: 700,
              protein: 0,
              carbs: 0,
              fat: 0,
            ),
          ],
        ),
      ],
      plannedEntries: [plan],
      overrides: [plannedEntryRepositoryProvider.overrideWithValue(repository)],
    );
    await tester.tap(
      find.byKey(DiaryMealsSectionKeys.plannedEntryTile('plan')),
    );
    await tester.pumpAndSettle();
    final today = ProviderScope.containerOf(
      tester.element(find.byType(DiaryPlanDetailsPage)),
    ).read(diaryCalendarControllerProvider).today;

    await tester.ensureVisible(find.byKey(DiaryPlanDetailsPage.copyKey));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(DiaryPlanDetailsPage.copyKey));
    await tester.pumpAndSettle();
    final days = [addLocalDays(today, 1), addLocalDays(today, 3)];
    for (final day in days) {
      await tester.tap(find.byKey(DiaryPlanDaysGrid.dayKey(day)));
      await tester.pump();
    }
    await tester.tap(find.byKey(DiaryPlanDaysSheet.mealKey(MealType.lunch)));
    await tester.pump();
    await tester.tap(find.byKey(DiaryPlanDaysSheet.confirmKey));
    await tester.pumpAndSettle();

    final copies = repository.plans.where((it) => it.id != 'plan').toList()
      ..sort((a, b) => a.loggedAt.compareTo(b.loggedAt));
    expect(copies.map((it) => dateOnly(it.loggedAt)), days);
    expect(copies.map((it) => it.mealType), everyElement(MealType.lunch));
    expect(copies.map((it) => it.loggedAt.hour), everyElement(19));
    expect(find.text('Planned on 2 more days'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(repository.plans, [plan]);
  });

  testWidgets('the copy icon plans the ticked meals on more days, with undo', (
    tester,
  ) async {
    CalorieEntry eaten(String id, MealType mealType, int hour) =>
        buildQuickCalorieEntry(
          id: id,
          userId: 'user-1',
          name: id,
          mealType: mealType,
          loggedAt: selectedDay.add(Duration(hours: hour)),
          now: selectedDay,
          kcal: 300,
        );
    final oats = eaten('oats', MealType.breakfast, 8);
    final soup = eaten('soup', MealType.lunch, 12);
    final repository = FakePlannedEntryRepository();
    DiaryMealEntry row(CalorieEntry entry) => _entry(
      id: entry.id,
      day: selectedDay,
      mealType: entry.mealType,
      name: entry.name,
      kcal: 300,
      protein: 0,
      carbs: 0,
      fat: 0,
    );
    await _pumpMealsSection(
      tester,
      selectedDay: selectedDay,
      sections: [
        _mealSection(MealType.breakfast, [row(oats)]),
        _mealSection(MealType.lunch, [row(soup)]),
      ],
      selectedDayEntries: [oats, soup],
      overrides: [plannedEntryRepositoryProvider.overrideWithValue(repository)],
    );
    final today = ProviderScope.containerOf(
      tester.element(find.byType(DiaryMealsSection)),
    ).read(diaryCalendarControllerProvider).today;

    await tester.tap(
      find.byKey(DiaryMealsSectionKeys.mealCopyButton(MealType.breakfast)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(DiaryMealCopySheet.mealKey(MealType.lunch)));
    await tester.pump();
    final day = addLocalDays(today, 2);
    await tester.ensureVisible(find.byKey(DiaryPlanDaysGrid.dayKey(day)));
    await tester.tap(find.byKey(DiaryPlanDaysGrid.dayKey(day)));
    await tester.pump();
    await tester.ensureVisible(find.byKey(DiaryMealCopySheet.confirmKey));
    await tester.tap(find.byKey(DiaryMealCopySheet.confirmKey));
    await tester.pumpAndSettle();

    final copies = repository.plans.toList()
      ..sort((a, b) => a.loggedAt.compareTo(b.loggedAt));
    expect(copies.map((it) => it.mealType), [
      MealType.breakfast,
      MealType.lunch,
    ]);
    expect(copies.map((it) => dateOnly(it.loggedAt)), everyElement(day));
    expect(copies.map((it) => it.id), isNot(contains('oats')));
    expect(find.text('Planned on 1 more day'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(repository.plans, isEmpty);
  });

  testWidgets('the plan details change the amount of a plan', (tester) async {
    final plan = CalorieEntry.create(
      id: 'plan',
      userId: 'user-1',
      name: 'Pasta',
      mealType: MealType.dinner,
      consumedAmount: 200,
      consumedUnit: ConsumedUnit.grams,
      per100Kcal: 150,
      per100Protein: 5,
      per100Carbs: 30,
      per100Fat: 1,
      sourceInventoryItemId: 'pasta',
      sourceInventoryAmountToRestore: 200,
      loggedAt: selectedDay.add(const Duration(hours: 19)),
      createdAt: selectedDay,
      updatedAt: selectedDay,
    );
    final repository = FakePlannedEntryRepository(plans: [plan]);
    await _pumpMealsSection(
      tester,
      selectedDay: selectedDay,
      sections: [
        _mealSection(
          MealType.dinner,
          const [],
          plannedEntries: [
            _entry(
              id: 'plan',
              day: selectedDay,
              mealType: MealType.dinner,
              name: 'Pasta',
              kcal: 300,
              protein: 0,
              carbs: 0,
              fat: 0,
            ),
          ],
        ),
      ],
      plannedEntries: [plan],
      overrides: [
        plannedEntryRepositoryProvider.overrideWithValue(repository),
        inventoryQuickEatInventoryProvider.overrideWith(
          (ref) async =>
              const InventoryQuickEatInventoryData(items: [], meals: []),
        ),
      ],
    );
    await tester.tap(
      find.byKey(DiaryMealsSectionKeys.plannedEntryTile('plan')),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.descendant(
        of: find.byKey(DiaryPlanDetailsPage.amountKey),
        matching: find.byType(TextField),
      ),
      '300',
    );
    await tester.pump();
    expect(find.text('Save plan'), findsOneWidget);
    await tester.tap(find.byKey(DiaryPlanDetailsPage.acceptButtonKey));
    await tester.pumpAndSettle();

    final saved = repository.plans.single;
    expect(saved.consumedAmount, 300);
    expect(saved.totalKcal, 450);
    expect(saved.sourceInventoryItemId, 'pasta');
    // The pack is not in the Vorrat, so the saved stock scales.
    expect(saved.sourceInventoryAmountToRestore, 300);
  });

  testWidgets('the plan details change the portions of a meal plan', (
    tester,
  ) async {
    final meal = PreparedMeal(
      id: 'chili',
      name: 'Chili',
      totalPortions: 3,
      remainingPortions: 3,
      totalKcal: 600,
      totalProtein: 30,
      totalCarbs: 60,
      totalFat: 15,
      createdAt: selectedDay,
      updatedAt: selectedDay,
      components: const [],
    );
    final plan = buildConsumedPreparedMealCalorieEntry(
      meal: meal,
      consumedPortions: 1,
      mealType: MealType.dinner,
      now: () => selectedDay.add(const Duration(hours: 19)),
      nextEntryId: () => 'plan',
      loggedDay: selectedDay,
    )!.copyWith(userId: 'user-1');
    final repository = FakePlannedEntryRepository(plans: [plan]);
    await _pumpMealsSection(
      tester,
      selectedDay: selectedDay,
      sections: [
        _mealSection(
          MealType.dinner,
          const [],
          plannedEntries: [
            _entry(
              id: 'plan',
              day: selectedDay,
              mealType: MealType.dinner,
              name: 'Chili',
              kcal: 200,
              protein: 0,
              carbs: 0,
              fat: 0,
            ),
          ],
        ),
      ],
      plannedEntries: [plan],
      overrides: [
        plannedEntryRepositoryProvider.overrideWithValue(repository),
        preparedMealsProvider.overrideWith(
          () => FakePreparedMeals(Stream.value([meal])),
        ),
      ],
    );
    await tester.tap(
      find.byKey(DiaryMealsSectionKeys.plannedEntryTile('plan')),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(EatMealPortionsRow.increaseKey));
    await tester.pumpAndSettle();
    // Three portions are left, so a third tap adds nothing.
    for (var tap = 0; tap < 3; tap++) {
      await tester.tap(find.byKey(EatMealPortionsRow.increaseKey));
      await tester.pump();
    }
    expect(find.text('Save plan'), findsOneWidget);
    await tester.tap(find.byKey(DiaryPlanDetailsPage.acceptButtonKey));
    await tester.pumpAndSettle();

    final saved = repository.plans.single;
    expect(saved.id, 'plan');
    expect(saved.bundleConsumedPortions, 3);
    expect(saved.totalKcal, 600);
  });

  testWidgets('a plan of a meal in the pot reads as a share of the pot', (
    tester,
  ) async {
    final meal = PreparedMeal(
      id: 'chili',
      name: 'Chili',
      totalPortions: 1,
      remainingPortions: 1,
      totalKcal: 600,
      totalProtein: 30,
      totalCarbs: 60,
      totalFat: 15,
      createdAt: selectedDay,
      updatedAt: selectedDay,
      components: const [],
      inPot: true,
    );
    final plan = buildConsumedPreparedMealCalorieEntry(
      meal: meal,
      consumedPortions: 0.5,
      mealType: MealType.dinner,
      now: () => selectedDay.add(const Duration(hours: 19)),
      nextEntryId: () => 'plan',
      loggedDay: selectedDay,
    )!.copyWith(userId: 'user-1');
    await _pumpMealsSection(
      tester,
      selectedDay: selectedDay,
      sections: [
        _mealSection(
          MealType.dinner,
          const [],
          plannedEntries: [
            _entry(
              id: 'plan',
              day: selectedDay,
              mealType: MealType.dinner,
              name: 'Chili',
              kcal: 300,
              protein: 0,
              carbs: 0,
              fat: 0,
            ),
          ],
        ),
      ],
      plannedEntries: [plan],
      overrides: [
        preparedMealsProvider.overrideWith(
          () => FakePreparedMeals(Stream.value([meal])),
        ),
      ],
    );
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byKey(DiaryMealsSectionKeys.plannedEntryTile('plan')),
        matching: find.textContaining('½ pot'),
      ),
      findsOneWidget,
    );
  });

  for (final (counted, total) in [(true, '650 kcal'), (false, null)]) {
    testWidgets('the meal total adds the plans only with "+ Plan" on '
        '(counted: $counted)', (tester) async {
      DiaryMealEntry row(String id, double kcal) => _entry(
        id: id,
        day: selectedDay,
        mealType: MealType.lunch,
        name: id,
        kcal: kcal,
        protein: 0,
        carbs: 0,
        fat: 0,
      );
      await _pumpMealsSection(
        tester,
        selectedDay: selectedDay,
        sections: [
          _mealSection(
            MealType.lunch,
            [row('rice', 400)],
            plannedEntries: [row('plan', 250)],
          ),
        ],
        overrides: [
          diaryDayPlansProvider(selectedDay).overrideWithValue(
            DiaryDayPlans(
              isOffered: true,
              counted: counted,
              kcal: 250,
              protein: 0,
              carbs: 0,
              fat: 0,
            ),
          ),
        ],
      );

      // One eaten row alone shows its kcal on the row, not in the heading.
      expect(
        find.descendant(
          of: find.byKey(DiaryMealsSectionKeys.mealGroup(MealType.lunch)),
          matching: paragraphOf('650 kcal'),
        ),
        total == null ? findsNothing : findsOneWidget,
      );
    });
  }

  group('eat all plans of a meal', () {
    DiaryMealEntry row(String id) => _entry(
      id: id,
      day: selectedDay,
      mealType: MealType.dinner,
      name: id,
      kcal: 300,
      protein: 0,
      carbs: 0,
      fat: 0,
    );
    final acceptAll = find.byKey(
      DiaryMealsSectionKeys.planAcceptAllButton(MealType.dinner),
    );
    Future<void> pump(
      WidgetTester tester,
      List<DiaryMealEntry> plans,
      DateTime now,
    ) => _pumpMealsSection(
      tester,
      selectedDay: selectedDay,
      now: now,
      sections: [
        _mealSection(MealType.dinner, const [], plannedEntries: plans),
      ],
    );

    testWidgets('shows with several plans on their day', (tester) async {
      await pump(tester, [row('a'), row('b')], selectedDay);
      expect(acceptAll, findsOneWidget);
    });

    testWidgets('hides with a single plan', (tester) async {
      await pump(tester, [row('a')], selectedDay);
      expect(acceptAll, findsNothing);
    });

    testWidgets("hides before the plans' day", (tester) async {
      await pump(tester, [row('a'), row('b')], addLocalDays(selectedDay, -1));
      expect(acceptAll, findsNothing);
    });
  });

  testWidgets('a plan before its day has no check button', (tester) async {
    await _pumpMealsSection(
      tester,
      selectedDay: selectedDay,
      now: addLocalDays(selectedDay, -1),
      sections: [
        _mealSection(
          MealType.dinner,
          const [],
          plannedEntries: [
            _entry(
              id: 'plan',
              day: selectedDay,
              mealType: MealType.dinner,
              name: 'Pasta',
              kcal: 700,
              protein: 0,
              carbs: 0,
              fat: 0,
            ),
          ],
        ),
      ],
    );

    expect(
      find.byKey(DiaryMealsSectionKeys.plannedEntryTile('plan')),
      findsOneWidget,
    );
    expect(
      find.byKey(DiaryMealsSectionKeys.planAcceptButton('plan')),
      findsNothing,
    );
  });

  testWidgets('only a plan of a cooked meal carries the Meal Prep tag in the '
      'plan color', (tester) async {
    await _pumpMealsSection(
      tester,
      selectedDay: selectedDay,
      sections: [
        _mealSection(
          MealType.dinner,
          const [],
          plannedEntries: [
            _entry(
              id: 'curry',
              day: selectedDay,
              mealType: MealType.dinner,
              name: 'Curry',
              kcal: 540,
              protein: 0,
              carbs: 0,
              fat: 0,
              bundleConsumedPortions: 1,
              bundleTotalPortions: 5,
            ),
            _entry(
              id: 'bread',
              day: selectedDay,
              mealType: MealType.dinner,
              name: 'Bread',
              kcal: 200,
              protein: 0,
              carbs: 0,
              fat: 0,
            ),
          ],
        ),
      ],
    );

    expect(find.text('Meal Prep'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(DiaryMealsSectionKeys.plannedEntryTile('curry')),
        matching: find.text('Meal Prep'),
      ),
      findsOneWidget,
    );
    final tag = tester.widget<Text>(find.text('Meal Prep'));
    expect(
      tag.style?.color,
      FoodLabelColors.of(tester.element(find.text('Meal Prep'))).plan,
    );
  });

  testWidgets('a reminder plan says its kcal are open', (tester) async {
    await _pumpMealsSection(
      tester,
      selectedDay: selectedDay,
      sections: [
        _mealSection(
          MealType.dinner,
          const [],
          plannedEntries: [
            _entry(
              id: 'curry',
              day: selectedDay,
              mealType: MealType.dinner,
              name: 'Curry',
              kcal: 0,
              protein: 0,
              carbs: 0,
              fat: 0,
              bundleConsumedPortions: 1,
              bundleTotalPortions: 5,
              nutritionPending: true,
            ),
          ],
        ),
      ],
    );

    final row = find.byKey(DiaryMealsSectionKeys.plannedEntryTile('curry'));
    expect(
      find.descendant(of: row, matching: find.text('kcal open')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: row, matching: paragraphOf('0 kcal')),
      findsNothing,
    );
  });

  testWidgets('a plan with the AI estimate of its recipe marks its kcal as '
      'estimated', (tester) async {
    await _pumpMealsSection(
      tester,
      selectedDay: selectedDay,
      sections: [
        _mealSection(
          MealType.dinner,
          const [],
          plannedEntries: [
            _entry(
              id: 'stew',
              day: selectedDay,
              mealType: MealType.dinner,
              name: 'Bauerntopf',
              kcal: 450,
              protein: 30,
              carbs: 40,
              fat: 12,
              bundleConsumedPortions: 1,
              bundleTotalPortions: 2,
              nutritionEstimated: true,
            ),
          ],
        ),
      ],
    );

    final row = find.byKey(DiaryMealsSectionKeys.plannedEntryTile('stew'));
    expect(
      find.descendant(of: row, matching: find.text('≈ 450 kcal')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: row, matching: paragraphOf('450 kcal')),
      findsNothing,
    );
  });

  testWidgets('a plan the Vorrat cannot cover says so', (tester) async {
    DiaryMealEntry planRow(String id) => _entry(
      id: id,
      day: selectedDay,
      mealType: MealType.dinner,
      name: id,
      kcal: 200,
      protein: 0,
      carbs: 0,
      fat: 0,
    );
    await _pumpMealsSection(
      tester,
      selectedDay: selectedDay,
      shortPlanIds: {'skyr'},
      sections: [
        _mealSection(
          MealType.dinner,
          const [],
          plannedEntries: [planRow('skyr'), planRow('bread')],
        ),
      ],
    );

    Finder shortIn(String id) => find.descendant(
      of: find.byKey(DiaryMealsSectionKeys.plannedEntryTile(id)),
      matching: find.byKey(DiaryMealsSectionKeys.planShortTag),
    );
    expect(shortIn('skyr'), findsOneWidget);
    expect(shortIn('bread'), findsNothing);
  });

  testWidgets('a meal plan with too few portions left says so', (tester) async {
    DiaryMealEntry mealPlan(String id) => _entry(
      id: id,
      day: selectedDay,
      mealType: MealType.dinner,
      name: id,
      kcal: 500,
      protein: 0,
      carbs: 0,
      fat: 0,
      bundleTotalPortions: 4,
    );
    await _pumpMealsSection(
      tester,
      selectedDay: selectedDay,
      shortPlanIds: {'chili'},
      sections: [
        _mealSection(
          MealType.dinner,
          const [],
          plannedEntries: [mealPlan('chili'), mealPlan('curry')],
        ),
      ],
    );

    Finder shortIn(String id) => find.descendant(
      of: find.byKey(DiaryMealsSectionKeys.plannedEntryTile(id)),
      matching: find.byKey(DiaryMealsSectionKeys.planShortTag),
    );
    expect(shortIn('chili'), findsOneWidget);
    expect(shortIn('curry'), findsNothing);
  });

  testWidgets('a day with only plans shows them instead of the hint', (
    tester,
  ) async {
    await _pumpMealsSection(
      tester,
      selectedDay: selectedDay,
      sections: [
        _mealSection(
          MealType.lunch,
          const [],
          plannedEntries: [
            _entry(
              id: 'plan',
              day: selectedDay,
              mealType: MealType.lunch,
              name: 'Rice',
              kcal: 400,
              protein: 0,
              carbs: 0,
              fat: 0,
            ),
          ],
        ),
      ],
    );

    expect(find.byKey(DiaryMealsSectionKeys.emptyState), findsNothing);
    expect(
      find.byKey(DiaryMealsSectionKeys.plannedEntryTile('plan')),
      findsOneWidget,
    );
  });

  for (final countsPlans in [true, false]) {
    testWidgets('the meal total adds plans only when they count '
        '(countsPlans: $countsPlans)', (tester) async {
      DiaryMealEntry plan(String id, double kcal) => _entry(
        id: id,
        day: selectedDay,
        mealType: MealType.dinner,
        name: id,
        kcal: kcal,
        protein: 0,
        carbs: 0,
        fat: 0,
      );
      await _pumpMealsSection(
        tester,
        selectedDay: selectedDay,
        sections: [
          _mealSection(
            MealType.dinner,
            const [],
            plannedEntries: [plan('soup', 400), plan('bread', 300)],
            countsPlans: countsPlans,
          ),
        ],
      );

      expect(
        paragraphOf('700 kcal'),
        countsPlans ? findsOneWidget : findsNothing,
      );
      expect(paragraphOf('0 kcal'), findsNothing);
    });
  }

  group('meal targets', () {
    // Breakfast with two foods and dinner with one, on a day of 2,000 kcal.
    final sections = [
      _mealSection(MealType.breakfast, [
        _entry(
          id: 'oats',
          day: selectedDay,
          mealType: MealType.breakfast,
          name: 'Oats',
          kcal: 100,
          protein: 8,
          carbs: 40,
          fat: 6,
        ),
        _entry(
          id: 'yogurt',
          day: selectedDay,
          mealType: MealType.breakfast,
          name: 'Yogurt',
          kcal: 150,
          protein: 12,
          carbs: 15,
          fat: 4,
        ),
      ]),
      _mealSection(MealType.dinner, [
        _entry(
          id: 'pasta',
          day: selectedDay,
          mealType: MealType.dinner,
          name: 'Pasta',
          kcal: 400,
          protein: 18,
          carbs: 70,
          fat: 16,
        ),
      ]),
    ];

    Future<void> pump(
      WidgetTester tester, {
      bool markerOn = true,
      String? shares,
    }) => _pumpMealsSection(
      tester,
      selectedDay: selectedDay,
      sections: sections,
      hasPreferences: true,
      overrides: [
        appPreferencesProvider.overrideWithValue(
          MemoryAppPreferences(
            initialInts: {'diary_pace_marker_v2': markerOn ? 1 : 0},
            initialStrings: {'diary_meal_shares_v1': ?shares},
          ),
        ),
      ],
    );

    String? target(WidgetTester tester, MealType meal) {
      final finder = find.byKey(DiaryMealsSectionKeys.mealKcalOfTarget(meal));
      return finder.evaluate().isEmpty
          ? null
          : plainWords(tester.widget<Text>(finder).textSpan!.toPlainText());
    }

    testWidgets("with the pace marker on, each logged meal's heading shows "
        "its kcal against its part of the day's target", (tester) async {
      await pump(tester);

      // 25 % and 30 % of 2,000 kcal.
      expect(target(tester, MealType.breakfast), '250 / 500 kcal');
      expect(target(tester, MealType.dinner), '400 / 600 kcal');
      // The target replaces the plain total of a meal of several foods.
      expect(paragraphOf('250 kcal'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a meal set to 0 % keeps its plain heading', (tester) async {
      await pump(tester, shares: '0,60,30,10');

      expect(target(tester, MealType.breakfast), isNull);
      expect(paragraphOf('250 kcal'), findsOneWidget);
      expect(target(tester, MealType.dinner), '400 / 600 kcal');
    });

    testWidgets('with the pace marker off the headings show no target', (
      tester,
    ) async {
      await pump(tester, markerOn: false);

      expect(target(tester, MealType.breakfast), isNull);
      expect(target(tester, MealType.dinner), isNull);
      expect(paragraphOf('250 kcal'), findsOneWidget);
    });
  });

  testWidgets('logged meals render groups with readable entry rows', (
    tester,
  ) async {
    await _pumpMealsSection(
      tester,
      selectedDay: selectedDay,
      sections: [
        _mealSection(MealType.breakfast, [
          _entry(
            id: 'oats',
            day: selectedDay,
            mealType: MealType.breakfast,
            name: 'Oats',
            kcal: 100,
            protein: 8,
            carbs: 40,
            fat: 6,
            amount: 80,
          ),
          _entry(
            id: 'yogurt',
            day: selectedDay,
            mealType: MealType.breakfast,
            name: 'Yogurt',
            kcal: 150,
            protein: 12,
            carbs: 15,
            fat: 4,
          ),
        ]),
        _mealSection(MealType.lunch, const []),
        _mealSection(MealType.dinner, [
          _entry(
            id: 'pasta',
            day: selectedDay,
            mealType: MealType.dinner,
            name: 'Pasta',
            kcal: 400,
            protein: 18,
            carbs: 70,
            fat: 16,
          ),
        ]),
        _mealSection(MealType.snack, const []),
      ],
    );

    expect(
      find.byKey(DiaryMealsSectionKeys.mealGroup(MealType.breakfast)),
      findsOneWidget,
    );
    // Only the empty day sits between dashed lines.
    expect(find.byType(DiaryDashedSection), findsNothing);
    expect(
      find.byKey(DiaryMealsSectionKeys.mealGroup(MealType.dinner)),
      findsOneWidget,
    );
    expect(find.text('Lunch'), findsNothing);
    expect(find.text('Snack'), findsNothing);

    expect(find.text('Breakfast'), findsOneWidget);
    expect(paragraphOf('250 kcal'), findsOneWidget);
    // Dinner has one food, so its heading repeats no kcal.
    expect(find.text('Dinner'), findsOneWidget);
    expect(paragraphOf('400 kcal'), findsOneWidget);
    expect(find.text('P 20g · C 55g · F 10g'), findsNothing);

    final oats = find.byKey(DiaryMealsSectionKeys.entryTile('oats'));
    expect(
      find.descendant(of: oats, matching: find.text('Oats')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: oats, matching: paragraphOf('100 kcal')),
      findsOneWidget,
    );
    // Protein, carbs and fat stand in columns with whole grams.
    for (final text in ['P', '8', 'C', '40', 'F', '6']) {
      expect(
        find.descendant(of: oats, matching: find.text(text)),
        findsOneWidget,
        reason: text,
      );
    }
    expect(
      find.descendant(of: oats, matching: find.textContaining('·')),
      findsNothing,
    );
    expect(
      find.descendant(of: oats, matching: find.text('80 g')),
      findsOneWidget,
    );

    final yogurt = find.byKey(DiaryMealsSectionKeys.entryTile('yogurt'));
    expect(
      find.descendant(of: yogurt, matching: find.textContaining(' g')),
      findsNothing,
    );
    expect(find.text('Pasta'), findsOneWidget);
  });

  testWidgets('merges identical foods and expands them on tap', (tester) async {
    DiaryMealEntry oats(String id) => _entry(
      id: id,
      day: selectedDay,
      mealType: MealType.lunch,
      name: 'Oats',
      kcal: 75,
      protein: 2,
      carbs: 12,
      fat: 1,
      amount: 20,
    );

    await _pumpMealsSection(
      tester,
      selectedDay: selectedDay,
      sections: [
        _mealSection(MealType.lunch, [
          oats('oats-1'),
          oats('oats-2'),
          oats('oats-3'),
        ]),
      ],
    );

    expect(find.text('Oats'), findsOneWidget);
    expect(paragraphOf('225 kcal'), findsOneWidget);
    expect(find.text('60 g'), findsOneWidget);
    // The count sits on the image as a badge, not as a line of text.
    expect(find.text('3 entries'), findsNothing);
    final semantics = tester.ensureSemantics();
    expect(find.bySemanticsLabel(RegExp('3 entries')), findsOneWidget);
    semantics.dispose();
    expect(paragraphOf('75 kcal'), findsNothing);

    await tester.tap(find.text('Oats'));
    await tester.pumpAndSettle();

    expect(find.text('Oats'), findsNWidgets(4));
    expect(paragraphOf('75 kcal'), findsNWidgets(3));

    await tester.tap(find.text('Oats').first);
    await tester.pumpAndSettle();

    expect(find.text('Oats'), findsOneWidget);
  });

  testWidgets('a combined entry expands to its foods', (tester) async {
    const food = CalorieEntryBundleComponent(
      name: 'Bread',
      amountLabel: '80 g',
      totalKcal: 190,
      totalProtein: 6,
      totalCarbs: 36,
      totalFat: 2,
    );
    const combined = DiaryMealEntry(
      id: 'combined-1',
      mealType: MealType.lunch,
      name: 'Bread + Gouda',
      totalKcal: 407,
      totalProtein: 21,
      totalCarbs: 36,
      totalFat: 19,
      consumedAmount: 100,
      consumedUnit: ConsumedUnit.grams,
      combinedFoods: [
        food,
        CalorieEntryBundleComponent(
          name: 'Gouda',
          amountLabel: '60 g',
          totalKcal: 217,
          totalProtein: 6,
          totalCarbs: 36,
          totalFat: 2,
        ),
      ],
    );

    await _pumpMealsSection(
      tester,
      selectedDay: selectedDay,
      sections: [
        _mealSection(MealType.lunch, [combined]),
      ],
    );

    expect(find.text('Bread + Gouda'), findsOneWidget);
    expect(find.text('2 foods'), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(DiaryMealsSectionKeys.entryCountBadge),
        matching: find.text('2'),
      ),
      findsOneWidget,
    );
    expect(find.text('100 g'), findsNothing);
    expect(find.text('Gouda'), findsNothing);

    await tester.tap(find.text('Bread + Gouda'));
    await tester.pumpAndSettle();

    expect(find.text('Bread'), findsOneWidget);
    expect(find.text('Gouda'), findsOneWidget);
    expect(find.text('60 g'), findsOneWidget);
    expect(paragraphOf('217 kcal'), findsOneWidget);
  });

  testWidgets('shows retry and reloads after meals load error', (tester) async {
    var shouldFail = true;
    await _pumpDiaryWidget(
      tester,
      DiaryMealsSection(selectedDay: selectedDay),
      overrides: [
        diaryDayDashboardControllerProvider(selectedDay).overrideWith(
          () => FakeDiaryDayDashboardController(
            diaryDashboardErrorStateForTest(StateError('load failed')),
            onRetry: (_) {
              if (shouldFail) {
                return null;
              }
              return diaryDashboardLoadedStateForTest(
                selectedDay: selectedDay,
                mealSections: [
                  _mealSection(MealType.breakfast, [
                    _entry(
                      id: 'oats',
                      day: selectedDay,
                      mealType: MealType.breakfast,
                      name: 'Oats',
                      kcal: 100,
                      protein: 8,
                      carbs: 40,
                      fat: 6,
                    ),
                  ]),
                  _mealSection(MealType.lunch, const []),
                  _mealSection(MealType.dinner, const []),
                  _mealSection(MealType.snack, const []),
                ],
              );
            },
          ),
        ),
      ],
    );

    expect(find.text('Meals could not be loaded'), findsOneWidget);
    expect(find.byKey(DiaryMealsSectionKeys.retryButton), findsOneWidget);

    shouldFail = false;
    await tester.tap(find.byKey(DiaryMealsSectionKeys.retryButton));
    await tester.pumpAndSettle();

    expect(find.text('Meals could not be loaded'), findsNothing);
    expect(find.text('Breakfast'), findsOneWidget);
    expect(find.text('Oats'), findsOneWidget);
  });

  testWidgets('keeps previous meals visible while meals reload', (
    tester,
  ) async {
    final controller = FakeDiaryDayDashboardController(
      diaryDashboardLoadedStateForTest(
        selectedDay: selectedDay,
        mealSections: [
          _mealSection(MealType.breakfast, [
            _entry(
              id: 'oats',
              day: selectedDay,
              mealType: MealType.breakfast,
              name: 'Oats',
              kcal: 100,
              protein: 8,
              carbs: 40,
              fat: 6,
            ),
          ]),
          _mealSection(MealType.lunch, const []),
          _mealSection(MealType.dinner, const []),
          _mealSection(MealType.snack, const []),
        ],
      ),
    );
    final container = ProviderContainer(
      overrides: [
        _planDemand(),
        diaryDayDashboardControllerProvider(selectedDay)
            .overrideWith(() => controller),
      ],
    );
    addTearDown(container.dispose);

    await _pumpMealsSectionWithContainer(
      tester,
      container: container,
      selectedDay: selectedDay,
    );

    expect(find.text('Breakfast'), findsOneWidget);
    expect(find.text('Oats'), findsOneWidget);

    replaceFakeDiaryDashboardState(
      controller,
      controller.state.copyWith(isRefreshing: true),
    );
    await tester.pump();

    expect(find.text('Breakfast'), findsOneWidget);
    expect(find.text('Oats'), findsOneWidget);
    expect(find.byType(DiaryMealsSkeleton), findsNothing);
  });
}

Future<void> _pumpMealsSection(
  WidgetTester tester, {
  required DateTime selectedDay,
  required List<DiaryMealSection> sections,
  DateTime? now,
  List<CalorieEntry> plannedEntries = const [],
  List<CalorieEntry> selectedDayEntries = const [],
  Set<String> shortPlanIds = const {},
  List<Override> overrides = const [],
  bool hasPreferences = false,
}) async {
  await _pumpDiaryWidget(
    tester,
    DiaryMealsSection(selectedDay: selectedDay),
    overrides: [
      if (now != null) clockProvider.overrideWithValue(() => now),
      diaryDayDashboardControllerProvider(selectedDay).overrideWithValue(
        diaryDashboardLoadedStateForTest(
          selectedDay: selectedDay,
          mealSections: sections,
          plannedEntries: plannedEntries,
          selectedDayEntries: selectedDayEntries,
        ),
      ),
      _planDemand(shortPlanIds: shortPlanIds),
      // The meals show plain totals; the targets have their own tests that
      // turn the marker on (it is on for a new install, M36).
      if (!hasPreferences)
        appPreferencesProvider.overrideWithValue(
          MemoryAppPreferences(initialInts: {'diary_pace_marker_v2': 0}),
        ),
      ...overrides,
    ],
  );
}

Future<void> _pumpMealsSectionWithContainer(
  WidgetTester tester, {
  required ProviderContainer container,
  required DateTime selectedDay,
}) async {
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: DiaryMealsSection(selectedDay: selectedDay),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

DiaryMealSection _mealSection(
  MealType mealType,
  List<DiaryMealEntry> entries, {
  List<DiaryMealEntry> plannedEntries = const [],
  bool countsPlans = false,
}) {
  return DiaryMealSection(
    mealType: mealType,
    entries: entries,
    plannedEntries: plannedEntries,
    countsPlans: countsPlans,
    totalKcal: [
      ...entries,
      if (countsPlans) ...plannedEntries,
    ].fold<double>(0, (sum, entry) => sum + entry.totalKcal),
  );
}

DiaryMealEntry _entry({
  required String id,
  required DateTime day,
  required MealType mealType,
  required String name,
  required double kcal,
  required double protein,
  required double carbs,
  required double fat,
  double? amount,
  num? bundleConsumedPortions,
  int? bundleTotalPortions,
  bool nutritionPending = false,
  bool nutritionEstimated = false,
}) {
  return DiaryMealEntry(
    id: id,
    name: name,
    mealType: mealType,
    totalKcal: kcal,
    totalProtein: protein,
    totalCarbs: carbs,
    totalFat: fat,
    consumedAmount: amount,
    consumedUnit: amount == null ? null : ConsumedUnit.grams,
    bundleConsumedPortions: bundleConsumedPortions,
    bundleTotalPortions: bundleTotalPortions,
    nutritionPending: nutritionPending,
    nutritionEstimated: nutritionEstimated,
  );
}

Future<void> _pumpDiaryWidget(
  WidgetTester tester,
  Widget child, {
  List<Override> overrides = const [],
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: Padding(padding: const EdgeInsets.all(16), child: child),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Override _planDemand({Set<String> shortPlanIds = const {}}) =>
    openPlanDemandProvider.overrideWith(
      (ref) async => (
        plannedByItemId: <String, int>{},
        runReservedByItemId: <String, int>{},
        missingByItemId: <String, int>{},
        plannedPortionsByMealId: <String, double>{},
        missingShareByPlanId: {for (final id in shortPlanIds) id: 1.0},
        missingIngredientsByPlanId: const <String, Map<String, int>>{},
        unstockedIngredientsByPlanId:
            const <String, List<PlanUnstockedIngredient>>{},
      ),
    );
