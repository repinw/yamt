import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/utils/currency_format.dart';
import 'package:yamt/features/inventory/application/'
    'inventory_manual_add_product_factory.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_receipt_manual_product_models.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_receipt_line.dart';
import 'package:yamt/features/scanner/domain/contracts/'
    'receipt_manual_product_picker.dart';
import 'package:yamt/features/scanner/domain/models/product_candidate.dart';
import 'package:yamt/features/scanner/domain/models/receipt_line_item.dart';
import 'package:yamt/features/scanner/domain/models/scanned_receipt.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Concrete adapter implementing [ReceiptManualProductPicker] by navigating
/// to Yamt's app-wide ProductSearchHub.
class YamtReceiptManualProductPicker implements ReceiptManualProductPicker {
  /// Creates a [YamtReceiptManualProductPicker].
  const new();

  @override
  Future<ProductCandidate?> pickProduct(
    BuildContext context, {
    required ScannedReceipt receipt,
    required ReceiptLineItem line,
    bool scans = false,
  }) async {
    final now = DateTime.now();
    final price = buildCurrencyFormat(
      locale: Localizations.localeOf(context).toString(),
      currencyCode: receipt.currency,
    ).format(line.effectivePrice);
    final result = await context.push<InventoryReceiptManualProductResult>(
      AppRoutes.homeProductSearchHub,
      extra: ProductSearchHubRouteArgs.selection(
        item: InventoryItem.create(
          id: 'picker_${now.microsecondsSinceEpoch}',
          name: line.searchQuery,
          // Marks the pick as one for a receipt line.
          ocrName: line.searchQuery,
          entryDate: now,
          storeName: receipt.storeName ?? '',
          quantity: 1,
          brand: line.rawBrand,
          weight: line.packageWeight,
        ),
        initialQuery: line.searchQuery,
        initialIntent: scans
            ? ProductSearchHubInitialIntent.barcode
            : ProductSearchHubInitialIntent.search,
        receiptLine: ProductSearchReceiptLine(
          name: line.rawName,
          quantity: AppLocalizations.of(context)!
              .receiptLineQuantity(line.quantity),
          price: price,
        ),
      ),
    );
    return result == null ? null : mapResultToCandidate(result);
  }

  /// Converts an [InventoryReceiptManualProductResult] into a
  /// [ProductCandidate].
  ///
  /// The candidate keeps what the save needs to share the product like a new
  /// Vorrat item: its id, whether the catalog must get it, and whether the
  /// cook typed it, took an AI estimate, or picked a plain food. A plain food
  /// keeps what makes it one, and nothing of the amount of the pick (GF17).
  static ProductCandidate mapResultToCandidate(
    InventoryReceiptManualProductResult result,
  ) {
    final item = result.item;
    final food = item.genericFood;
    final isPlain = food != null;
    return ProductCandidate(
      id: _productId(result),
      name: item.name,
      brand: item.brand,
      barcode: item.barcode,
      imageUrl: item.imageUrl,
      packageSize: isPlain ? null : item.weight,
      source: _sourceOf(result),
      requiresPersistence: result.requiresGlobalPersistence,
      nutrition: item.nutrition,
      // Carries "Gramm pro Stück" of a product counted in pieces.
      servingSize: item.servingSize,
      servingQuantity: isPlain ? null : item.servingQuantity,
      servingQuantityUnit: isPlain ? null : item.servingQuantityUnit,
      genericFood: food,
      iconName: isPlain ? item.icon?.name : null,
    );
  }

  static CandidateSource _sourceOf(InventoryReceiptManualProductResult result) {
    if (result.item.genericFood != null) return CandidateSource.plainFood;
    if (result.item.staysPrivate) return CandidateSource.aiEstimate;
    if (result.selectedProduct == null &&
        result.selectedGlobalFoodItemId == null) {
      return CandidateSource.created;
    }
    return CandidateSource.manualSearch;
  }

  /// The catalog id of a picked product, else the id that the Vorrat gives
  /// a product with this barcode, else the id of the picker's own item.
  static String _productId(InventoryReceiptManualProductResult result) {
    final item = result.item;
    final barcode = item.normalizedBarcode;
    if (result.selectedGlobalFoodItemId case final catalogId?) return catalogId;
    if (barcode == null) return item.id;
    return buildInventoryManualAddGlobalFoodItem(
      item: item,
      barcode: barcode,
      now: item.entryDate,
      packageWeight: null,
      manualGlobalFoodItemId: item.id,
      selectedProduct: result.selectedProduct,
    ).id;
  }
}
