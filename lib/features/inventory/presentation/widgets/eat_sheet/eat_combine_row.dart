import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/known_item_icons.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_icon.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_ingredient.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The row of [item] in the list of Kombinieren. With an [editor] a tap on the
/// row opens or closes it and a tap on the amount opens it to type; without
/// one the amount is set elsewhere.
EatIngredient eatCombineRow(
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
}) => EatIngredient(
  id: item.id,
  food: eatFoodPicture(
    item.name,
    imageUrl: item.imageUrl,
    icon: inventoryItemIcon(item, icons),
  ),
  amount: amount,
  kcal: kcal,
  fat: fat,
  carbs: carbs,
  protein: protein,
  isOpen: isOpen,
  onTap: editor == null ? null : onToggle,
  onAmountTap: editor == null ? null : onType,
  onRemove: onRemove,
  removeTooltip: l10n.eatPageCombineRemove,
  errorText: errorText,
  editor: editor,
);
