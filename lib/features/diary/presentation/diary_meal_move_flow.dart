import 'dart:async' show unawaited;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/meal_type_l10n.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/presentation/widgets/logged_entry_snack_bar.dart';
import 'package:yamt/features/diary/application/diary_day_dashboard_data.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_entry_change_controller.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_plan_controller.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_row_drag/diary_row_drag.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Moves [row] of the day [data] to [meal]: a plan stays planned there, eaten
/// entries stay eaten.
void moveDiaryRow(
  BuildContext context,
  DiaryDayDashboardData data,
  DiaryMovableRow row,
  MealType meal,
) {
  final entries = [
    for (final entry
        in row.isPlan ? data.plannedEntries : data.selectedDayEntries)
      if (row.ids.contains(entry.id)) entry,
  ];
  if (entries.isEmpty) {
    return;
  }
  unawaited(
    row.isPlan
        ? assignDiaryPlanFlow(context, plan: entries.single, mealType: meal)
        : moveDiaryEntriesFlow(context, entries: entries, mealType: meal),
  );
}

/// Puts [plan] into the meal [mealType], where it stays planned, and offers
/// undo in a snack bar.
Future<void> assignDiaryPlanFlow(
  BuildContext context, {
  required CalorieEntry plan,
  required MealType mealType,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context)!;
  final container = ProviderScope.containerOf(context, listen: false);
  final controller = container.read(diaryPlanControllerProvider.notifier);
  // Its row stays for a moment after the plan was eaten.
  if (controller.isAccepted(plan)) {
    return;
  }
  final before = await controller.assignMeal(plan, mealType);
  if (before == null) {
    messenger.showAppSnackBar(
      l10n.diaryPlanChangeFailed,
      tone: AppSnackBarTone.error,
    );
    return;
  }
  // Removed meanwhile; its row goes once the day has reloaded.
  if (before.isEmpty) {
    return;
  }
  final stored = before.single;
  messenger.showAppSnackBar(
    l10n.diaryMovedToMeal(stored.name, mealType.localizedName(l10n)),
    picture: calorieEntryPicture(stored),
    onUndo: () =>
        container.read(diaryPlanControllerProvider.notifier).restore(stored),
  );
}

/// Moves the eaten [entries] of one row to the meal [mealType] and offers one
/// undo for all of them in a snack bar.
Future<void> moveDiaryEntriesFlow(
  BuildContext context, {
  required List<CalorieEntry> entries,
  required MealType mealType,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context)!;
  final container = ProviderScope.containerOf(context, listen: false);
  final before = await container
      .read(diaryEntryChangeControllerProvider.notifier)
      .moveToMeal([for (final entry in entries) entry.id], mealType);
  if (before == null) {
    messenger.showAppSnackBar(
      l10n.caloriesSaveFailed,
      tone: AppSnackBarTone.error,
    );
    return;
  }
  if (before.isEmpty) {
    return;
  }
  messenger.showAppSnackBar(
    l10n.diaryMovedToMeal(before.first.name, mealType.localizedName(l10n)),
    picture: calorieEntryPicture(before.first),
    onUndo: () => container
        .read(diaryEntryChangeControllerProvider.notifier)
        .saveAll(before),
  );
}
