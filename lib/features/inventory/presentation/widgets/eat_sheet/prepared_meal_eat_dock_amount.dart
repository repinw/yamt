import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_eat_calculator.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_portions.dart';
import 'package:yamt/features/inventory/presentation/controllers/prepared_meal_eat_sheet_controller.dart';
import 'package:yamt/features/inventory/presentation/controllers/prepared_meal_eat_sheet_state.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_dock_amount.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_sheet_text_field.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The amount the dock of a cooked meal enters: portions or pieces, grams
/// once the meal was weighed, and everything left. [above] stands directly
/// above the number. With [onSplit] the list ends with "Anders teilen".
EatDockAmount preparedMealEatDockAmount({
  required AppLocalizations l10n,
  required PreparedMealEatSheetState state,
  required PreparedMealEatSheetController controller,
  required EatSheetTextField number,
  required bool isInPot,
  required bool autofocus,
  Widget? above,
  Future<bool> Function()? onSplit,
}) {
  final calculator = state.calculator;
  final meal = calculator.meal;
  final inGrams = state.mode == PreparedMealEatAmountMode.grams;
  final portionName = meal.isServedInPieces
      ? l10n.inventoryItemEatSheetUnitPiece
      : l10n.inventoryItemEatSheetDefaultPortionLabel;
  String grams(num value) => l10n.inventoryEatSheetAmountWithUnit(
    '${value.round()}',
    l10n.inventoryUnitGram,
  );
  final portionGrams = calculator.portionsToGrams(1);
  final weight = portionGrams == null ? null : grams(portionGrams);
  final left = calculator.remainingAmount(state.mode);
  final entered = state.amount;
  final isOverLeft =
      entered != null &&
      entered > left &&
      calculator.validPortions(entered, state.mode) == null;
  final leftLabel = switch (calculator.canUseGrams) {
    true => grams(calculator.remainingAmount(PreparedMealEatAmountMode.grams)),
    false => _countLabel(l10n, state, portionName, meal.remainingPortions),
  };

  return EatDockAmount(
    number: number,
    onChanged: controller.setAmountText,
    autofocus: autofocus,
    portionLabel: isInPot
        ? l10n.eatPagePotUnit
        : inGrams
        ? l10n.eatDockGrams
        : weight == null
        ? portionName
        : l10n.eatDockPickedPortion(portionName, weight),
    rows: isInPot
        ? [
            EatDockRow(
              label: l10n.eatPagePotUnit,
              isSelected: true,
              onPick: () {},
            ),
          ]
        : [
            if (calculator.canUseGrams)
              EatDockRow(
                label: l10n.eatDockGrams,
                isSelected: inGrams,
                // Grams keep the amount.
                onPick: () {
                  if (!inGrams) controller.switchMode();
                },
              ),
            EatDockRow(
              label: weight == null
                  ? portionName
                  : l10n.eatPageMark(portionName, weight),
              isSelected: !inGrams,
              onPick: controller.pickPortions,
            ),
            EatDockRow(
              // A meal weighed in its pot is emptied with "Rest".
              label: l10n.eatPageMark(
                state.offersRest ? l10n.eatPageRest : l10n.eatPageAll,
                leftLabel,
              ),
              isSelected: false,
              onPick: controller.pickAll,
            ),
          ],
    limitText: isOverLeft
        ? l10n.eatDockOnlyLeft(switch ((isInPot, inGrams)) {
            // As the field, which counts the whole pot.
            (true, _) => l10n.inventoryEatSheetAmountWithUnit(
              formatPreparedMealPortions(left, localeName: state.localeName),
              l10n.eatPagePotUnit,
            ),
            (false, true) => grams(left),
            (false, false) => _countLabel(l10n, state, portionName, left),
          })
        : null,
    above: above,
    newPortionAmount: '',
    newPortionUnit: '',
    onSavePortion: null,
    onSplit: onSplit,
  );
}

/// [count] portions or pieces in words, such as "3 Portionen".
String _countLabel(
  AppLocalizations l10n,
  PreparedMealEatSheetState state,
  String name,
  num count,
) {
  final amount = formatPreparedMealPortions(
    count,
    localeName: state.localeName,
  );
  return state.calculator.meal.isServedInPieces
      ? l10n.inventoryEatSheetAmountWithUnit(amount, name)
      : l10n.inventoryEatSheetPortionsHeader(count, amount);
}
