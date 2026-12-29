import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_plan_controller.dart';
import 'package:yamt/features/diary/presentation/diary_plan_details_page.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Deletes [plan] and offers undo in a snack bar. With [ask] it asks first
/// and changes nothing when the question is left; the details page asks
/// before it closes, so it does not.
Future<void> deleteDiaryPlanFlow(
  BuildContext context, {
  required CalorieEntry plan,
  bool ask = false,
}) async {
  if (ask && !await askRemoveDiaryPlan(context, plan)) return;
  if (!context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context)!;
  // The undo may come after the row is gone, so it reads the controller from
  // the container then.
  final container = ProviderScope.containerOf(context, listen: false);
  if (!await container
      .read(diaryPlanControllerProvider.notifier)
      .delete(plan)) {
    messenger.showAppSnackBar(
      l10n.diaryPlanDeleteFailed,
      tone: AppSnackBarTone.error,
    );
    return;
  }
  messenger.showAppSnackBar(
    l10n.diaryPlanDeleted,
    // A false result shows the undo failure snack bar.
    onUndo: () =>
        container.read(diaryPlanControllerProvider.notifier).restore(plan),
  );
}
