import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/calories/application/calorie_entry_saver.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_entry_delete_result.dart';
import 'package:yamt/features/calories/domain/calorie_entry_recipe_links.dart';
import 'package:yamt/features/calories/domain/planned_recipe_cooking.dart';
import 'package:yamt/features/inventory/application/recipe_plan_take_service.dart';
import 'package:yamt/features/inventory/data/'
    'prepared_meal_calorie_entry_commit_store.dart';
import 'package:yamt/features/inventory/domain/inventory_exceptions.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_component.dart';

import '../../calories/support/fake_planned_entry_repository.dart';

/// Takes the entry as asked, or refuses it.
class _Store implements PreparedMealCalorieEntryCommitStore {
  new({this.accepts = true});

  final bool accepts;
  final committed = <CalorieEntry>[];

  @override
  Future<bool> saveEntryAndRetakePreparedMeals({required CalorieEntry entry}) =>
      commitEntryAndPreparedMeal(entry: entry);

  @override
  Future<bool> commitEntryAndPreparedMeal({required CalorieEntry entry}) async {
    if (accepts) committed.add(entry);
    return accepts;
  }

  @override
  Future<CalorieEntryDeleteResult> deleteEntryAndRestorePreparedMeal({
    required CalorieEntry entry,
  }) async => const CalorieEntryDeleteResult.success(restoredToInventory: true);
}

final _day = DateTime(2026, 12, 24, 19);

PreparedMeal _meal(String id) => PreparedMeal(
  id: id,
  name: id,
  totalPortions: 4,
  remainingPortions: 4,
  totalKcal: 800,
  totalProtein: 40,
  totalCarbs: 80,
  totalFat: 20,
  createdAt: DateTime(2026, 12, 23),
  updatedAt: DateTime(2026, 12, 23),
  components: const <PreparedMealComponent>[],
);

CalorieEntry _plan() =>
    CalorieEntry.bundle(
      id: 'plan-1',
      userId: 'user-1',
      name: 'Nudeln mit Soße',
      mealType: MealType.dinner,
      totalKcal: 400,
      totalProtein: 20,
      totalCarbs: 40,
      totalFat: 10,
      bundleSourcePreparedMealId: 'x',
      bundleConsumedPortions: 1,
      bundleTotalPortions: 4,
      bundleComponents: const [],
      loggedAt: _day,
      createdAt: _day,
      updatedAt: _day,
    ).copyWith(
      bundleSourcePreparedMealId: null,
      bundleSourceTemplateId: 'nudeln-mit-sosse',
      recipeCooking: const PlannedRecipeCooking(
        cookingId: 'c1',
        mealIds: ['nudeln', 'sosse'],
        portions: 4,
        totalKcal: 1600,
      ),
    );

({
  RecipePlanTakeService service,
  FakePlannedEntryRepository plans,
  _Store store,
  List<CalorieEntry> saved,
})
_world({bool storeAccepts = true, bool saverThrows = false}) {
  final plans = FakePlannedEntryRepository(plans: [_plan()]);
  final store = _Store(accepts: storeAccepts);
  final saved = <CalorieEntry>[];
  final container = ProviderContainer(
    overrides: [
      plannedEntryRepositoryProvider.overrideWithValue(plans),
      preparedMealCalorieEntryCommitStoreProvider.overrideWithValue(store),
      clockProvider.overrideWithValue(() => _day),
      calorieEntrySaverProvider.overrideWithValue((
        entry, {
        scannedSourceRef,
        persistEntry,
      }) async {
        if (saverThrows) throw StateError('offline');
        saved.add(entry);
        return await persistEntry!(entry);
      }),
    ],
  );
  addTearDown(container.dispose);
  return (
    service: container.read(recipePlanTakeServiceProvider),
    plans: plans,
    store: store,
    saved: saved,
  );
}

void main() {
  test(
    'RP12: several meals are eaten as one entry and the plan is gone',
    () async {
      final world = _world();

      final entry = await world.service.accept(_plan(), [
        (meal: _meal('nudeln'), portions: 1),
        (meal: _meal('sosse'), portions: 1),
      ]);

      expect(entry.takenPortionsByMealId, {'nudeln': 1, 'sosse': 1});
      expect(entry.mealType, MealType.dinner);
      expect(entry.name, 'Nudeln mit Soße');
      expect(world.store.committed, [entry]);
      expect(world.plans.plans, isEmpty);
    },
  );

  test('RP12: one meal eaten is an entry of that meal', () async {
    final world = _world();

    final entry = await world.service.accept(_plan(), [
      (meal: _meal('nudeln'), portions: 2),
    ]);

    expect(entry.bundleSourcePreparedMealId, 'nudeln');
    expect(entry.bundleConsumedPortions, 2);
    expect(world.plans.plans, isEmpty);
  });

  test('RP12: a write that is refused keeps the plan', () async {
    final world = _world(storeAccepts: false);

    await expectLater(
      world.service.accept(_plan(), [
        (meal: _meal('nudeln'), portions: 1),
        (meal: _meal('sosse'), portions: 1),
      ]),
      throwsA(isA<PlanAcceptFailedException>()),
    );

    expect(world.plans.plans.map((plan) => plan.id), ['plan-1']);
    expect(world.store.committed, isEmpty);
  });

  test('RP12: a write that throws keeps the plan', () async {
    final world = _world(saverThrows: true);

    await expectLater(
      world.service.accept(_plan(), [
        (meal: _meal('nudeln'), portions: 1),
        (meal: _meal('sosse'), portions: 1),
      ]),
      throwsStateError,
    );

    expect(world.plans.plans.map((plan) => plan.id), ['plan-1']);
  });

  group('GP8: a plan without a meal', () {
    final open = _plan().copyWith(withoutMeal: true);
    final taken = [
      (meal: _meal('nudeln'), portions: 1),
      (meal: _meal('sosse'), portions: 1),
    ];

    test('is eaten in the meal the user picked', () async {
      for (final some in [taken, taken.take(1).toList()]) {
        final entry = await _world().service.accept(
          open,
          some,
          mealType: MealType.lunch,
        );

        expect(entry.mealType, MealType.lunch);
        expect(entry.isWithoutMeal, isFalse);
      }
    });

    test('is never eaten without a picked meal, and stays', () async {
      final world = _world();

      await expectLater(
        world.service.accept(open, taken),
        throwsA(isA<PlanAcceptFailedException>()),
      );

      expect(world.plans.plans.map((plan) => plan.id), ['plan-1']);
      expect(world.store.committed, isEmpty);
    });

    test('is back without a meal when eating fails', () async {
      final world = _world(storeAccepts: false);

      await expectLater(
        world.service.accept(open, taken, mealType: MealType.lunch),
        throwsA(isA<PlanAcceptFailedException>()),
      );

      expect(world.plans.plans.single.isWithoutMeal, isTrue);
    });
  });
}
