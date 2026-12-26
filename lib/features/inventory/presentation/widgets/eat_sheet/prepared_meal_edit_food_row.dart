import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/utils/decimal_mark.dart';
import 'package:yamt/features/inventory/domain/eat_meal_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_amount_parser.dart';
import 'package:yamt/features/inventory/presentation/inventory_amount_unit_l10n.dart';
import 'package:yamt/features/inventory/presentation/models/prepared_meal_edit_draft.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_combine_food_row.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_row_amount_field.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// One food of the meal editor: name, amount and kcal, and, once opened, a
/// field for the amount.
class PreparedMealEditFoodRow extends StatelessWidget {
  /// Creates the row. A null [onRemove] and a null [onAmountChanged] keep
  /// the food as it is.
  const new({
    required this.row,
    required this.removeKey,
    required this.isOpen,
    required this.onTap,
    required this.onRemove,
    required this.onAmountChanged,
    super.key,
  });

  /// The food.
  final PreparedMealEditRow row;

  /// Key of the x.
  final Key removeKey;

  /// Whether the amount field shows.
  final bool isOpen;

  /// Called when the row is tapped.
  final VoidCallback onTap;

  /// Called when the x is tapped.
  final VoidCallback? onRemove;

  /// Called with the typed amount.
  final ValueChanged<int>? onAmountChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return EatCombineFoodRow(
      name: row.name,
      amount: l10n.inventoryEatSheetAmountWithUnit(
        localizeDecimalMark(row.amountNumber, l10n.localeName),
        row.unit.localizedName(l10n),
      ),
      kcal: switch (row.eaten.kcal) {
        final kcal? => l10n.eatPageKcal(kcal.round()),
        null => null,
      },
      isOpen: isOpen,
      onTap: onTap,
      removeKey: removeKey,
      onRemove: onRemove,
      amountField: onAmountChanged == null || !row.takesTypedAmount
          ? null
          : EatRowAmountField(
              amount: '${row.amount}',
              unit: row.unit.localizedName(l10n),
              keepAmount: () {
                final amount = row.amount;
                return () => onAmountChanged!(amount);
              },
              onTyped: (text) {
                final amount = typedMealFoodAmount(
                  row.item,
                  text,
                  max: row.maxAmount,
                );
                if (amount == null) return _refusal(l10n, text);
                onAmountChanged!(amount);
                return null;
              },
            ),
    );
  }

  /// Why the row cannot take [text]: a food of the Vorrat says how much it
  /// can be at most.
  String _refusal(AppLocalizations l10n, String text) =>
      row.takesStock && (parsePositiveDecimalInput(text) ?? 0) > row.maxAmount
      ? l10n.inventoryAmountAboveStockMessage(
          l10n.inventoryEatSheetAmountWithUnit(
            '${row.maxAmount}',
            row.unit.localizedName(l10n),
          ),
        )
      : l10n.inventoryReceiptReviewInvalidNumber;
}
