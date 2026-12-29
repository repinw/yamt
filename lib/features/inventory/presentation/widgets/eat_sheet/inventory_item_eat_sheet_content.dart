import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/product_missing_values.dart';
import 'package:yamt/features/inventory/presentation/controllers/inventory_item_eat_sheet_controller.dart';
import 'package:yamt/features/inventory/presentation/controllers/inventory_item_eat_sheet_state.dart';
import 'package:yamt/features/inventory/presentation/controllers/inventory_item_eat_sheet_submission.dart';
import 'package:yamt/features/inventory/presentation/models/inventory_item_eat_sheet_result.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_inedible_line.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_missing_values_hint.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_sheet_l10n.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_sheet_text_field.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_when_menu.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/inventory_item_eat_label_section.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The button that changes the day and meal of the item eat page.
EatWhenMenu inventoryItemEatWhenMenu(
  AppLocalizations l10n,
  InventoryItemEatSheetState state,
  InventoryItemEatSheetController controller,
  bool allowsPlanDays,
) => EatWhenMenu(
  buttonLabel: l10n.eatPageChangeWhenAction,
  loggedAt: state.loggedAt,
  today: state.today,
  mealType: state.mealType,
  onDayPicked: controller.setLoggedDay,
  onMealTypeChanged: controller.setMealType,
  allowsPlanDays: allowsPlanDays,
);

/// The content of the item eat page above the dock: the nutrition label, or
/// [header] in its place, or neither without [showsLabel], the line naming
/// missing values, the inedible share and [footer].
List<Widget> inventoryItemEatSheetContent({
  required AppLocalizations l10n,
  required InventoryItemEatSheetState state,
  required InventoryItemEatSheetController controller,
  required EatSheetTextField inedible,
  required InventoryItem item,
  required bool showsLabel,
  required Widget? header,
  required Widget? footer,
  required bool showsInedible,
  required bool checksPackageSize,
  required VoidCallback? onCompleteValues,
}) {
  final missing = onCompleteValues == null
      ? const <ProductMissingValue>[]
      : missingItemValues(item, checkPackageSize: checksPackageSize);
  return [
    if (showsLabel) header ?? InventoryItemEatLabelSection(state: state),
    if (missing.isNotEmpty)
      EatMissingValuesHint(missing: missing, onPressed: onCompleteValues!),
    if (showsInedible)
      EatInedibleLine(
        controller: inedible.controller,
        focusNode: inedible.focusNode,
        errorText: state.inedibleError(l10n),
        unitLabel: state.stockUnit(l10n),
        summaryText: state.inedibleSummary(l10n),
        isExpanded: state.isInedibleExpanded,
        onChanged: controller.setInedibleAmountText,
        onToggleExpanded: controller.toggleInedible,
      ),
    ?footer,
  ];
}

/// Closes the eat page after a saved [outcome]: it pops the page with the
/// result, or hands the result to [onSubmitted]. A refused one stays.
void closeInventoryItemEatSheet(
  BuildContext context,
  InventoryItemEatSubmitOutcome outcome,
  ValueChanged<InventoryItemEatSheetResult>? onSubmitted,
) {
  if (outcome is! InventoryItemEatSubmitted) return;
  FocusManager.instance.primaryFocus?.unfocus();
  if (onSubmitted == null) {
    Navigator.of(context).pop(outcome.result);
  } else {
    onSubmitted(outcome.result);
  }
}
