import 'package:yamt/features/inventory/domain/prepared_meal_eat_calculator.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_portions.dart';
import 'package:yamt/features/inventory/presentation/controllers/prepared_meal_eat_sheet_state.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_sheet_l10n.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Texts of the prepared meal eat page.
extension PreparedMealEatSheetTexts on PreparedMealEatSheetState {
  /// The portions left as the line under the name gives them, such as "1,5
  /// Portionen im Vorrat".
  String stockLine(AppLocalizations l10n) {
    final left = calculator.meal.remainingPortions;
    final text = formatPreparedMealPortions(left, localeName: localeName);
    return l10n.eatPageInStock(
      calculator.meal.isServedInPieces
          ? l10n.inventoryEatSheetPiecesHeader(left, text)
          : l10n.inventoryEatSheetPortionsHeader(left, text),
    );
  }

  /// Header of the nutrition table: the eaten portions with their grams, or
  /// "Rest" when they empty the pot. An amount counted in grams names the
  /// grams alone.
  String portionsHeader(AppLocalizations l10n) {
    final takesAll = offersRest && takesRest;
    if (portionGrams case final grams?
        when mode == PreparedMealEatAmountMode.grams && !takesAll) {
      return l10n.inventoryEatSheetAmountWithUnit(
        '$grams',
        l10n.caloriesUnitGram,
      );
    }
    final portions = portionsOrOne;
    final base = takesAll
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
