// P4: "Auch planen für…", "Nochmal planen" and "Mahlzeit kopieren" of a recipe
// plan make plans that keep the recipe and its values, and are linked anew
// by the linker (diary RP2, RP8, RP11). Today is Wednesday 2026-12-23.
import 'dart:async';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_entry_edits.dart';
import 'package:yamt/features/calories/domain/calorie_entry_recipe_links.dart';
import 'package:yamt/features/calories/domain/quick_calorie_entry.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_plan_controller.dart';
import 'package:yamt/features/household/application/household_data_scope.dart';
import 'package:yamt/features/inventory/application/prepared_meal_templates.dart';
import 'package:yamt/features/inventory/application/prepared_meals.dart';
import 'package:yamt/features/inventory/application/recipe_plan_linker.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/recipes/application/recipe_last_cook_providers.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

import '../../../../helpers/fake_vorrat_lists.dart';
import '../../../calories/support/fake_planned_entry_repository.dart';
import '../../../inventory/domain/recipe_plan_fixtures.dart';

Future<ProviderContainer> _open(
  FakePlannedEntryRepository repository, {
  List<RecipeLastCook> cooks = const [],
  List<PreparedMeal> meals = const [],
}) async {
  final scope = (
    householdId: 'h1',
    firestore: FakeFirebaseFirestore(),
    cipher: PayloadCipher(await PayloadCipher.newDataKey()),
  );
  final container = ProviderContainer(
    overrides: [
      clockProvider.overrideWithValue(() => planToday),
      householdDataScopeProvider.overrideWithValue(scope),
      plannedEntryRepositoryProvider.overrideWithValue(repository),
      recipeLastCooksProvider.overrideWith((ref) => Stream.value(cooks)),
      preparedMealsProvider.overrideWith(() => FakePreparedMeals.value(meals)),
      preparedMealTemplatesProvider.overrideWith(
        (ref) => Stream.value([recipeOf()]),
      ),
    ],
  );
  addTearDown(container.dispose);
  container.listen(diaryPlanControllerProvider, (_, _) {});
  await pumpEventQueue();
  return container;
}

CalorieEntry _stored(FakePlannedEntryRepository repository, String id) =>
    repository.plans.singleWhere((plan) => plan.id == id);

