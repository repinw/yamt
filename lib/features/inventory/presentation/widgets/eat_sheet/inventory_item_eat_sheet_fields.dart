import 'package:flutter/widgets.dart';
import 'package:yamt/features/inventory/domain/inventory_amount_parser.dart';
import 'package:yamt/features/inventory/presentation/controllers/inventory_item_eat_sheet_portion_count.dart';
import 'package:yamt/features/inventory/presentation/controllers/inventory_item_eat_sheet_state.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_sheet_text_field.dart';

/// The text fields of the item eat page, kept in step with its state.
class InventoryItemEatSheetFields {
  /// Amount in the item's unit.
  final inventoryAmount = EatSheetTextField();

  /// Weight of one piece.
  final pieceWeight = EatSheetTextField();

  /// Amount that is not eaten, such as a peel.
  final inedibleAmount = EatSheetTextField();

  /// Shows the texts of [state] in the fields.
  void sync(InventoryItemEatSheetState state) {
    if (countsWeightPortions(state)) {
      inventoryAmount.syncValue(
        portionWeightText(state),
        parsePositiveDecimalInput,
      );
    } else {
      inventoryAmount.sync(state.inventoryAmountText);
    }
    pieceWeight.sync(state.portionAmountText);
    inedibleAmount.sync(state.inedibleAmountText);
  }

  /// Follows a change of [next] from [previous]: syncs the texts, and focuses
  /// the inedible field when it opens, from its link or a menu, or lets go of
  /// it when it closes. [isMounted] tells whether the page is still there
  /// once its next frame is built.
  void follow(
    InventoryItemEatSheetState? previous,
    InventoryItemEatSheetState next, {
    required bool Function() isMounted,
  }) {
    sync(next);
    if (previous?.isInedibleExpanded == next.isInedibleExpanded) {
      return;
    }
    final focusNode = inedibleAmount.focusNode;
    if (!next.isInedibleExpanded) {
      focusNode.unfocus();
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (isMounted()) focusNode.requestFocus();
    });
  }

  /// Releases all fields.
  void dispose() {
    for (final field in [inventoryAmount, pieceWeight, inedibleAmount]) {
      field.dispose();
    }
  }
}
