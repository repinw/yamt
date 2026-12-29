import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/provider/item_icons.dart';
import 'package:yamt/core/widgets/ingredients/app_ingredient_rows.dart';
import 'package:yamt/features/inventory/presentation/models/prepared_meal_edit_draft.dart';
import 'package:yamt/features/inventory/presentation/prepared_meal_edit_page.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_framed_box.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_text_link.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/prepared_meal_edit_food_row.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/prepared_meal_edit_open_rows.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The framed box of the meal editor: the ingredients with their amounts, the
/// rows no food fills, and the link that adds more foods from the stock.
class PreparedMealEditRowsBox extends ConsumerWidget {
  /// Creates the box. With [isLocked] the ingredients are fixed: no x, no
  /// amount field, no link.
  const new({
    required this.rows,
    required this.openRowId,
    required this.isLocked,
    required this.openRows,
    required this.ignoredRows,
    required this.onToggle,
    required this.onRemove,
    required this.onAmountChanged,
    required this.onDeleteRow,
    required this.onAdd,
    super.key,
  });

  /// The ingredients.
  final List<PreparedMealEditRow> rows;

  /// The row whose amount field is open.
  final int? openRowId;

  /// Whether the ingredients are fixed.
  final bool isLocked;

  /// The open rows, such as "200 g Reis".
  final List<String> openRows;

  /// The ignored rows.
  final List<String> ignoredRows;

  /// Opens or closes the amount field of the row with this id.
  final ValueChanged<int> onToggle;

  /// Takes the food of the row with this id out.
  final ValueChanged<int> onRemove;

  /// Sets the amount of the row with this id.
  final void Function(int id, int amount) onAmountChanged;

  /// Deletes an open or ignored row from the meal.
  final ValueChanged<String> onDeleteRow;

  /// Adds more foods from the stock.
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final icons = ref.watch(itemIconsProvider);
    return EatFramedBox(
      child: AppIngredientRows(
        ingredients: [
          for (final (position, row) in rows.indexed)
            preparedMealEditIngredient(
              l10n,
              icons,
              row,
              removeKey: PreparedMealEditPage.removeKey(
                row.itemId,
                occurrence: rows.occurrenceAt(position),
              ),
              isOpen: openRowId == row.id,
              onTap: () => onToggle(row.id),
              onRemove: isLocked ? null : () => onRemove(row.id),
              onAmountChanged: isLocked
                  ? null
                  : (amount) => onAmountChanged(row.id, amount),
            ),
        ],
        footer: [
          if (openRows.isNotEmpty || ignoredRows.isNotEmpty)
            PreparedMealEditOpenRows(
              openRows: openRows,
              ignoredRows: ignoredRows,
              onDelete: isLocked ? null : onDeleteRow,
            ),
          if (!isLocked)
            EatTextLink(
              buttonKey: PreparedMealEditPage.addKey,
              label: l10n.eatPageCombineAdd,
              onPressed: onAdd,
            ),
        ],
      ),
    );
  }
}
