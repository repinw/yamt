import 'dart:developer' show log;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_manual_add_amount_service.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_receipt_manual_product_models.dart';
import 'package:yamt/features/inventory/presentation/controllers/'
    'inventory_item_eat_controller.dart';
import 'package:yamt/features/inventory/presentation/controllers/'
    'rest_to_stock_question_controller.dart';
import 'package:yamt/features/inventory/presentation/'
    'inventory_amount_unit_l10n.dart';
import 'package:yamt/features/inventory/presentation/'
    'inventory_manual_add_eat_flow.dart';
import 'package:yamt/features/inventory/presentation/'
    'inventory_manual_product_eat_save_flow.dart';
import 'package:yamt/features/inventory/presentation/'
    'inventory_manual_product_eat_selection_flow.dart';
import 'package:yamt/features/inventory/presentation/inventory_pack_eat_flow.dart';
import 'package:yamt/features/inventory/presentation/models/inventory_item_eat_sheet_result.dart';
import 'package:yamt/features/inventory/presentation/models/inventory_manual_product_save_outcome.dart';
import 'package:yamt/features/inventory/presentation/widgets/'
    'inventory_pack_choice_sheet.dart';
import 'package:yamt/features/inventory/presentation/widgets/'
    'inventory_rest_to_stock_dialog.dart';
import 'package:yamt/l10n/app_localizations.dart';

const _inventoryManualProductEatFlowLogName =
    'InventoryManualProductEatCompletionFlow';

/// Saves a manual product result and continues into the eat flow.
Future<InventoryManualProductSaveOutcome> saveManualProductResultForEatFlow({
  required BuildContext context,
  required ProviderContainer container,
  required AppLocalizations l10n,
  required InventoryReceiptManualProductResult result,
  MealType? preselectedMealType,
  DateTime? preselectedLoggedAt,
}) async {
  try {
    return await _saveManualProductResultForEatFlow(
      context: context,
      container: container,
      l10n: l10n,
      result: result,
      preselectedMealType: preselectedMealType,
      preselectedLoggedAt: preselectedLoggedAt,
    );
  } on Object catch (error, stackTrace) {
    log(
      'Failed to complete manual product eat flow.',
      name: _inventoryManualProductEatFlowLogName,
      error: error,
      stackTrace: stackTrace,
    );
    return const InventoryManualProductSaveOutcome.failed();
  }
}

Future<InventoryManualProductSaveOutcome> _saveManualProductResultForEatFlow({
  required BuildContext context,
  required ProviderContainer container,
  required AppLocalizations l10n,
  required InventoryReceiptManualProductResult result,
  required MealType? preselectedMealType,
  required DateTime? preselectedLoggedAt,
}) async {
  final eatResult = await InventoryManualProductEatSelectionFlow.resolve(
    context: context,
    l10n: l10n,
    item: result.item,
    selectedRequest:
        result.eatRequest ??
        inventoryManualAddEatRequestFromSelection(result.eatSelection),
    preselectedMealType: preselectedMealType,
    preselectedLoggedAt: preselectedLoggedAt,
  );
  if (!context.mounted || eatResult == null) {
    log(
      'Manual product eat selection closed without a result '
      '(mounted=${context.mounted}).',
      name: _inventoryManualProductEatFlowLogName,
    );
    return const InventoryManualProductSaveOutcome.canceled();
  }
  final choice = await InventoryPackEatFlow.ask(
    context,
    container: container,
    item: result.item,
  );
  if (!context.mounted || choice == null) {
    return const InventoryManualProductSaveOutcome.canceled();
  }
  if (choice case InventoryPackChosen(:final item)) {
    final entry = await InventoryPackEatFlow.eat(
      context,
      from: result.item,
      pack: item,
      request: eatResult.request,
    );
    return entry == null
        ? const InventoryManualProductSaveOutcome.canceled()
        : InventoryManualProductSaveOutcome.saved(item);
  }
  final eating = container.read(inventoryItemEatControllerProvider.notifier);
  if (eating.isPlan(eatResult.request)) {
    return await planManualProductResult(
      context: context,
      container: container,
      l10n: l10n,
      result: result,
      request: eatResult.request,
      adjustItem: (item) => resizeInventoryManualAddItemToConsumedAmount(
        item: item,
        inventoryAmount: eatResult.request.inventoryAmount,
      ),
    );
  }

  // A rest of a known package may stay in the Vorrat instead of being
  // dropped with the resize to the eaten amount.
  final keepsRest = await _askKeepRest(
    context,
    container,
    result.item,
    eatResult,
  );
  if (!context.mounted) {
    return const InventoryManualProductSaveOutcome.canceled();
  }

  return await storeAndEatManualProductResult(
    context: context,
    container: container,
    l10n: l10n,
    result: result,
    adjustItem: (item) =>
        keepsRest ? item : eatenManualProductItem(item, eatResult.request),
    eat: (saved) async =>
        !context.mounted ||
        await completeInventoryManualAddEatFlow(
          context: context,
          item: saved,
          request: eatResult.request,
        ),
  );
}

/// Asks whether the rest of [item]'s package goes into the Vorrat, when its
/// package size is known and [eatResult] does not eat all of it. With the
/// question turned off in the settings nothing is asked and the rest is not
/// kept.
Future<bool> _askKeepRest(
  BuildContext context,
  ProviderContainer container,
  InventoryItem item,
  InventoryItemEatSheetResult eatResult,
) async {
  final asks = await container
      .read(restToStockQuestionControllerProvider.notifier)
      .loadEnabled();
  if (!asks || !context.mounted) {
    return false;
  }
  final rest = inventoryManualAddRestAmount(
    item: item,
    inventoryAmount: eatResult.request.inventoryAmount,
  );
  final unit = item.amountUnit;
  if (rest == null || unit == null) {
    return false;
  }
  final amount = formatInventoryAmountValue(
    amount: rest,
    unit: unit,
    scale: item.amountScale,
  );
  final l10n = AppLocalizations.of(context)!;
  return await showInventoryRestToStockDialog(
    context,
    container: container,
    rest: l10n.inventoryEatSheetAmountWithUnit(
      amount,
      unit.localizedName(l10n),
    ),
    food: item.name,
  );
}
