import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/meal_type_l10n.dart';
import 'package:yamt/core/utils/date_utils.dart';
import 'package:yamt/core/utils/no_break_space.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_entry_details_state.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_plan_controller.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Says where an entry or a plan went: to [mealType], or to the day of
/// [loggedAt] when that is another day than the one of [previousLoggedAt].
String diaryMoveMessage(
  BuildContext context, {
  required DateTime previousLoggedAt,
  required DateTime loggedAt,
  required MealType mealType,
  required DateTime today,
}) {
  final l10n = AppLocalizations.of(context)!;
  if (isSameCalendarDay(previousLoggedAt, loggedAt)) {
    return l10n.diaryMovedToMeal(mealType.localizedName(l10n));
  }
  if (isSameCalendarDay(loggedAt, today)) {
    return l10n.diaryMovedToToday;
  }
  return l10n.diaryMovedToDay(
    keepTogether(
      MaterialLocalizations.of(context).formatShortMonthDay(loggedAt),
    ),
  );
}

/// Saves the [move] of a plan from its page, and offers an undo. Returns
/// whether it saved.
///
/// The diary stays on its day, because the page of the plan stays open.
/// [onUndone] runs after the undo put the plan back, maybe after the page
/// closed.
Future<bool> moveDiaryPlanFlow(
  BuildContext context, {
  required DiaryEntryMove move,
  required DateTime today,
  required VoidCallback onUndone,
}) async {
  final (:previous, :updated) = move;
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context)!;
  final container = ProviderScope.containerOf(context, listen: false);
  final message = diaryMoveMessage(
    context,
    previousLoggedAt: previous.loggedAt,
    loggedAt: updated.loggedAt,
    mealType: updated.mealType,
    today: today,
  );
  // The plan keeps its id, so saving it overwrites the old one.
  Future<bool> save(CalorieEntry plan) =>
      container.read(diaryPlanControllerProvider.notifier).restore(plan);
  if (!await save(updated)) {
    messenger.showAppSnackBar(
      l10n.diaryPlanChangeFailed,
      tone: AppSnackBarTone.error,
    );
    return false;
  }
  messenger.showAppSnackBar(
    message,
    onUndo: () async {
      final restored = await save(previous);
      if (restored) {
        onUndone();
      }
      return restored;
    },
  );
  return true;
}
