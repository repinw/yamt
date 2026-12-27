import 'dart:developer' show log;

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_controller.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_plan_controller.dart';
import 'package:yamt/features/cookbook_new/presentation/models/recipe_view.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/application/prepared_meal_templates.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_plan_days_sheet.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_sheet_l10n.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_when_menu.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Plans a Kochbuch recipe or Vorlage from "Planen" on its recipe page or
/// from the long press on its Kochbuch card.
abstract final class RecipePlanFlow {
  /// Key of the snack bar that says the plan is saved.
  static const snackBarKey = ValueKey<String>('recipe-planned');

  /// Plans the recipe or Vorlage [recipeId] with an undo: the eat page's
  /// sheet "Für welche Tage?" with the choice of the meal, one portion for
  /// each picked day; a Vorlage away from its page ([onRecipePage]) takes one
  /// day of the day picker. A recipe plans the Fassung [versionId], `null`
  /// for the Original. A failure says so.
  static Future<void> plan({
    required BuildContext context,
    required WidgetRef ref,
    required String recipeId,
    required String? versionId,
    bool onRecipePage = false,
  }) async {
    final recipe = ref
        .read(preparedMealTemplatesProvider)
        .value
        ?.firstWhereOrNull((template) => template.id == recipeId);
    if (recipe == null) {
      return;
    }
    final isVorlage = recipe.recipeIngredients.isEmpty;
    if (isVorlage && !onRecipePage) {
      return await _planVorlageOnDay(context, ref, recipeId);
    }
    final l10n = AppLocalizations.of(context)!;
    final today = ref.read(clockProvider)();
    // A recipe without values cannot be planned.
    if (!isVorlage &&
        ref.read(recipePlanTargetProvider(recipeId, versionId)) == null) {
      return;
    }
    final choice = await showEatPlanDaysMealSheet(
      context,
      name: recipe.name,
      today: today,
      meal: MealType.defaultForDateTime(today),
    );
    if (choice == null || !context.mounted) {
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    final List<CalorieEntry>? plans;
    if (isVorlage) {
      final view = await _loadedView(ref, recipeId, l10n.localeName);
      if (!context.mounted) {
        return;
      }
      plans = view == null
          ? null
          : await ref
                .read(recipePlanControllerProvider(recipeId).notifier)
                .planVorlage(view, choice.days, choice.mealType);
    } else {
      plans = await ref
          .read(recipePlanControllerProvider(recipeId).notifier)
          .planOnDays(choice.days, choice.mealType, versionId: versionId);
    }
    if (plans == null) {
      _showFailure(messenger, l10n);
      return;
    }
    if (!context.mounted) {
      return;
    }
    _saved(
      context,
      messenger: messenger,
      recipeId: recipeId,
      plans: plans,
      message: plansSavedMessage(
        l10n,
        name: recipe.name,
        days: choice.days,
        today: today,
      ),
    );
  }

  static Future<void> _planVorlageOnDay(
    BuildContext context,
    WidgetRef ref,
    String recipeId,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final container = ProviderScope.containerOf(context, listen: false);
    final today = container.read(clockProvider)();
    final day = await showEatPlanDayPicker(
      context,
      today: today,
      loggedAt: today,
    );
    if (day == null || !context.mounted) {
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    final view = await _loadedView(ref, recipeId, l10n.localeName);
    if (!context.mounted) {
      return;
    }
    final plan = view == null
        ? null
        : await ref
              .read(recipeControllerProvider(recipeId).notifier)
              .plan(view, day);
    if (plan == null) {
      _showFailure(messenger, l10n);
      return;
    }
    if (!context.mounted) {
      return;
    }
    _saved(
      context,
      messenger: messenger,
      recipeId: recipeId,
      plans: [plan],
      message: planSavedMessage(l10n, day: plan.loggedAt, today: today),
    );
  }

  /// The view of the recipe [recipeId] once the Vorrat has loaded; `null`
  /// when the recipe is gone or a load failed.
  static Future<RecipeView?> _loadedView(
    WidgetRef ref,
    String recipeId,
    String localeCode,
  ) async {
    // Both held while the Vorrat loads: the Kochbuch watches neither.
    final vorrat = ref.listenManual(inventoryItemsProvider.future, (_, _) {});
    final view = ref.listenManual(
      recipeViewProvider(recipeId, localeCode),
      (_, _) {},
    );
    try {
      await vorrat.read();
      return view.read().value;
    } on Object catch (error, stackTrace) {
      log(
        'Failed to load the Vorlage to plan it.',
        name: 'RecipePlanFlow',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    } finally {
      view.close();
      vorrat.close();
    }
  }

  static void _showFailure(
    ScaffoldMessengerState messenger,
    AppLocalizations l10n,
  ) => messenger.showAppSnackBar(
    l10n.caloriesSaveFailed,
    tone: AppSnackBarTone.error,
  );

  /// Says [message] with an undo of all [plans].
  static void _saved(
    BuildContext context, {
    required ScaffoldMessengerState messenger,
    required String recipeId,
    required List<CalorieEntry> plans,
    required String message,
  }) {
    final container = ProviderScope.containerOf(context, listen: false);
    messenger.showAppSnackBar(
      message,
      key: snackBarKey,
      onUndo: () => container
          .read(recipePlanControllerProvider(recipeId).notifier)
          .unplan(plans),
    );
  }
}
