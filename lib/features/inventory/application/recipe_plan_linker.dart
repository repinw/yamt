import 'dart:async';
import 'dart:developer' show log;

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/utils/date_utils.dart';
import 'package:yamt/features/calories/application/calorie_overview_revision_provider.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/diary_day_window.dart';
import 'package:yamt/features/household/application/household_data_scope.dart';
import 'package:yamt/features/inventory/application/prepared_meal_templates.dart';
import 'package:yamt/features/inventory/application/prepared_meals.dart';
import 'package:yamt/features/inventory/application/recipe_versions.dart';
import 'package:yamt/features/inventory/domain/recipe_plan_links.dart';
import 'package:yamt/features/inventory/domain/recipe_version.dart';
import 'package:yamt/features/recipes/application/recipe_last_cook_providers.dart';

part 'recipe_plan_linker.g.dart';

/// Keeps the recipe plans in step with what was cooked (see
/// [relinkRecipePlans]), on every change of the cookings, the Vorrat meals or
/// the recipes. It runs while the app watches it.
///
/// shortcut: only this user's own plans, and only while this device runs the
/// app; a plan of another member follows when their app runs.
@riverpod
class RecipePlanLinker extends _$RecipePlanLinker {
  Future<void>? _running;
  Future<List<CalorieEntry>>? _waiting;

  @override
  void build() {
    void changed(Object? previous, Object? next) => unawaited(link());
    ref
      ..listen(recipeLastCooksProvider, changed, onError: _logFailure)
      ..listen(preparedMealsProvider, changed, onError: _logFailure)
      ..listen(preparedMealTemplatesProvider, changed, onError: _logFailure)
      ..listen(allRecipeVersionsProvider, changed, onError: _logFailure)
      // At app start the lists may come before the plans can be read.
      ..listen(plannedEntryRepositoryProvider, changed);
  }

  /// Links the plans now and resolves with those it changed. One run at a
  /// time; calls during a run share the one after it. A failure is logged,
  /// and the next change tries again.
  Future<List<CalorieEntry>> link() => _waiting ??= _runNext();

  Future<List<CalorieEntry>> _runNext() async {
    // A caller only reads the linker, so it keeps itself until the run ends.
    final keepAlive = ref.keepAlive();
    try {
      await _running;
      _waiting = null;
      // The app may be gone by the time a queued run starts.
      if (!ref.mounted) return const [];
      final run = _run();
      _running = run;
      return await run;
    } finally {
      keepAlive.close();
    }
  }

  Future<List<CalorieEntry>> _run() async {
    try {
      if (ref.read(householdDataScopeProvider) == null ||
          ref.read(recipeLastCooksProvider).hasError ||
          ref.read(preparedMealsProvider).hasError ||
          ref.read(preparedMealTemplatesProvider).hasError) {
        return const [];
      }
      final repository = ref.read(plannedEntryRepositoryProvider);
      final today = dateOnly(ref.read(clockProvider)());
      // All four are listened to before the first await, while ref lives.
      final (lastCooks, meals, templates, versions) = await (
        _read(recipeLastCooksProvider.future),
        _read(preparedMealsProvider.future),
        _read(preparedMealTemplatesProvider.future),
        _versions(),
      ).wait;
      Future<List<CalorieEntry>> load() => repository.loadPlannedEntries(
        addLocalDays(today, -diaryOverduePlanLookbackDays),
        addLocalDays(today, diaryPlanAheadDayCount),
      );
      final plans = await load();
      final changes = relinkRecipePlans(
        plans: plans,
        lastCooks: lastCooks,
        meals: meals,
        templates: templates,
        versions: versions,
        today: today,
      );
      if (changes.isEmpty) return const [];
      // An accept, a delete, or a change since the read must not be undone.
      final read = {for (final plan in plans) plan.id: plan.updatedAt};
      final now = {for (final plan in await load()) plan.id: plan.updatedAt};
      final saved = [
        for (final plan in changes)
          if (now[plan.id] == read[plan.id]) plan,
      ];
      for (final plan in saved) {
        await repository.updatePlannedEntry(plan);
      }
      if (ref.mounted) {
        ref.read(calorieOverviewRevisionProvider.notifier).markChanged();
      }
      return saved;
    } on Object catch (error, stackTrace) {
      _logFailure(error, stackTrace);
      return const [];
    }
  }

  // Without the Fassungen, their plans keep their values.
  Future<List<RecipeVersion>> _versions() async {
    try {
      return await _read(allRecipeVersionsProvider.future);
    } on Object catch (error, stackTrace) {
      _logFailure(error, stackTrace);
      return const [];
    }
  }

  /// The first value of [list], listened so it is not disposed while it
  /// loads.
  Future<T> _read<T>(ProviderListenable<Future<T>> list) async {
    final subscription = ref.listen(list, (_, _) {});
    try {
      return await subscription.read();
    } finally {
      subscription.close();
    }
  }

  static void _logFailure(Object error, StackTrace stackTrace) => log(
    'Recipe plans were not linked.',
    name: 'RecipePlanLinker',
    error: error,
    stackTrace: stackTrace,
  );
}
