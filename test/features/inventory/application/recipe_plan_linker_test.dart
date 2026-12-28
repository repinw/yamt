// RecipePlanLinker: when the rules of relinkRecipePlans run and what the
// runner writes (diary RP2, RP7, RP9). Today is Wednesday 2026-12-23.
import 'dart:async';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/calories/application/calorie_overview_revision_provider.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_entry_recipe_links.dart';
import 'package:yamt/features/household/application/household_data_scope.dart';
import 'package:yamt/features/inventory/application/prepared_meal_templates.dart';
import 'package:yamt/features/inventory/application/prepared_meals.dart';
import 'package:yamt/features/inventory/application/recipe_plan_linker.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/recipes/application/recipe_last_cook_providers.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

import '../../../helpers/fake_vorrat_lists.dart';
import '../../calories/support/fake_planned_entry_repository.dart';
import '../domain/recipe_plan_fixtures.dart';

/// Plans in memory that count what the runner does to them.
class _Plans extends FakePlannedEntryRepository {
  new({super.plans});

  int loads = 0;
  final updated = <String>[];

  /// Called after the plans were read the [loads]th time.
  void Function(int loads)? afterLoad;

  @override
  Future<List<CalorieEntry>> loadPlannedEntries(
    DateTime first,
    DateTime last,
  ) async {
    final read = await super.loadPlannedEntries(first, last);
    afterLoad?.call(++loads);
    return read;
  }

  @override
  Future<CalorieEntry> updatePlannedEntry(CalorieEntry entry) {
    updated.add(entry.id);
    return super.updatePlannedEntry(entry);
  }
}

late HouseholdDataScope _scope;

class _Stage {
  new(this.container, this.plans, this.cooks, this.meals, this.templates);

  final ProviderContainer container;
  final _Plans plans;
  final StreamController<List<RecipeLastCook>> cooks;
  final StreamController<List<PreparedMeal>> meals;
  final StreamController<List<PreparedMeal>> templates;

  RecipePlanLinker get linker =>
      container.read(recipePlanLinkerProvider.notifier);

  int get revision => container.read(calorieOverviewRevisionProvider);

  CalorieEntry plan(String id) =>
      plans.plans.singleWhere((plan) => plan.id == id);

  /// Lets the lists answer, as they do once the household is read.
  Future<void> feed({
    List<RecipeLastCook> cooks = const [],
    List<PreparedMeal> meals = const [],
    List<PreparedMeal>? templates,
  }) async {
    this.cooks.add(cooks);
    this.meals.add(meals);
    this.templates.add(templates ?? [recipeOf()]);
    await pumpEventQueue();
  }
}

_Stage _stage({List<CalorieEntry> plans = const [], bool signedIn = true}) {
  final repository = _Plans(plans: [...plans]);
  final cooks = StreamController<List<RecipeLastCook>>.broadcast();
  final meals = StreamController<List<PreparedMeal>>.broadcast();
  final templates = StreamController<List<PreparedMeal>>.broadcast();
  addTearDown(() async {
    await cooks.close();
    await meals.close();
    await templates.close();
  });
  final container = ProviderContainer(
    overrides: [
      clockProvider.overrideWithValue(() => planToday),
      householdDataScopeProvider.overrideWithValue(signedIn ? _scope : null),
      plannedEntryRepositoryProvider.overrideWithValue(repository),
      recipeLastCooksProvider.overrideWith((ref) => cooks.stream),
      preparedMealsProvider.overrideWith(() => FakePreparedMeals(meals.stream)),
      preparedMealTemplatesProvider.overrideWith((ref) => templates.stream),
    ],
  );
  addTearDown(container.dispose);
  container.listen(recipePlanLinkerProvider, (_, _) {});
  return _Stage(container, repository, cooks, meals, templates);
}

