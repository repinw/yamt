import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/meal_type_l10n.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_entry_recipe_links.dart';
import 'package:yamt/features/calories/presentation/widgets/logged_entry_snack_bar.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_plan_controller.dart';
import 'package:yamt/features/diary/presentation/diary_plan_delete_flow.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_plan_meal_sheet.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_taken_meals_sheet.dart';
import 'package:yamt/features/inventory/application/inventory_plan_accept_service.dart';
import 'package:yamt/features/inventory/domain/inventory_exceptions.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Eats [plan] as planned and offers undo in a snack bar. A plan without a
/// meal asks first for the meal, then a plan of a cooking with several meals
/// or pieces how much was taken.
Future<void> acceptDiaryPlanFlow(
  BuildContext context, {
  required CalorieEntry plan,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context)!;
  final container = ProviderScope.containerOf(context, listen: false);
  final controller = container.read(diaryPlanControllerProvider.notifier);
  // Taken before the first await, so a second tap does nothing, also while
  // the question is open or the row stays until the plans reload.
  if (!controller.take(plan)) {
    return;
  }
  final (:result, :left) = await _eatDiaryPlan(context, controller, plan);
  if (left) {
    return;
  }
  if (result == null) {
    final error = container.read(diaryPlanControllerProvider).error;
    messenger.showAppSnackBar(
      _acceptFailedMessage(error, l10n, plan),
      tone: AppSnackBarTone.error,
      // A reminder of a meal that is gone can only be removed.
      action: error is PlanSourceGoneException
          ? (
              label: l10n.diaryPlanRemoveAction,
              onPressed: () {
                if (context.mounted) {
                  unawaited(deleteDiaryPlanFlow(context, plan: plan));
                }
              },
            )
          : null,
    );
    return;
  }
  final entry = result.entry;
  messenger.showLoggedEntry(
    entry,
    message: plan.bundleSourceTemplateId != null && !plan.isRecipePlanLinked
        ? l10n.diaryPlanAcceptedRecipe
        : result.missedStock
        ? l10n.diaryPlanAcceptedWithoutStock
        : plan.isWithoutMeal
        ? l10n.diaryLoggedToMeal(entry.name, entry.mealType.localizedName(l10n))
        : null,
    onUndo: () => container
        .read(diaryPlanControllerProvider.notifier)
        .undoAccept(entry, plan),
  );
}

/// Eats [plan], which the caller took, and gives it back when it was not
/// eaten. The record says whether the question was left, and what was eaten:
/// nothing when eating failed.
Future<({InventoryPlanAcceptResult? result, bool left})> _eatDiaryPlan(
  BuildContext context,
  DiaryPlanController controller,
  CalorieEntry plan,
) async {
  var eaten = false;
  try {
    final outcome = await _askAndEatDiaryPlan(context, controller, plan);
    eaten = outcome.result != null;
    return outcome;
  } finally {
    if (!eaten) {
      controller.release(plan);
    }
  }
}

/// Eats [plan], asking for the meal when it has none, and how much was taken
/// when its cooking has several meals or pieces with something left.
Future<({InventoryPlanAcceptResult? result, bool left})> _askAndEatDiaryPlan(
  BuildContext context,
  DiaryPlanController controller,
  CalorieEntry plan,
) async {
  final mealType =
      plan.mealOrNone ?? await showDiaryPlanMealSheet(context, plan: plan);
  if (mealType == null) {
    return (result: null, left: true);
  }
  if (plan.recipeCooking case final cooking?) {
    final meals = await controller.mealsToTake(cooking);
    if (meals == null) {
      return (result: null, left: false);
    }
    if (meals.isNotEmpty) {
      if (!context.mounted) {
        return (result: null, left: true);
      }
      final taken = await showDiaryTakenMealsSheet(
        context,
        cooking: cooking,
        meals: meals,
      );
      if (taken == null) {
        return (result: null, left: true);
      }
      return (
        result: await controller.acceptTaken(plan, taken, mealType: mealType),
        left: false,
      );
    }
  }
  return (
    result: await controller.accept(plan, mealType: mealType),
    left: false,
  );
}

/// Eats every plan of [plans] that is not eaten yet and offers one undo for
/// all of them: first the plans that need no question, then each of the
/// others after its question.
Future<void> acceptAllDiaryPlansFlow(
  BuildContext context,
  WidgetRef ref, {
  required List<CalorieEntry> plans,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context)!;
  final container = ProviderScope.containerOf(context, listen: false);
  final controller = ref.read(diaryPlanControllerProvider.notifier);
  // All of them are taken at once, so a second tap asks about none of them.
  // A plan that is taken elsewhere is left out.
  final asked = [
    for (final plan in plans)
      if (plan.recipeCooking != null && controller.take(plan)) plan,
  ];
  final (:eaten, failed: failedAtOnce) = await controller.acceptAll([
    for (final plan in plans)
      if (plan.recipeCooking == null) plan,
  ]);
  var failed = failedAtOnce;
  for (final plan in asked) {
    if (!context.mounted) {
      controller.release(plan);
      continue;
    }
    final (:result, :left) = await _eatDiaryPlan(context, controller, plan);
    if (left) {
      continue;
    }
    if (result == null) {
      failed += 1;
    } else {
      eaten.add((plan: plan, result: result));
    }
  }
  if (eaten.isEmpty) {
    if (failed > 0) {
      messenger.showAppSnackBar(
        l10n.diaryPlanAcceptFailed,
        tone: AppSnackBarTone.error,
      );
    }
    return;
  }
  final missedStock = eaten.any((it) => it.result.missedStock);
  messenger.showAppSnackBar(
    failed > 0
        ? l10n.diaryPlansAcceptedPartly(eaten.length, eaten.length + failed)
        : missedStock
        ? l10n.diaryPlansAcceptedWithoutStock(eaten.length)
        : l10n.diaryPlansAccepted(eaten.length),
    tone: failed > 0 ? AppSnackBarTone.error : AppSnackBarTone.success,
    onUndo: () async {
      final undo = container.read(diaryPlanControllerProvider.notifier);
      var undone = true;
      for (final (:plan, :result) in eaten) {
        undone = await undo.undoAccept(result.entry, plan) && undone;
      }
      return undone;
    },
  );
}

/// Why the accept of [plan] failed with [error], for a meal or a recipe.
String _acceptFailedMessage(
  Object? error,
  AppLocalizations l10n,
  CalorieEntry plan,
) {
  final isRecipe = plan.bundleSourceTemplateId != null;
  return switch (error) {
    PlanMealInPotException() => l10n.diaryPlanAcceptMealInPot,
    PlanSourceGoneException() => l10n.diaryPlanAcceptMealGone,
    PlanNutritionPendingException() =>
      isRecipe
          ? l10n.diaryPlanAcceptRecipePending
          : l10n.diaryPlanAcceptNutritionPending,
    _ => l10n.diaryPlanAcceptFailed,
  };
}
