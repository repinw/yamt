import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_food_picture.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/presentation/widgets/consumed_amount_l10n.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The picture, icon or initial of the food of [entry], for the ring of a
/// snack bar about it.
AppFoodPicture calorieEntryPicture(CalorieEntry entry) => AppFoodPicture(
  name: entry.name,
  icon: entry.icon,
  imageUrl: entry.imageUrl,
  imageAssetId: entry.imageAssetId,
);

/// Shows that a food was logged, the same way from every place that logs.
extension LoggedEntrySnackBar on ScaffoldMessengerState {
  /// Shows "Banane eingetragen" with the picture and the amount of [entry]
  /// and offers [onUndo].
  ///
  /// [message] replaces the first line when there is more to say.
  void showLoggedEntry(
    CalorieEntry entry, {
    required Future<bool> Function() onUndo,
    String? message,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final amount =
        formatEntryAmount(l10n, entry) ??
        (entry.nutritionPending
            ? null
            : l10n.commonKcalValue(entry.totalKcal.round()));
    showAppSnackBar(
      message ?? l10n.loggedEntryMessage(entry.name),
      detail: amount == null ? null : l10n.loggedEntryDetail(amount),
      picture: calorieEntryPicture(entry),
      onUndo: onUndo,
    );
  }
}
