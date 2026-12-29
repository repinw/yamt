import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/domain/known_item_icons.dart';
import 'package:yamt/core/widgets/ingredients/app_ingredient.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_icon.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_ingredient.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The row of [item] in the list of Kombinieren. With an [editor] a tap on the
/// row opens or closes it and a tap on the amount opens it to type; without
/// one the amount is set elsewhere.
AppIngredient eatCombineRow(
  AppLocalizations l10n,
  KnownItemIcons icons,
  InventoryItem item, {
  required String amount,
  required double? kcal,
  required double? fat,
  required double? carbs,
  required double? protein,
  required bool isOpen,
  required VoidCallback onToggle,
  required VoidCallback onType,
  required VoidCallback onRemove,
  required String? errorText,
  required Widget? editor,
}) => AppIngredient(
  id: item.id,
  name: item.name,
  picture: eatIngredientPicture(
    eatFoodPicture(
      item.name,
      imageUrl: item.imageUrl,
      icon: inventoryItemIcon(item, icons),
    ),
  ),
  amount: amount,
  kcal: kcal,
  fat: fat,
  carbs: carbs,
  protein: protein,
  onTap: editor == null ? null : onToggle,
  onAmountTap: editor == null ? null : onType,
  buttons: [
    (
      key: Key('ingredient_remove_${item.id}'),
      icon: Icons.close_rounded,
      tooltip: l10n.eatPageCombineRemove,
      onPressed: onRemove,
    ),
  ],
  below: isOpen && editor != null || errorText != null
      ? _EatCombineBelow(editor: isOpen ? editor : null, errorText: errorText)
      : null,
);

/// The field of the amount and why the amount is not valid.
class _EatCombineBelow extends StatelessWidget {
  const new({required this.editor, required this.errorText});

  final Widget? editor;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final part in [
          ?editor,
          if (errorText case final error?)
            Text(
              error,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: part,
          ),
      ],
    );
  }
}
