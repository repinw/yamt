import 'package:yamt/core/domain/eat_selection.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_eat_request.dart';

/// Initial action for the manual product launcher.
enum InventoryReceiptManualProductInitialIntent {
  /// Show the launcher without opening a child flow.
  launcher,

  /// Open the text search editor immediately.
  manualSearch,

  /// Open the AI suggestion page immediately.
  aiSuggestion,

  /// Open the barcode scanner immediately.
  barcodeScan,
}

/// Defines inventory receipt manual product action.
enum InventoryReceiptManualProductAction {
  /// Save only to inventory.
  addToInventory,

  /// Save to inventory and continue to eat flow.
  eatNow,
}

/// Defines inventory receipt manual product result.
class InventoryReceiptManualProductResult {
  /// The inventory receipt manual product result.
  const new({
    required this.item,
    required this.action,
    this.selectedProduct,
    this.selectedGlobalFoodItemId,
    this.requiresGlobalPersistence = true,
    this.globalPackageWeight,
    this.skipMissingBarcodePrompt = false,
    this.confirmed = false,
    this.eatSelection,
    this.eatRequest,
    this.joinsCollection = false,
  });

  /// The item.
  final InventoryItem item;

  /// The action.
  final InventoryReceiptManualProductAction action;

  /// The selected product.
  final OffProductSearchResult? selectedProduct;

  /// The selected global food item id.
  final String? selectedGlobalFoodItemId;

  /// The requires global persistence.
  final bool requiresGlobalPersistence;

  /// The package weight to persist on the global product.
  final String? globalPackageWeight;

  /// Whether missing barcode prompt should be skipped.
  final bool skipMissingBarcodePrompt;

  /// Whether the page that made the food already confirmed [action], such
  /// as "In Vorrat" on the AI page, so no review page follows.
  final bool confirmed;

  /// Generic eat selection to complete after saving.
  final EatSelection? eatSelection;

  /// Eat request entered on the eat page before saving. It wins over
  /// [eatSelection] and keeps portion details.
  final InventoryItemEatRequest? eatRequest;

  /// Whether "Noch etwas" confirmed the food: it joins the collection of the
  /// search instead of being saved.
  final bool joinsCollection;

  /// The same result, confirmed by "Noch etwas".
  InventoryReceiptManualProductResult joiningCollection() =>
      _copy(item: item, eatRequest: eatRequest, joins: true);

  /// The same result for [item], for example with another stock amount.
  InventoryReceiptManualProductResult withItem(InventoryItem item) {
    return _copy(item: item, eatRequest: eatRequest);
  }

  /// The same result with [packages] packages of the product, its amount
  /// derived from the package size.
  InventoryReceiptManualProductResult withPackages(int packages) => withItem(
    item.withDerivedAmount(quantity: packages, fallbackUnit: item.amountUnit),
  );

  /// The same result, eaten as entered in [request].
  InventoryReceiptManualProductResult withEatRequest(
    InventoryItemEatRequest request,
  ) {
    return _copy(item: item, eatRequest: request);
  }

  InventoryReceiptManualProductResult _copy({
    required InventoryItem item,
    required InventoryItemEatRequest? eatRequest,
    bool joins = false,
  }) {
    return InventoryReceiptManualProductResult(
      item: item,
      action: action,
      selectedProduct: selectedProduct,
      selectedGlobalFoodItemId: selectedGlobalFoodItemId,
      requiresGlobalPersistence: requiresGlobalPersistence,
      globalPackageWeight: globalPackageWeight,
      skipMissingBarcodePrompt: skipMissingBarcodePrompt,
      confirmed: confirmed || joins,
      eatSelection: eatSelection,
      eatRequest: eatRequest,
      joinsCollection: joinsCollection || joins,
    );
  }
}
