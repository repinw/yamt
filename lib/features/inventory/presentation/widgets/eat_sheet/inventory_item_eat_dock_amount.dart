import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/presentation/controllers/inventory_item_eat_sheet_controller.dart';
import 'package:yamt/features/inventory/presentation/controllers/inventory_item_eat_sheet_state.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_dock_amount.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_sheet_l10n.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_sheet_text_field.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The amount the dock of a food enters.
EatDockAmount inventoryItemEatDockAmount({
  required AppLocalizations l10n,
  required InventoryItemEatSheetState state,
  required InventoryItemEatSheetController controller,
  required EatSheetTextField number,
  required bool autofocus,
}) {
  final unit = state.unit;
  final portion = state.portion;
  final unitName = switch (unit) {
    ConsumedUnit.grams => l10n.eatDockGrams,
    ConsumedUnit.milliliters => l10n.eatDockMilliliters,
    null => state.names.piece,
  };
  // A stock of pieces names what is left in pieces while the number counts
  // them.
  final countsPieces = state.isPieceStock && (unit == null || portion != null);
  String pieces(double count) => l10n.inventoryEatSheetAmountWithUnit(
    state.formatNumber(count),
    state.names.piece,
  );
  final left = state.left;
  final stockLeft =
      state.calculator.maxAmount / state.calculator.inventoryAmountScale;
  final last = state.lastAmount;

  return EatDockAmount(
    number: number,
    onChanged: controller.setNumberText,
    autofocus: autofocus,
    portionLabel: portion == null
        ? unitName
        : l10n.eatDockPickedPortion(
            portion.name,
            state.amountLabel(l10n, portion.amount),
          ),
    rows: [
      EatDockRow(
        label: unitName,
        isSelected: portion == null,
        onPick: controller.pickUnit,
      ),
      for (final offered in state.offeredPortions)
        EatDockRow(
          label: l10n.eatPageMark(
            offered.name,
            state.amountLabel(l10n, offered.amount),
          ),
          isSelected: offered == portion,
          onPick: () => controller.pickPortion(offered),
          delete: state.isOwnPortion(offered)
              ? (
                  name: offered.name,
                  run: () => controller.deletePortion(offered.name),
                )
              : null,
        ),
      if (last != null)
        EatDockRow(
          label: l10n.eatPageMark(
            l10n.eatPageRecentMark,
            state.amountLabel(l10n, last),
          ),
          isSelected: false,
          onPick: () => controller.pickAmount(last),
        ),
      if (left != null)
        EatDockRow(
          label: l10n.eatPageMark(
            l10n.eatPageAll,
            state.isPieceStock
                ? pieces(stockLeft)
                : state.amountLabel(l10n, left),
          ),
          isSelected: false,
          onPick: () => state.isPieceStock
              ? controller.pickAmount(stockLeft, inPieces: true)
              : controller.pickAmount(left),
        ),
    ],
    limitText: left != null && state.isOverStock
        ? l10n.eatDockOnlyLeft(
            countsPieces ? pieces(stockLeft) : state.amountLabel(l10n, left),
          )
        : null,
    newPortionAmount: unit != null && portion == null ? state.numberText : '',
    newPortionUnit: consumedUnitSymbol(l10n, state.nutritionConsumedUnit),
    onSavePortion: controller.addPortion,
  );
}
