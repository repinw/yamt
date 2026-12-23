import 'package:collection/collection.dart';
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
import 'package:yamt/features/inventory/domain/global_food_match_candidate.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_stock_changes.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_receipt_manual_product_models.dart';
import 'package:yamt/features/inventory/domain/'
    'receipt_review_item_draft.dart';
import 'package:yamt/features/inventory/presentation/models/inventory_manual_product_search_request.dart';
import 'package:yamt/features/inventory/presentation/widgets/'
    'inventory_receipt_candidate_picker_sheet.dart';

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

/// Runs the inventory candidate swap picker and returns the chosen product.
Future<InventoryItemCandidateSwapRequest?> showInventoryItemCandidateSwapFlow({
  required BuildContext context,
  required WidgetRef ref,
  required InventoryItem item,
}) async {
  final matcher = ref.read(globalFoodItemMatcherProvider);
  final lookup = await matcher.lookUpCandidates(item);
  final candidates = lookup.candidates;
  if (!context.mounted) {
    return null;
  }

  final draft = ReceiptReviewItemDraft(
    item: item,
    candidates: candidates,
    selectedGlobalFoodItemId: matcher.defaultSelectionFor(candidates),
    selectionNeedsReview: matcher.defaultSelectionNeedsReviewFor(candidates),
    ocrName: item.ocrName,
  );
  final selection = await showModalBottomSheet<ReceiptCandidatePickerSelection>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      return InventoryReceiptCandidatePickerSheet(
        draft: draft,
        sourceFailed: lookup.sourceFailed,
      );
    },
  );
  if (!context.mounted || selection == null) {
    return null;
  }

  return await switch (selection.kind) {
    ReceiptCandidatePickerSelectionKind.candidate =>
      buildInventoryItemCandidateSwapRequestFromCandidate(
        draft: draft,
        candidateId: selection.candidateId,
        sourceItem: item,
      ),
    ReceiptCandidatePickerSelectionKind.manualEntry => _manualEntryRequest(
      context: context,
      item: item,
      matcher: matcher,
    ),
  };
}

/// Builds a swap request from a selected candidate id.
InventoryItemCandidateSwapRequest?
buildInventoryItemCandidateSwapRequestFromCandidate({
  required ReceiptReviewItemDraft draft,
  required String? candidateId,
  required InventoryItem sourceItem,
}) {
  if (candidateId == null) {
    return null;
  }

  final candidate = _candidateById(draft.candidates, candidateId);
  if (candidate == null) {
    return null;
  }

  return InventoryItemCandidateSwapRequest(
    resolvedProduct: candidate.item,
    sharing: FoodSharing.forSwap(
      staysPrivate: false,
      requiresGlobalPersistence: candidate.requiresPersistence,
      picksCatalogProduct: !candidate.requiresPersistence,
      picksExternalProduct: candidate.requiresPersistence,
      hasBarcode: candidate.item.normalizedBarcode != null,
    ),
    weight: sourceItem.weight ?? candidate.item.packageWeight,
  );
}

Future<InventoryItemCandidateSwapRequest?> _manualEntryRequest({
  required BuildContext context,
  required InventoryItem item,
  required GlobalFoodItemMatcher matcher,
}) async {
  // The hub reads the request and returns the picked product.
  final result = await context.push<InventoryReceiptManualProductResult>(
    AppRoutes.homeProductSearchHub,
    extra: InventoryManualProductSearchRequest(
      // A typed product does not stay a plain food. Any other item goes as it
      // is, so an AI estimate stays one and private.
      item: item.genericFood == null ? item : item.asOtherFood(),
      includeStoreInSearch: false,
      includeWeightInSearch: false,
    ),
  );
  if (!context.mounted || result == null) {
    return null;
  }

  return buildInventoryItemCandidateSwapRequestFromManualResult(
    result: result,
    matcher: matcher,
    sourceItem: item,
  );
}

/// Builds a swap request from the manual product search result for
/// [sourceItem].
InventoryItemCandidateSwapRequest
buildInventoryItemCandidateSwapRequestFromManualResult({
  required InventoryReceiptManualProductResult result,
  required GlobalFoodItemMatcher matcher,
  required InventoryItem sourceItem,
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
  final item = _withoutPlainPiece(result: result, sourceItem: sourceItem);
  return InventoryItemCandidateSwapRequest(
    resolvedProduct: _productFromManualItem(
      item: item,
      id:
          selectedGlobalFoodItemId ??
          '$_swapGlobalFoodIdPrefix${const Uuid().v4()}',
      packageWeight: item.weight,
      servingSize: item.servingSize,
      servingQuantity: item.servingQuantity,
      servingQuantityUnit: item.servingQuantityUnit,
    ),
    sharing: FoodSharing.forSwap(
      staysPrivate: item.staysPrivate,
      requiresGlobalPersistence: result.requiresGlobalPersistence,
      picksCatalogProduct: selectedGlobalFoodItemId != null,
      picksExternalProduct: false,
      hasBarcode: item.normalizedBarcode != null,
    ),
    weight: item.weight,
    aiEstimated: item.aiEstimated,
    aiEstimate: item.productSnapshot.aiEstimate,
    plainFood: switch (item.genericFood) {
      final saved? => (saved: saved, icon: item.icon),
      null => null,
    },
  );
}

/// The item of [result], without the piece of the plain food that
/// [sourceItem] is, which the search page opens with. The piece stays on a
/// product counted in pieces without a catalog id: it cannot be told from a
/// typed one, whose "Gramm pro Stück" is its own.
InventoryItem _withoutPlainPiece({
  required InventoryReceiptManualProductResult result,
  required InventoryItem sourceItem,
}) {
  final item = result.item;
  final keepsServing =
      sourceItem.genericFood == null ||
      item.genericFood != null ||
      item.aiEstimated ||
      item.amountUnit == InventoryAmountUnit.piece &&
          result.selectedGlobalFoodItemId == null ||
      // Another serving is the product's own, such as a label's.
      item.servingQuantity != sourceItem.servingQuantity ||
      item.servingQuantityUnit != sourceItem.servingQuantityUnit;
  if (keepsServing) return item;
  return item.copyWith(
    servingSize: null,
    servingQuantity: null,
    servingQuantityUnit: null,
  );
}

GlobalFoodMatchCandidate? _candidateById(
  List<GlobalFoodMatchCandidate> candidates,
  String candidateId,
) {
  return candidates.firstWhereOrNull((candidate) {
    return candidate.item.id == candidateId;
  });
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
