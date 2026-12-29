import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/router/fade_page_route.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/presentation/widgets/logged_entry_snack_bar.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_plan_controller.dart';
import 'package:yamt/features/diary/presentation/diary_calendar_controller.dart';
import 'package:yamt/features/diary/presentation/diary_plan_accept_flow.dart';
import 'package:yamt/features/diary/presentation/diary_plan_delete_flow.dart';
import 'package:yamt/features/diary/presentation/diary_plan_details_page.dart';
import 'package:yamt/features/diary/presentation/models/diary_plan_details_action.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_copy_sheet.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_plan_days_sheet.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Opens the details of [plan] and runs what the user picks there. With
/// [canAccept] the plan's day has come, so it can be eaten.
Future<void> openDiaryPlanFlow(
  BuildContext context,
  WidgetRef ref, {
  required CalorieEntry plan,
  required bool canAccept,
}) async {
  final today = ref.read(diaryCalendarControllerProvider).today;
  final navigator = Navigator.of(context, rootNavigator: true);
  final host = navigator.context;
  final action = await navigator.push<DiaryPlanDetailsAction>(
    FadePageRoute(
      builder: (_) =>
          DiaryPlanDetailsPage(plan: plan, canAccept: canAccept, today: today),
    ),
  );
  // A move on the page may have emptied the plan's meal, and its row goes once
  // the diary shows again. What asks or saves runs in the navigator, which
  // stays.
  if (!host.mounted) {
    return;
  }
  switch (action) {
    case DiaryPlanAccept(:final plan):
      await acceptDiaryPlanFlow(host, plan: plan);
    case DiaryPlanRemove(:final plan):
      await deleteDiaryPlanFlow(host, plan: plan);
    case DiaryPlanCopy(:final plan):
      await _copyDiaryPlanFlow(host, plan: plan, today: today);
    case DiaryPlanChange(:final plan, :final changed):
      await _changeDiaryPlanFlow(host, plan: plan, changed: changed);
    case null:
      return;
  }
}

/// Asks for more days to plan the food of [plan] on, plans a copy on each,
/// and offers one undo for all of them.
Future<void> _copyDiaryPlanFlow(
  BuildContext context, {
  required CalorieEntry plan,
  required DateTime today,
}) async {
  final choice = await showDiaryPlanDaysSheet(
    context: context,
    plan: plan,
    today: today,
  );
  if (choice == null || !context.mounted) {
    return;
  }
  await _planCopies(
    context,
    entries: [plan],
    days: choice.days,
    mealType: choice.mealType,
  );
}

/// Asks which meals of [day] to copy as plans and on which days, plans the
/// copies, and offers one undo for all of them. [entries] are the eaten
/// foods and plans of [day]; [mealType] is ticked at first.
Future<void> copyDiaryMealFlow(
  BuildContext context,
  WidgetRef ref, {
  required DateTime day,
  required MealType mealType,
  required List<CalorieEntry> entries,
}) async {
  final choice = await showDiaryMealCopySheet(
    context: context,
    day: day,
    mealType: mealType,
    entries: entries,
    today: ref.read(diaryCalendarControllerProvider).today,
  );
  if (choice == null || !context.mounted) {
    return;
  }
  await _planCopies(context, entries: choice.entries, days: choice.days);
}

/// Plans [entries] on [days], in [mealType] or their own meals, and offers
/// one undo for all copies.
Future<void> _planCopies(
  BuildContext context, {
  required List<CalorieEntry> entries,
  required List<DateTime> days,
  MealType? mealType,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context)!;
  final container = ProviderScope.containerOf(context, listen: false);
  final copies = await container
      .read(diaryPlanControllerProvider.notifier)
      .copyToDays(entries, days: days, mealType: mealType);
  if (copies == null) {
    messenger.showAppSnackBar(
      l10n.diaryPlanCopyFailed,
      tone: AppSnackBarTone.error,
    );
    return;
  }
  final food = entries.length == 1 ? entries.single : null;
  messenger.showAppSnackBar(
    l10n.diaryPlanCopied(days.length),
    detail: food?.name,
    picture: food == null ? null : calorieEntryPicture(food),
    onUndo: () =>
        container.read(diaryPlanControllerProvider.notifier).deleteAll(copies),
  );
}

/// Saves [changed], with another amount, in place of [plan], opens its day,
/// and offers undo.
Future<void> _changeDiaryPlanFlow(
  BuildContext context, {
  required CalorieEntry plan,
  required CalorieEntry changed,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context)!;
  final container = ProviderScope.containerOf(context, listen: false);
  final controller = container.read(diaryPlanControllerProvider.notifier);
  final toSave = await controller.withPlanStock(plan, changed);
  // An eaten plan is gone; saving it again would bring it back. It may have
  // been eaten from its row while the Vorrat loaded.
  if (controller.isAccepted(plan)) {
    return;
  }
  // The plan keeps its id, so saving it overwrites the old one.
  if (!await controller.plan(toSave)) {
    messenger.showAppSnackBar(
      l10n.diaryPlanChangeFailed,
      tone: AppSnackBarTone.error,
    );
    return;
  }
  messenger.showAppSnackBar(
    l10n.diaryPlanChanged,
    detail: changed.name,
    picture: calorieEntryPicture(changed),
    onUndo: () =>
        container.read(diaryPlanControllerProvider.notifier).plan(plan),
  );
}