void main() {
  setUpAll(() async {
    _scope = (
      householdId: 'h1',
      firestore: FakeFirebaseFirestore(),
      cipher: PayloadCipher(await PayloadCipher.newDataKey()),
    );
  });

  final cooked = cookOf(cookedAt: dec(22, 18));

  test('RP2, RP9: a cooking that arrives links the plans by itself', () async {
    final stage = _stage(plans: [planOf('thu', dec(24))]);

    await stage.feed(cooks: [cooked], meals: [mealOf('m1')]);

    expect(stage.plan('thu').bundleSourcePreparedMealId, 'm1');
    expect(stage.plan('thu').totalKcal, 351);
    expect(stage.revision, greaterThan(0), reason: 'the diary is told');
  });

  test('link() resolves with the plans it changed', () async {
    final stage = _stage(plans: [planOf('thu', dec(24))]);
    await stage.feed(cooks: [cooked], meals: [mealOf('m1')]);
    // A plan made after the lists were read, as a new plan of the sheet.
    stage.plans.plans.add(planOf('fri', dec(25), madeAt: dec(23, 10)));

    final changed = await stage.linker.link();

    expect(changed.map((plan) => plan.id), ['fri']);
    expect(stage.plan('fri').bundleSourcePreparedMealId, 'm1');
  });

  group('no run while a list is not ready', () {
    test('loading: nothing is written until it has answered', () async {
      final stage = _stage(plans: [planOf('thu', dec(24))]);
      stage.cooks.add([cooked]);
      stage.templates.add([recipeOf()]);
      await pumpEventQueue();

      var done = false;
      unawaited(stage.linker.link().then((_) => done = true));
      await pumpEventQueue();

      expect(done, isFalse, reason: 'the meals are still loading');
      expect(stage.plans.updated, isEmpty);
      expect(stage.plan('thu').isRecipePlanLinked, isFalse);

      stage.meals.add([mealOf('m1')]);
      await pumpEventQueue();

      expect(done, isTrue);
      expect(stage.plan('thu').bundleSourcePreparedMealId, 'm1');
    });

    for (final failing in ['cookings', 'meals', 'recipes']) {
      test('failed $failing: linked plans are not unlinked', () async {
        final linked = relink(
          [planOf('thu', dec(24))],
          cooks: [cooked],
          meals: [mealOf('m1')],
        ).plans;
        final stage = _stage(plans: linked);
        // What a run on the wrong data would do: unlink the plan, because the
        // lists that did not fail are empty.
        switch (failing) {
          case 'cookings':
            stage.cooks.addError(StateError('cookings failed'));
            stage.meals.add(const []);
            stage.templates.add([recipeOf()]);
          case 'meals':
            stage.cooks.add(const []);
            stage.meals.addError(StateError('meals failed'));
            stage.templates.add([recipeOf()]);
          case _:
            stage.cooks.add(const []);
            stage.meals.add(const []);
            stage.templates.addError(StateError('recipes failed'));
        }
        await pumpEventQueue();

        final changed = await stage.linker.link();

        expect(changed, isEmpty);
        expect(stage.plans.updated, isEmpty);
        expect(stage.plan('thu').bundleSourcePreparedMealId, 'm1');
      });
    }

    test('signed out: nothing runs', () async {
      final stage = _stage(plans: [planOf('thu', dec(24))], signedIn: false);
      await stage.feed(cooks: [cooked], meals: [mealOf('m1')]);

      expect(await stage.linker.link(), isEmpty);
      expect(stage.plans.loads, 0);
      expect(stage.plan('thu').isRecipePlanLinked, isFalse);
    });
  });

  group('a plan changed meanwhile', () {
    test(
      'RP5: a plan deleted or eaten meanwhile is not brought back',
      () async {
        final stage = _stage(
          plans: [planOf('thu', dec(24)), planOf('fri', dec(25))],
        );
        stage.plans.afterLoad = (loads) {
          if (loads == 1) stage.plans.plans.removeWhere((p) => p.id == 'thu');
        };

        await stage.feed(cooks: [cooked], meals: [mealOf('m1')]);

        expect(stage.plans.plans.map((plan) => plan.id), ['fri']);
        expect(stage.plans.updated, ['fri']);
        expect(stage.plan('fri').bundleSourcePreparedMealId, 'm1');
      },
    );

    test('a plan the cook changed meanwhile is left alone', () async {
      final stage = _stage(
        plans: [planOf('thu', dec(24)), planOf('fri', dec(25))],
      );
      stage.plans.afterLoad = (loads) {
        // Every run finds the plan changed between its two reads.
        if (loads.isOdd) {
          final index = stage.plans.plans.indexWhere((p) => p.id == 'thu');
          stage.plans.plans[index] = stage.plans.plans[index].copyWith(
            updatedAt: dec(23, 10 + loads),
          );
        }
      };

      await stage.feed(cooks: [cooked], meals: [mealOf('m1')]);

      expect(stage.plans.updated, ['fri']);
      expect(stage.plan('thu').isRecipePlanLinked, isFalse);
    });
  });

  group('no write when nothing changed', () {
    test('a run on plans that follow the lists writes nothing', () async {
      final stage = _stage(plans: [planOf('thu', dec(24))]);
      await stage.feed(cooks: [cooked], meals: [mealOf('m1')]);
      final writes = stage.plans.updated.length;
      final revision = stage.revision;

      final changed = await stage.linker.link();

      expect(changed, isEmpty);
      expect(stage.plans.updated.length, writes);
      expect(stage.revision, revision, reason: 'the diary is not told');
    });

    test('plans of no recipe are never written', () async {
      final food = planOf(
        'food',
        dec(24),
      ).copyWith(bundleSourceTemplateId: null);
      final stage = _stage(plans: [food]);

      await stage.feed(cooks: [cooked], meals: [mealOf('m1')]);
      await stage.linker.link();

      expect(stage.plans.updated, isEmpty);
      expect(stage.revision, 0);
    });

    test(
      'one run per change: a second list change reads the plans again',
      () async {
        final stage = _stage(plans: [planOf('thu', dec(24))]);
        await stage.feed(cooks: [cooked], meals: [mealOf('m1')]);

        stage.meals.add([mealOf('m1', left: 0)]);
        await pumpEventQueue();

        expect(stage.plan('thu').isRecipePlanLinked, isFalse);
        expect(stage.plan('thu').totalKcal, 351);
        expect(stage.plans.updated, ['thu', 'thu']);
      },
    );
  });
}
