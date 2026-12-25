import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/domain/known_item_icons.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_icon.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_ingredient.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_inline_amount_field.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_ruler.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_sheet_text_field.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// How the amount of an open row of Kombinieren is set: typed into `field`,
/// whose key is `fieldKey`, or dragged on a ruler.
typedef EatCombineAmount = ({
  Key fieldKey,
  EatSheetTextField field,
  String unitLabel,
  ValueChanged<String> onTyped,
  double value,
  double max,
  double step,
  ValueChanged<double> onDragged,
});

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
  required EatCombineAmount? editor,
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
  editor: editor == null
      ? null
      : Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.xs,
          children: [
            EatInlineAmountField(
              fieldKey: editor.fieldKey,
              label: l10n.eatPageCombineAmount,
              unitLabel: editor.unitLabel,
              controller: editor.field.controller,
              focusNode: editor.field.focusNode,
              onChanged: editor.onTyped,
            ),
            EatRuler(
              value: editor.value,
              max: editor.max,
              step: editor.step,
              marks: const <EatRulerMark>[],
              onChanged: editor.onDragged,
            ),
          ],
        ),
);
