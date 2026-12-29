import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/domain/known_item_icons.dart';
import 'package:yamt/core/utils/decimal_mark.dart';
import 'package:yamt/core/widgets/ingredients/app_ingredient.dart';
import 'package:yamt/features/inventory/domain/eat_meal_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item_icon.dart';
import 'package:yamt/features/inventory/presentation/inventory_amount_unit_l10n.dart';
import 'package:yamt/features/inventory/presentation/models/prepared_meal_edit_draft.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_ingredient.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_row_amount_field.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The row of one food of the meal editor. Its underlined amount opens a field
/// ([isOpen]) and its x takes it out; a null [onRemove] and a null
/// [onAmountChanged] keep the food as it is.
AppIngredient preparedMealEditIngredient(
  AppLocalizations l10n,
  KnownItemIcons icons,
  PreparedMealEditRow row, {
  required Key removeKey,
  required bool isOpen,
  required VoidCallback onTap,
  required VoidCallback? onRemove,
  required ValueChanged<int>? onAmountChanged,
}) {
  final facts = row.eaten;
  final label = row.item.nutrition;
  final onTyped = row.takesTypedAmount ? onAmountChanged : null;
  return AppIngredient(
    id: '${row.id}',
    name: row.name,
    picture: eatIngredientPicture(
      eatFoodPicture(
        row.name,
        imageUrl: row.imageUrl,
        icon: inventoryItemIcon(row.item, icons),
      ),
    ),
    amount: l10n.inventoryEatSheetAmountWithUnit(
      localizeDecimalMark(row.amountNumber, l10n.localeName),
      row.unit.localizedName(l10n),
    ),
    kcal: eatListedValue(facts.kcal, label?.per100Kcal),
    fat: eatListedValue(facts.fat, label?.per100Fat),
    carbs: eatListedValue(facts.carbs, label?.per100Carbs),
    protein: eatListedValue(facts.protein, label?.per100Protein),
    isEstimated: row.item.aiEstimated,
    onTap: onTyped == null ? null : onTap,
    onAmountTap: onTyped == null ? null : onTap,
    buttons: [
      if (onRemove != null)
        (
          key: removeKey,
          icon: Icons.close_rounded,
          tooltip: l10n.eatPageCombineRemove,
          onPressed: onRemove,
        ),
    ],
    below: isOpen && onTyped != null
        ? Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: _amountField(l10n, row, onTyped),
          )
        : null,
  );
}

Widget _amountField(
  AppLocalizations l10n,
  PreparedMealEditRow row,
  ValueChanged<int> onAmountChanged,
) => EatRowAmountField(
  amount: '${row.amount}',
  unit: row.unit.localizedName(l10n),
  keepAmount: () {
    final amount = row.amount;
    return () => onAmountChanged(amount);
  },
  onTyped: (text) {
    final amount = typedMealFoodAmount(row.item, text, max: row.maxAmount);
    if (amount == null) {
      return eatRowAmountRefusal(
        l10n,
        text,
        takesStock: row.takesStock,
        max: row.maxAmount,
        unit: row.unit.localizedName(l10n),
      );
    }
    onAmountChanged(amount);
    return null;
  },
);
