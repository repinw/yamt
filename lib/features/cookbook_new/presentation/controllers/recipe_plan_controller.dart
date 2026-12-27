import 'dart:developer' show log;

import 'package:collection/collection.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/utils/date_utils.dart';
import 'package:yamt/features/calories/application/calorie_day_log_service.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/cookbook_new/application/last_time_answers.dart';
import 'package:yamt/features/cookbook_new/domain/last_time.dart';
import 'package:yamt/features/cookbook_new/presentation/models/recipe_view.dart';
import 'package:yamt/features/inventory/application/prepared_meal_templates.dart';
import 'package:yamt/features/inventory/application/recipe_plan_linker.dart';
import 'package:yamt/features/inventory/application/recipe_versions.dart';
import 'package:yamt/features/inventory/application/template_plan_entry.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/recipe_plan_values.dart';
import 'package:yamt/features/recipes/application/recipe_last_cook_providers.dart';
import 'package:yamt/features/recipes/domain/newest_last_cook.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

part 'recipe_plan_controller.g.dart';

/// How long planning waits for the plans to be linked to what is cooked.
const _linkWait = Duration(seconds: 1);

/// What planning a Fassung of a recipe takes: the recipe as that Fassung
/// cooks it, the version its plans keep, and the values of one portion.
typedef RecipePlanTarget = ({
  PreparedMeal recipe,
  String? versionId,
  RecipePlanValues values,
});

/// What planning the Fassung [versionId] of the recipe [recipeId] takes, see
/// [recipePlanValues]; `null` is the Original, [lastCookVersionId] the
/// recipe's last cooking. `null` without values, so it cannot be planned. A
/// running cook run changes nothing. A last cooking that cannot be read
/// leaves the estimate.
@riverpod
RecipePlanTarget? recipePlanTarget(
  Ref ref,
  String recipeId,
  String? versionId,
) {
  final saved = ref
      .watch(preparedMealTemplatesProvider)
      .value
      ?.firstWhereOrNull((template) => template.id == recipeId);
  if (saved == null) {
    return null;
  }
  final lastCooks = [
    for (final last
        in ref.watch(recipeLastCooksProvider).value ?? const <RecipeLastCook>[])
      if (last.recipeId == recipeId) last,
  ];
  final newest = versionId == lastCookVersionId
      ? newestLastCookPerRecipe(lastCooks)[recipeId]
      : null;
  final PreparedMeal? cooked;
  if (newest != null) {
    cooked = lastTimeRecipe(
      saved,
      newest,
      answers: ref.watch(lastTimeAnswersStateProvider(newest.cookingId)),
    ).version.applyTo(saved);
  } else if (versionId != null) {
    cooked = ref
        .watch(recipeVersionsProvider(recipeId))
        .value
        ?.firstWhereOrNull((version) => version.id == versionId)
        ?.applyTo(saved);
  } else {
    cooked = saved;
  }
  // "Wie letztes Mal" is no Fassung: the plan keeps the one of the cooking.
  final planned = newest == null ? versionId : newest.versionId;
  final values = recipePlanValues(saved, planned, lastCooks, cooked: cooked);
  return values == null
      ? null
      : (recipe: cooked ?? saved, versionId: planned, values: values);
}

/// Plans the recipe [recipeId] and takes the plans back.
@riverpod
class RecipePlanController extends _$RecipePlanController {
  @override
  void build(String recipeId) {}

  /// Plans one portion of the Fassung [versionId] of the recipe on each of
  /// [days] for [mealType] ([recipePlanTargetProvider]). Returns the plans,
  /// linked to what is cooked already when that takes at most [_linkWait], or
  /// `null` when it has no values or saving failed.
  Future<List<CalorieEntry>?> planOnDays(
    List<DateTime> days,
    MealType mealType, {
    String? versionId,
  }) async {
    final link = ref.keepAlive();
    final target = ref.listen(
      recipePlanTargetProvider(recipeId, versionId),
      (_, _) {},
    );
    try {
      await _loadVersions(versionId);
      final now = ref.read(clockProvider)();
      final planned = target.read();
      if (planned == null) {
        return null;
      }
      final plans = [
        for (final day in days)
          newRecipePlan(
            id: const Uuid().v4(),
            recipe: planned.recipe,
            versionId: planned.versionId,
            values: planned.values,
            mealType: mealType,
            loggedAt: loggedAtOnDay(day, now: now),
            now: now,
          ),
      ];
      await _save(plans);
      final linked = await ref
          .read(recipePlanLinkerProvider.notifier)
          .link()
          // Without internet the run takes long; it goes on by itself.
          .timeout(_linkWait, onTimeout: () => const []);
      final changed = {for (final plan in linked) plan.id: plan};
      return [for (final plan in plans) changed[plan.id] ?? plan];
    } on Object catch (error, stackTrace) {
      log(
        'Failed to plan the recipe.',
        name: 'RecipeController',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    } finally {
      target.close();
      link.close();
    }
  }

  /// Plans one portion of the Vorlage of [view] with its own values on each
  /// of [days] for [mealType], as meal planning counts it. Returns the plans,
  /// or `null` when there is nothing to plan or saving failed.
  Future<List<CalorieEntry>?> planVorlage(
    RecipeView view,
    List<DateTime> days,
    MealType mealType,
  ) async {
    final link = ref.keepAlive();
    try {
      final now = ref.read(clockProvider);
      final plans = [
        for (final day in days)
          ?buildVorlagePlanEntry(
            template: view.saved,
            mealType: mealType,
            loggedDay: day,
            now: now,
            nextEntryId: const Uuid().v4,
          ),
      ];
      if (plans.isEmpty) {
        return null;
      }
      await _save(plans);
      return plans;
    } on Object catch (error, stackTrace) {
      log(
        'Failed to plan the Vorlage.',
        name: 'RecipeController',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    } finally {
      link.close();
    }
  }

  /// Deletes the saved [plans] again. Returns whether it worked.
  Future<bool> unplan(List<CalorieEntry> plans) async {
    final link = ref.keepAlive();
    try {
      await ref.read(calorieDayLogServiceProvider).deletePlans(plans);
      return true;
    } on Object catch (error, stackTrace) {
      log(
        'Failed to remove the recipe plans.',
        name: 'RecipeController',
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    } finally {
      link.close();
    }
  }

  Future<void> _save(List<CalorieEntry> plans) {
    final dayLog = ref.read(calorieDayLogServiceProvider);
    // One plan also opens its day in the diary.
    return plans.length == 1
        ? dayLog.plan(plans.single)
        : dayLog.savePlans(plans);
  }

  // The lines of a kept Fassung come from its document.
  Future<void> _loadVersions(String? versionId) async {
    if (versionId == null || versionId == lastCookVersionId) {
      return;
    }
    final versions = ref.listen(
      recipeVersionsProvider(recipeId).future,
      (_, _) {},
    );
    try {
      await versions.read();
    } finally {
      versions.close();
    }
  }
}
