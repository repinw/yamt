import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_confirm_question.dart';
import 'package:yamt/features/inventory/application/'
    'inventory_quick_eat_data_providers.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/'
    'prepared_meal_eat_calculator.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_portions.dart';
import 'package:yamt/features/inventory/presentation/widgets/prepared_meals/'
    'prepared_meal_portion_dialog.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// What the cook chose to throw away: how many portions, whether that takes
/// everything, and the message that says so once it is saved.
typedef PreparedMealThrowAway = ({
  num portions,
  bool takesEverything,
  String message,
});

/// Asks what "Wegwerfen" takes from a Vorrat meal: how many portions, and
/// once more when that is everything, because the meal is deleted then. What
/// counts is what is left when the user confirms, also after someone else ate
/// from the meal meanwhile.
abstract final class PreparedMealThrowAwayFlow {
  /// Runs the dialogs for [meal]. Returns what to throw away, or null when
  /// the user cancelled or the meal is gone.
  static Future<PreparedMealThrowAway?> askPortions({
    required BuildContext context,
    required WidgetRef ref,
    required PreparedMeal meal,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final portions = await showPreparedMealPortionDialog(
      context: context,
      meal: meal,
      title: l10n.preparedMealThrowAwayTitle,
    );
    if (portions == null || !context.mounted) {
      return null;
    }
    final stored = _stored(ref, meal);
    if (stored == null) {
      return null;
    }
    final takesEverything =
        portions > stored.remainingPortions ||
        PreparedMealEatCalculator(stored).isEverythingLeft(portions);
    if (!takesEverything) {
      return (
        portions: portions,
        takesEverything: false,
        message: _partMessage(l10n, stored, portions),
      );
    }
    final confirmed = await askConfirmation(
      context,
      title: l10n.preparedMealThrowAwayQuestion(stored.name),
      deed: l10n.inventoryItemThrowAwayAction,
      consequence: l10n.preparedMealThrowAwayConsequence,
    );
    if (!confirmed || !context.mounted) {
      return null;
    }
    final left = _stored(ref, meal);
    if (left == null) {
      return null;
    }
    return (
      portions: left.remainingPortions,
      takesEverything: true,
      message: l10n.preparedMealThrownAwayMessage(left.name),
    );
  }

  static String _partMessage(
    AppLocalizations l10n,
    PreparedMeal meal,
    num portions,
  ) {
    final message = meal.isServedInPieces
        ? l10n.preparedMealPiecesThrownAwayMessage
        : l10n.preparedMealPortionsThrownAwayMessage;
    return message(
      portions,
      formatPreparedMealPortions(portions, localeName: l10n.localeName),
      meal.name,
    );
  }

  /// [meal] as the Vorrat holds it now, or null when it is gone.
  static PreparedMeal? _stored(WidgetRef ref, PreparedMeal meal) {
    final live = ref.read(livePreparedMealProvider(meal.id));
    return live.hasValue ? live.value : meal;
  }
}
