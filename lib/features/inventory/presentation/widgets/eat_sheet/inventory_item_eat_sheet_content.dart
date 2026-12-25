import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/provider/item_icons.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_icon.dart';
import 'package:yamt/features/inventory/domain/product_missing_values.dart';
import 'package:yamt/features/inventory/presentation/controllers/inventory_item_eat_sheet_controller.dart';
import 'package:yamt/features/inventory/presentation/controllers/inventory_item_eat_sheet_state.dart';
import 'package:yamt/features/inventory/presentation/controllers/inventory_item_eat_sheet_submission.dart';
import 'package:yamt/features/inventory/presentation/models/inventory_item_eat_sheet_result.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_inedible_line.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_missing_values_hint.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_page_header.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_sheet_l10n.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_sheet_text_field.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_when_menu.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/inventory_item_eat_label_section.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The head of the item eat page with the picture of [item] in the corner,
/// around the top row of the page. [brand], [caption] and [imageBytes] stand
/// in place of the item's own.
EatPageHeader Function(EatPageTopRow) inventoryItemEatSheetHead({
  required WidgetRef ref,
  required AppLocalizations l10n,
  required InventoryItemEatSheetState state,
  required InventoryItem item,
  required String? brand,
  required String? caption,
  required Uint8List? imageBytes,
  required bool canChangeIcon,
}) {
  final icon = ref.watch(
    itemIconsProvider.select((known) => inventoryItemIcon(item, known)),
  );
  return (topRow) => inventoryItemEatHeader(
    l10n: l10n,
    state: state,
    item: item,
    icon: icon,
    brand: brand,
    caption: caption,
    imageBytes: imageBytes,
    canChangeIcon: canChangeIcon,
    topRow: topRow,
  );
}

/// The day and meal control of the item eat page.
EatWhenMenu inventoryItemEatWhenMenu(
  InventoryItemEatSheetState state,
  InventoryItemEatSheetController controller,
  bool allowsPlanDays,
) => EatWhenMenu(
  loggedAt: state.loggedAt,
  today: state.today,
  mealType: state.mealType,
  onDayPicked: controller.setLoggedDay,
  onMealTypeChanged: controller.setMealType,
  allowsPlanDays: allowsPlanDays,
);

/// The content of the item eat page above the dock: the nutrition label, or
/// [header] in its place, the line naming missing values, the inedible share
/// and [footer].
List<Widget> inventoryItemEatSheetContent({
  required AppLocalizations l10n,
  required InventoryItemEatSheetState state,
  required InventoryItemEatSheetController controller,
  required EatSheetTextField inedible,
  required InventoryItem item,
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
    header ??
        InventoryItemEatLabelSection(
          item: item,
          state: state,
          showsHeader: false,
        ),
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
