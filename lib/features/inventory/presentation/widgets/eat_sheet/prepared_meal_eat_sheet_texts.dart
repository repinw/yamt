import 'package:yamt/features/inventory/domain/prepared_meal_portions.dart';
import 'package:yamt/features/inventory/presentation/controllers/prepared_meal_eat_sheet_state.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_sheet_l10n.dart';
import 'package:yamt/features/inventory/presentation/widgets/prepared_meals/prepared_meal_serving_unit_l10n.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Texts of the prepared meal eat page.
extension PreparedMealEatSheetTexts on PreparedMealEatSheetState {
  /// Portions left, such as "3½ Port.".
  String stockLabel(AppLocalizations l10n) {
    return l10n.inventoryEatSheetAmountWithUnit(
      _portions(calculator.meal.remainingPortions),
      preparedMealServingUnit(l10n, calculator.meal),
    );
  }

  /// Header of the nutrition table: the eaten portions with their grams, or
  /// "Rest" when they empty the pot.
  String portionsHeader(AppLocalizations l10n) {
    final portions = portionsOrOne;
    final base = offersRest && takesRest
        ? l10n.eatPageRest
        : calculator.meal.isServedInPieces
        ? l10n.inventoryEatSheetPiecesHeader(portions, _portions(portions))
        : l10n.inventoryEatSheetPortionsHeader(portions, _portions(portions));
    return switch (portionGrams) {
      final grams? => l10n.eatPageMealPortionGrams(base, grams),
      null => base,
    };
  }

  String _portions(num value) {
    return formatQuickChipAmount(
      value,
      (number) => formatPreparedMealPortions(number, localeName: localeName),
    );
  }
}
