import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/presentation/controllers/inventory_item_eat_sheet_state.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_sheet_text_field.dart';

/// The text fields of the item eat page, which follow its state.
class InventoryItemEatSheetFields {
  /// The number in the dock.
  final number = EatSheetTextField();

  /// The inedible share.
  final inedible = EatSheetTextField();

  var _isDisposed = false;

  /// Shows the texts of [state]. A number the page brings, such as the
  /// learned one, comes selected; a typed one is already in the field.
  void sync(InventoryItemEatSheetState state) {
    number.syncSelected(state.numberText);
    inedible.sync(state.inedibleAmountText);
  }

  /// Shows the texts of [next] and focuses the inedible field when it opens,
  /// from its link or the menu, and lets go of it when it closes.
  void follow(
    InventoryItemEatSheetState? previous,
    InventoryItemEatSheetState next,
  ) {
    sync(next);
    if (previous?.isInedibleExpanded == next.isInedibleExpanded) return;
    if (!next.isInedibleExpanded) {
      inedible.focusNode.unfocus();
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_isDisposed) inedible.focusNode.requestFocus();
    });
  }

  /// Disposes both fields.
  void dispose() {
    _isDisposed = true;
    number.dispose();
    inedible.dispose();
  }
}
