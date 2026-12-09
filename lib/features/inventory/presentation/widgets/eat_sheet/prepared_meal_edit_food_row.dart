import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_food_label_constants.dart';
import 'package:yamt/features/inventory/presentation/inventory_amount_unit_l10n.dart';
import 'package:yamt/features/inventory/presentation/models/prepared_meal_edit_draft.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_combine_food_row.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_ruler.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// One food of the meal editor: name, amount and kcal, and, once opened, a
/// ruler for the amount.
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

  /// Whether the ruler shows.
  final bool isOpen;

  /// Called when the row is tapped.
  final VoidCallback onTap;

  /// Called when the x is tapped.
  final VoidCallback? onRemove;

  /// Called with the amount the ruler picks.
  final ValueChanged<int>? onAmountChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return EatCombineFoodRow(
      name: row.name,
      amount: l10n.inventoryEatSheetAmountWithUnit(
        '${row.amount}',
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
      ruler: onAmountChanged == null || !row.hasRuler
          ? null
          : EatRuler(
              value: row.amount.toDouble(),
              max: row.maxAmount.toDouble(),
              step: AppFoodLabel.mealRulerStep,
              marks: const <EatRulerMark>[],
              onChanged: (value) => onAmountChanged!(value.round()),
            ),
    );
  }
}
