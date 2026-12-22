import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/core/utils/product_image_url.dart';
import 'package:yamt/features/inventory/domain/food_sharing.dart';
import 'package:yamt/features/inventory/domain/global_food_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/scanner/domain/models/product_candidate.dart';
import 'package:yamt/features/scanner/domain/models/receipt_line_item.dart';
import 'package:yamt/features/scanner/domain/models/scanned_receipt.dart';

/// Builds the Vorrat item that a save writes for [item] with the id [id].
///
/// The item points at the catalog id of its product only when [sharing]
/// says that the catalog has it or gets it first; a private product gets a
/// pending id.
InventoryItem buildReceiptInventoryItem(
  ScannedReceipt receipt,
  ReceiptLineItem item,
  FoodSharing sharing,
  DateTime now,
  String id,
) {
  final product = item.matchedProduct;
  final amount = _resolveInventoryAmount(item, product);
  // A plain food has its own rule for a line without a weight (GF17).
  final size = product?.sizeFor(amount.weight);
  final weight = size?.packageSize ?? amount.weight;
  final unitPrice =
      item.unitPrice ??
      (item.quantity > 0 ? (item.totalPrice / item.quantity) : item.totalPrice);

  final inventoryItem = InventoryItem.create(
    id: id,
    name: item.displayName,
    storeName: receipt.storeName ?? '',
    // When the item was added; the receipt's own date stays in
    // receiptDate, so the Vorrat sorts a late scan as new.
    entryDate: now,
    quantity: amount.quantity,
    initialQuantity: amount.quantity,
    unitPrice: unitPrice,
    currencyCode: receipt.currency,
    weight: weight,
    barcode: product?.barcode,
    brand: product?.brand,
    category: product?.category,
    imageUrl: product?.imageUrl,
    nutrition: product?.nutrition,
    servingSize: product?.servingSize,
    servingQuantity: size?.servingQuantity,
    servingQuantityUnit: size?.servingQuantityUnit,
    ocrName: item.rawName,
    receiptId: receipt.id,
    receiptDate: receipt.dateTime,
    // A private product has no catalog id; the item gets its pending id.
    globalFoodItemId: sharing.catalogProduct || sharing.catalogIdAtOnce
        ? product?.id
        : null,
  ).withDerivedAmount(weight: weight, quantity: amount.quantity);
  return inventoryItem.copyWith(
    productSnapshot: inventoryItem.productSnapshot.copyWith(
      genericFood: product?.genericFood,
      icon: switch (product?.iconName) {
        final name? => ItemIcon.given(name),
        null => null,
      },
    ),
  );
}

/// Builds the catalog product, and the product of the alias, that the cook's
/// choice for [item] stands for. The image is the shareable one only: the
/// Vorrat item keeps its own.
GlobalFoodItem buildReceiptGlobalItem(
  ProductCandidate product,
  String? storeName,
  ReceiptLineItem item,
  DateTime now,
) {
  return GlobalFoodItem.create(
    id: product.id,
    name: product.name,
    now: now,
    brand: product.brand,
    category: product.category,
    storeName: storeName,
    barcode: product.barcode,
    imageUrl: shareableProductImageUrl(product.imageUrl),
    packageWeight: _packageSize(item, product),
    nutrition: product.nutrition,
    servingSize: product.servingSize,
    servingQuantity: product.servingQuantity,
    servingQuantityUnit: product.servingQuantityUnit,
  );
}

/// The package size that the shared catalog product of [product] gets. A
/// product that the cook created or picked in the search has its own size,
/// which the cook saw and may have changed; it comes before the weight that
/// the analysis read from the receipt line [item]. For any other product the
/// receipt line comes first. The Vorrat item does not use this: its weight is
/// the receipt line's first.
String? _packageSize(ReceiptLineItem item, ProductCandidate? product) {
  final ownSize = switch (product?.source) {
    CandidateSource.created ||
    CandidateSource.manualSearch ||
    CandidateSource.aiEstimate => true,
    _ => false,
  };
  return ownSize
      ? _firstNonEmpty(product?.packageSize, item.packageWeight)
      : _firstNonEmpty(item.packageWeight, product?.packageSize);
}

({int quantity, String? weight}) _resolveInventoryAmount(
  ReceiptLineItem item,
  ProductCandidate? product,
) {
  if (item.soldWeight case final weight?) {
    return (quantity: 1, weight: weight);
  }

  return (
    quantity: item.quantity.toInt().clamp(1, 9999),
    weight: _firstNonEmpty(item.packageWeight, product?.packageSize),
  );
}

String? _firstNonEmpty(String? primary, String? fallback) {
  final primaryValue = primary?.trim();
  if (primaryValue != null && primaryValue.isNotEmpty) return primaryValue;
  final fallbackValue = fallback?.trim();
  return fallbackValue == null || fallbackValue.isEmpty ? null : fallbackValue;
}
