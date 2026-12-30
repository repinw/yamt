import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/presentation/widgets/logged_entry_snack_bar.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_sheet_l10n.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Shows that a food was planned, the same way from every eat page.
extension PlansSavedSnackBar on ScaffoldMessengerState {
  /// Shows "Haferflocken für heute geplant", or for how many days, with the
  /// picture of the food [name] and offers [onUndo]. The [plans] are one for
  /// each day, at least one.
  void showPlansSaved(
    List<CalorieEntry> plans, {
    required String name,
    required DateTime today,
    required Future<bool> Function() onUndo,
  }) {
    showAppSnackBar(
      plansSavedMessage(
        AppLocalizations.of(context)!,
        name: name,
        days: [for (final plan in plans) plan.loggedAt],
        today: today,
      ),
      picture: calorieEntryPicture(plans.first),
      onUndo: onUndo,
    );
  }
}
