import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/features/inventory/application/'
    'global_food_item_matcher.dart';
import 'package:yamt/features/inventory/domain/food_estimate.dart';
import 'package:yamt/features/inventory/domain/food_sharing.dart';
import 'package:yamt/features/inventory/domain/global_food_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_stock_changes.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_receipt_manual_product_models.dart';
import 'package:yamt/features/inventory/presentation/models/inventory_manual_product_search_request.dart';

const _swapGlobalFoodIdPrefix = 'global-food-';

/// Describes the product data that should replace an inventory item.
class InventoryItemCandidateSwapRequest {
  /// The inventory item candidate swap request.
  const new({
    required this.resolvedProduct,
    required this.sharing,
    required this.weight,
    this.aiEstimated = false,
    this.aiEstimate,
    this.plainFood,
  });

  /// The resolved product.
  final GlobalFoodItem resolvedProduct;

  /// What the swap shares with other users.
  final FoodSharing sharing;

  /// The weight.
  final String? weight;

  /// Whether the product is an AI estimate, which stays the user's own
  /// (#701).
  final bool aiEstimated;

  /// The estimate of an [aiEstimated] product, which the item keeps (#763).
  final SavedFoodEstimate? aiEstimate;

  /// What the item keeps of a plain food, which stays private (#967); null
  /// for every other product.
  final SwappedPlainFood? plainFood;
}

/// Opens the product search, which shows as a sheet (#940), and returns the
/// product chosen there to replace that of [item]; null when nothing is.
Future<InventoryItemCandidateSwapRequest?> showInventoryItemCandidateSwapFlow({
  required BuildContext context,
  required WidgetRef ref,
  required InventoryItem item,
}) async {
  final matcher = ref.read(globalFoodItemMatcherProvider);
  // The hub reads the request and returns the picked product.
  final result = await context.push<InventoryReceiptManualProductResult>(
    AppRoutes.homeProductSearchHub,
    extra: InventoryManualProductSearchRequest(
      item: item.handedToSwap,
      replacesPlainFood: item.genericFood != null,
      includeStoreInSearch: false,
      includeWeightInSearch: false,
    ),
  );
  if (result == null) {
    return null;
  }

  return buildInventoryItemCandidateSwapRequestFromManualResult(
    result: result,
    matcher: matcher,
  );
}

/// Builds a swap request from the manual product search result.
InventoryItemCandidateSwapRequest
buildInventoryItemCandidateSwapRequestFromManualResult({
  required InventoryReceiptManualProductResult result,
  required GlobalFoodItemMatcher matcher,
}) {
  final selectedProduct = result.selectedProduct;
  if (selectedProduct != null) {
    final candidate = matcher.candidateFromExternalResult(selectedProduct);
    return InventoryItemCandidateSwapRequest(
      resolvedProduct: _productFromManualItem(
        item: result.item,
        id: candidate.item.id,
        packageWeight: selectedProduct.packageWeight,
        servingSize: selectedProduct.servingSize,
        servingQuantity: selectedProduct.servingQuantity,
        servingQuantityUnit: selectedProduct.servingQuantityUnit,
      ),
      sharing: FoodSharing.forSwap(
        staysPrivate: false,
        requiresGlobalPersistence: true,
        picksCatalogProduct: false,
        picksExternalProduct: true,
        hasBarcode: result.item.normalizedBarcode != null,
      ),
      weight: result.item.weight,
    );
  }

  final selectedGlobalFoodItemId = result.selectedGlobalFoodItemId;
  return InventoryItemCandidateSwapRequest(
    resolvedProduct: _productFromManualItem(
      item: result.item,
      id:
          selectedGlobalFoodItemId ??
          '$_swapGlobalFoodIdPrefix${const Uuid().v4()}',
      packageWeight: result.item.weight,
      servingSize: result.item.servingSize,
      servingQuantity: result.item.servingQuantity,
      servingQuantityUnit: result.item.servingQuantityUnit,
    ),
    sharing: FoodSharing.forSwap(
      staysPrivate: result.item.staysPrivate,
      requiresGlobalPersistence: result.requiresGlobalPersistence,
      picksCatalogProduct: selectedGlobalFoodItemId != null,
      picksExternalProduct: false,
      hasBarcode: result.item.normalizedBarcode != null,
    ),
    weight: result.item.weight,
    aiEstimated: result.item.aiEstimated,
    aiEstimate: result.item.productSnapshot.aiEstimate,
    plainFood: result.item.swappedPlainFood,
  );
}

GlobalFoodItem _productFromManualItem({
  required InventoryItem item,
  required String id,
  required String? packageWeight,
  required String? servingSize,
  required double? servingQuantity,
  required String? servingQuantityUnit,
}) {
  return GlobalFoodItem.create(
    id: id,
    name: item.name,
    now: DateTime.now(),
    brand: item.brand,
    category: item.category,
    barcode: item.barcode,
    imageUrl: item.imageUrl,
    packageWeight: packageWeight,
    servingSize: servingSize,
    servingQuantity: servingQuantity,
    servingQuantityUnit: servingQuantityUnit,
    foodFingerprint: item.resolvedFoodFingerprint,
    nutrition: item.nutrition,
  );
}
