import 'dart:developer' show log;

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/utils/date_utils.dart';
import 'package:yamt/core/utils/serialized_mutation_queue.dart';
import 'package:yamt/features/calories/application/calorie_overview_revision_provider.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/diary_day_window.dart';
import 'package:yamt/features/inventory/application/prepared_meal_diary_entry.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_rules.dart';

part 'prepared_meal_reminder_plan_service.g.dart';

const _logName = 'PreparedMealReminderPlanService';

/// What the plan refreshes share across rebuilds of
/// [preparedMealReminderPlanServiceProvider].
@Riverpod(keepAlive: true)
PreparedMealPlanRefreshes preparedMealPlanRefreshes(Ref ref) =>
    PreparedMealPlanRefreshes();

/// The state of the plan refreshes.
class PreparedMealPlanRefreshes {
  /// Runs the refreshes one after the other.
  final queue = SerializedMutationQueue();

  /// How many refreshes wait or run.
  int unfinished = 0;

  /// When a refresh wrote each plan last.
  final writtenAt = <String, DateTime>{};
}

/// The reminder plans service.
@riverpod
PreparedMealReminderPlanService preparedMealReminderPlanService(Ref ref) {
  return PreparedMealReminderPlanService(
    plans: ref.watch(plannedEntryRepositoryProvider),
    refreshes: ref.watch(preparedMealPlanRefreshesProvider),
    overviewRevision: ref.watch(calorieOverviewRevisionProvider.notifier),
    clock: ref.watch(clockProvider),
  );
}

/// Keeps the plans of a cooked meal in step with its rows: a reminder
/// without kcal while a row is open, a plan with the meal's values once
/// none is. Plans of Kochbuch recipes are the job of `RecipePlanLinker`.
///
/// shortcut: only the device that changes the rows rewrites its own plans;
/// a plan of a meal changed elsewhere keeps its kind until it is accepted,
/// which eats the meal as it is then.
class PreparedMealReminderPlanService {
  /// Creates the service.
  const new({
    required this._plans,
    required this._refreshes,
    required this._overviewRevision,
    required this._clock,
  });

  final PlannedEntryRepository _plans;
  final PreparedMealPlanRefreshes _refreshes;
  final CalorieOverviewRevision _overviewRevision;
  final DateTime Function() _clock;

  /// Rewrites each plan of [meal], just saved over [previous], whose kind no
  /// longer fits it: reminders get its values once no row is open, and plans
  /// turn back into reminders when a row opens again. A change that opened or
  /// completed the meal rewrites all its plans, as a read may miss the kind
  /// that the refresh before it wrote.
  ///
  /// [meal] is taken as saved and not read again: the save does not wait for
  /// its batch, and on Android a read that starts right after it can answer
  /// without it.
  ///
  /// Refreshes run one after the other in the order of these calls. Completes
  /// when this one is done, or at once while an earlier one still runs, so no
  /// save waits for the reads of another. A failure is only logged.
  Future<void> refresh(PreparedMeal meal, {required PreparedMeal previous}) {
    final pending = meal.hasPendingRecipeIngredients;
    final kindChanged = previous.hasPendingRecipeIngredients != pending;
    final first = _refreshes.unfinished == 0;
    _refreshes.unfinished++;
    final done = _refreshes.queue.enqueue(() async {
      try {
        await _rewrite(
          (plan) =>
              plan.bundleSourcePreparedMealId == meal.id &&
                  (kindChanged || plan.nutritionPending != pending)
              ? preparedMealPlanWithPortions(
                  plan,
                  meal,
                  preparedMealPlanShare(plan, meal),
                  now: _clock,
                )
              : null,
        );
      } on Object catch (error, stackTrace) {
        log(
          'Plans of ${meal.id} kept their kind.',
          name: _logName,
          error: error,
          stackTrace: stackTrace,
        );
      } finally {
        _refreshes.unfinished--;
      }
    });
    return first ? done : Future<void>.value();
  }

  /// Saves the plans that [rewrite] gives for the open and overdue plans; a
  /// plan it gives null for stays.
  Future<void> _rewrite(
    CalorieEntry? Function(CalorieEntry plan) rewrite,
  ) async {
    final today = dateOnly(_clock());
    Future<List<CalorieEntry>> load() => _plans.loadPlannedEntries(
      addLocalDays(today, -diaryOverduePlanLookbackDays),
      addLocalDays(today, diaryPlanAheadDayCount),
    );
    final rewritten = [
      for (final plan in await load())
        if (rewrite(plan) case final next?) (before: plan, next: next),
    ];
    if (rewritten.isEmpty) {
      return;
    }
    // An accept, a delete, or a change since the read must not be undone.
    final stored = {for (final plan in await load()) plan.id: plan};
    for (final (:before, :next) in rewritten) {
      final plan = stored[before.id];
      if (plan == null) {
        continue;
      }
      // The first read may have missed what a refresh wrote, which is then
      // not a change by someone else.
      final written = _refreshes.writtenAt[plan.id];
      if (plan.updatedAt == before.updatedAt ||
          (written?.isAtSameMomentAs(plan.updatedAt) ?? false)) {
        final saved = await _plans.updatePlannedEntry(next);
        _refreshes.writtenAt[next.id] = saved.updatedAt;
      }
    }
    _overviewRevision.markChanged();
  }
}