void main() {
  final cooked = cookOf(cookedAt: dec(22, 18));

  group('Auch planen für…', () {
    test('P4: the copies are the same recipe with the same values', () async {
      final plan = planOf('thu', dec(24, 19), versionId: 'scharf');
      final repository = FakePlannedEntryRepository(plans: [plan]);
      final container = await _open(repository);

      final copies = await container
          .read(diaryPlanControllerProvider.notifier)
          .copyToDays([plan], days: [dec(26), dec(27)]);
      await pumpEventQueue();

      expect(copies, hasLength(2));
      for (final copy in copies!.map((copy) => _stored(repository, copy.id))) {
        expect(copy.bundleSourceTemplateId, 'shakshuka');
        expect(copy.bundleSourceVersionId, 'scharf');
        expect(copy.name, plan.name);
        expect(copy.totalKcal, 324);
        expect(copy.nutritionEstimated, isTrue);
        expect(
          (copy.totalFat, copy.totalCarbs, copy.totalProtein),
          (21, 16, 19),
        );
        expect(copy.bundleConsumedPortions, 1);
        expect(copy.isRecipePlanLinked, isFalse);
      }
    });

    test('P4, RP2: copies of a plan are linked to the cooked meal', () async {
      final plan = planOf('thu', dec(24, 19));
      final repository = FakePlannedEntryRepository(plans: [plan]);
      final container = await _open(
        repository,
        cooks: [cooked],
        meals: [mealOf('m1')],
      );

      final copies = await container
          .read(diaryPlanControllerProvider.notifier)
          .copyToDays([plan], days: [dec(26), dec(27)]);
      await pumpEventQueue();

      expect(
        repository.plans.map((plan) => plan.bundleSourcePreparedMealId),
        everyElement('m1'),
      );
      expect(repository.plans, hasLength(3));
      for (final copy in copies!.map((copy) => _stored(repository, copy.id))) {
        expect(copy.totalKcal, 351);
        expect(copy.nutritionEstimated, isFalse);
      }
    });

    test('RP8: a copy of a linked plan does not hold the portion twice, the '
        'later day falls back to the last cooking', () async {
      final repository = FakePlannedEntryRepository(
        plans: [planOf('thu', dec(24, 19))],
      );
      final container = await _open(
        repository,
        cooks: [cooked],
        meals: [mealOf('m1', left: 1)],
      );
      await container.read(recipePlanLinkerProvider.notifier).link();
      final linked = _stored(repository, 'thu');
      expect(linked.bundleSourcePreparedMealId, 'm1');

      final copies = await container
          .read(diaryPlanControllerProvider.notifier)
          .copyToDays([linked], days: [dec(26)]);
      await pumpEventQueue();

      expect(_stored(repository, 'thu').bundleSourcePreparedMealId, 'm1');
      final copy = _stored(repository, copies!.single.id);
      expect(copy.isRecipePlanLinked, isFalse);
      expect(copy.bundleSourceTemplateId, 'shakshuka');
      expect(copy.totalKcal, 351);
      expect(copy.nutritionEstimated, isFalse);
    });
  });

  group('Mahlzeit kopieren', () {
    test('P4: a recipe plan keeps recipe and values, a food stays a '
        'food', () async {
      final recipe = planOf('thu', dec(24, 19));
      final bread = buildQuickCalorieEntry(
        id: 'bread',
        userId: 'user-1',
        name: 'Brot',
        mealType: MealType.dinner,
        loggedAt: dec(24, 19),
        now: dec(20),
        kcal: 200,
      );
      final repository = FakePlannedEntryRepository(plans: [recipe, bread]);
      final container = await _open(repository);

      final copies = await container
          .read(diaryPlanControllerProvider.notifier)
          .copyToDays([recipe, bread], days: [dec(26)]);
      await pumpEventQueue();

      final (recipeCopy, breadCopy) = (
        _stored(repository, copies![0].id),
        _stored(repository, copies[1].id),
      );
      expect(recipeCopy.bundleSourceTemplateId, 'shakshuka');
      expect(recipeCopy.totalKcal, 324);
      expect(recipeCopy.nutritionEstimated, isTrue);
      expect(recipeCopy.mealType, MealType.dinner);
      expect(breadCopy.bundleSourceTemplateId, isNull);
      expect(breadCopy.totalKcal, 200);
    });

    test('P4, RP3: copies are linked earliest day first, the rest show the '
        'last cooking', () async {
      final recipe = planOf('thu', dec(24, 19));
      final repository = FakePlannedEntryRepository(plans: [recipe]);
      final container = await _open(
        repository,
        cooks: [
          cookOf(
            cookedAt: dec(22, 18),
            runPortions: 2,
            kcal: 702,
            meals: [('m1', 2, false)],
          ),
        ],
        meals: [mealOf('m1', portions: 2, kcal: 702)],
      );

      await container
          .read(diaryPlanControllerProvider.notifier)
          .copyToDays([recipe], days: [dec(25), dec(26)]);
      await pumpEventQueue();

      final byDay = [...repository.plans]
        ..sort((a, b) => a.loggedAt.compareTo(b.loggedAt));
      expect(byDay.map((plan) => plan.isRecipePlanLinked), [true, true, false]);
      expect(byDay.map((plan) => plan.totalKcal), everyElement(351));
    });
  });

  group('Nochmal planen', () {
    // An eaten entry of a plan that was linked to the meal m1.
    final eaten = planOf('eaten', dec(23)).copyWith(
      bundleSourcePreparedMealId: 'm1',
      totalKcal: 351,
      nutritionEstimated: false,
    );

    test('P4: the new plan is the same recipe with the same values', () {
      final again = planCalorieEntryAgain(
        eaten,
        id: 'again',
        day: dec(25),
        now: planToday,
      );

      expect(again.bundleSourceTemplateId, 'shakshuka');
      expect(again.name, eaten.name);
      expect(again.totalKcal, 351);
      expect(again.nutritionEstimated, isFalse);
      expect(again.bundleConsumedPortions, 1);
      expect(again.mealType, eaten.mealType);
      expect(again.createdAt, planToday);
    });

    test('P4, RP2: the new plan is linked anew to a free portion', () async {
      final again = planCalorieEntryAgain(
        eaten,
        id: 'again',
        day: dec(25),
        now: planToday,
      );
      final repository = FakePlannedEntryRepository();
      final container = await _open(
        repository,
        cooks: [cooked],
        meals: [mealOf('m1', left: 3)],
      );

      await container.read(diaryPlanControllerProvider.notifier).plan(again);
      await pumpEventQueue();

      final stored = _stored(repository, 'again');
      expect(stored.bundleSourcePreparedMealId, 'm1');
      expect(stored.totalKcal, 351);
    });

    test('P4, RP11: no free portion, the new plan keeps the values but is '
        'not linked', () async {
      final again = planCalorieEntryAgain(
        eaten,
        id: 'again',
        day: dec(25),
        now: planToday,
      );
      final repository = FakePlannedEntryRepository();
      final container = await _open(
        repository,
        cooks: [cooked],
        meals: [mealOf('m1', left: 0)],
      );

      await container.read(diaryPlanControllerProvider.notifier).plan(again);
      await pumpEventQueue();

      final stored = _stored(repository, 'again');
      expect(stored.isRecipePlanLinked, isFalse);
      expect(stored.bundleSourceTemplateId, 'shakshuka');
      expect(stored.totalKcal, 351);
      expect(stored.nutritionEstimated, isFalse);
    });
  });
}
