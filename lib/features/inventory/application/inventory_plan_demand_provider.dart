import 'dart:developer';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/utils/date_utils.dart';
import 'package:yamt/features/calories/application/calorie_overview_revision_provider.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_entry_recipe_links.dart';
import 'package:yamt/features/calories/domain/diary_day_window.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/application/prepared_meal_templates.dart';
import 'package:yamt/features/inventory/application/prepared_meals.dart';
import 'package:yamt/features/inventory/application/recipe_versions.dart';
import 'package:yamt/features/inventory/application/template_plan_entry.dart';
import 'package:yamt/features/inventory/application/template_plan_unstocked_ingredients.dart';
import 'package:yamt/features/inventory/domain/inventory_plan_demand.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/recipe_plan_values.dart';
import 'package:yamt/features/inventory/domain/recipe_version.dart';
import 'package:yamt/features/recipes/application/cook_run_providers.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';

part 'inventory_plan_demand_provider.g.dart';

/// The open plans from today to the last day that can be planned. Overdue
/// plans do not count.
@riverpod
Future<List<CalorieEntry>> openPlans(Ref ref) {
  // Plan writes bump the revision.
  ref.watch(calorieOverviewRevisionProvider);
  final today = dateOnly(ref.watch(clockProvider)());
  return ref
      .watch(plannedEntryRepositoryProvider)
      .loadPlannedEntries(today, addLocalDays(today, diaryPlanAheadDayCount));
}

/// What the open plans take from the Vorrat, foods and cooked meals:
/// "verplant" on Vorrat rows and "fehlt" on plan rows. A plan of a Fassung
/// takes that Fassung's lines, the Original's without it. Running cook runs
/// add to "verplant" only.
@riverpod
Future<InventoryPlanDemand> openPlanDemand(Ref ref) async {
  // Start the loads before awaiting one, so they run side by side.
  final items = ref.watch(inventoryItemsProvider.future)..ignore();
  final meals = ref.watch(preparedMealsProvider.future)..ignore();
  final plans = ref.watch(openPlansProvider.future)..ignore();
  final templates = ref.watch(preparedMealTemplatesProvider.future)..ignore();
  final reservations = ref.watch(cookRunReservationsProvider.future)..ignore();
  final fassungen = ref.watch(allRecipeVersionsProvider.future)..ignore();
  final parser = ref.watch(templateIngredientParserProvider);
  final now = ref.watch(clockProvider)();
  final stock = await items;
  final templatesById = {
    for (final template in await _orEmpty(
      templates,
      const <PreparedMeal>[],
      'the recipes of the plans',
    ))
      template.id: template,
  };
  final open = await plans;
  // A plan of cooked food needs no ingredients any more.
  final unlinked = open.where((plan) => !plan.isRecipePlanLinked);
  final versions = unlinked.any((plan) => plan.bundleSourceVersionId != null)
      ? await _orEmpty(
          fassungen,
          const <RecipeVersion>[],
          'the Fassungen of the plans',
        )
      : const <RecipeVersion>[];
  final uncooked = {
    for (final plan in unlinked)
      if (templatesById[plan.bundleSourceTemplateId] case final template?)
        plan:
            recipeOfVersion(template, plan.bundleSourceVersionId, versions) ??
            template,
  };
  return inventoryPlanDemand(
    open,
    stock,
    await meals,
    ingredientNeedsByPlanId: {
      for (final MapEntry(key: plan, value: template) in uncooked.entries)
        plan.id: templatePlanIngredientNeeds(
          plan: plan,
          template: template,
          items: stock,
          parser: parser,
          now: now,
        ),
    },
    unstockedIngredientsByPlanId: {
      for (final MapEntry(key: plan, value: template) in uncooked.entries)
        plan.id: templatePlanUnstockedIngredients(
          plan: plan,
          template: template,
          items: stock,
          parser: parser,
        ),
    },
    runReservations: await _orEmpty(
      reservations,
      const <String, int>{},
      'the cook run reservations',
    ),
  );
}

// Without the recipes or the cook runs, the other plans still count.
Future<T> _orEmpty<T>(Future<T> value, T empty, String what) async {
  try {
    return await value;
  } on Object catch (error, stackTrace) {
    log(
      'Failed to read $what.',
      name: 'openPlanDemand',
      error: error,
      stackTrace: stackTrace,
    );
    return empty;
  }
}
