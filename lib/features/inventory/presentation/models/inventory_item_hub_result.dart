import 'package:meta/meta.dart';
import 'package:yamt/features/calories/domain/calorie_entry_bundle_component.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_eat_request.dart';
import 'package:yamt/features/inventory/domain/inventory_receipt_manual_product_models.dart';
import 'package:yamt/features/inventory/presentation/controllers/inventory_item_eat_sheet_state.dart';

/// A food picked to log together with the hub's item.
///
/// A food found by search carries its [InventoryReceiptManualProductResult];
/// its item is a draft that becomes a stock item only when the foods are
/// logged.
typedef InventoryCombinePick = ({
  InventoryItem item,
  InventoryItemEatRequest request,
  CalorieEntryBundleComponent component,
  InventoryReceiptManualProductResult? searchResult,
});

/// What was entered for a food of a meal that goes on in the selection mode:
/// the whole input of the hub item's page, or the amount of a row.
typedef InventoryEnteredAmount = ({
  InventoryItemEatSheetState? input,
  InventoryItemEatRequest? request,
});

/// What the item hub closed with.
sealed class InventoryItemHubResult {
  const new();
}

/// Log the entered amount of the hub's item.
@immutable
final class InventoryItemHubEat extends InventoryItemHubResult {
  /// Creates the result.
  const new(this.request);

  /// The entered amount and log time.
  final InventoryItemEatRequest request;
}

/// Log the hub's item together with [picks] as one entry, or keep them in
/// stock as one prepared meal. The hub's item may have left the meal.
@immutable
final class InventoryItemHubMeal extends InventoryItemHubResult {
  /// Creates the result.
  const new({
    required this.request,
    required this.picks,
    required this.keepInStock,
    required this.includesItem,
  });

  /// The entered amount and log time of the hub's item.
  final InventoryItemEatRequest request;

  /// The other foods.
  final List<InventoryCombinePick> picks;

  /// Whether the foods go into stock as a prepared meal instead of the diary.
  final bool keepInStock;

  /// Whether the hub's item is part of the meal. Without it the meal is
  /// made of [picks] alone; [request] still carries the log time and meal.
  final bool includesItem;
}

/// Continue the meal in the stock selection mode: [picks] and, when
/// [includesItem] is set, the hub's item start selected (#654).
@immutable
final class InventoryItemHubCombine extends InventoryItemHubResult {
  /// Creates the result.
  const new({required this.picks, required this.includesItem, this.input});

  /// What the page of the hub's item had entered, if it stays in the meal.
  final InventoryItemEatSheetState? input;

  /// The foods already picked on the hub.
  final List<InventoryCombinePick> picks;

  /// Whether the hub's item stays part of the meal.
  final bool includesItem;
}
