import 'package:yamt/core/utils/store_name_normalizer.dart';
import 'package:yamt/features/inventory/application/global_food_matcher_limits.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/global_food_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

/// External Open Food Facts-backed candidate source.
class OffProductCandidateSource {
  /// Creates an external candidate source.
  const new({required this._repository});

  final OffProductSearchRepository? _repository;

  /// Searches external products for [item], a receipt line as printed.
  ///
  /// [readableName] is the name the receipt AI gave the line, if any.
  Future<List<OffProductSearchResult>> search(
    InventoryItem item, {
    String? readableName,
  }) async {
    final repository = _repository;
    if (repository == null) {
      return const <OffProductSearchResult>[];
    }

    final rawQuery = (item.ocrName ?? item.name).trim();
    if (rawQuery.isEmpty) {
      return const <OffProductSearchResult>[];
    }

    final store = offSearchStoreFor(
      storeName: item.storeName,
      brand: item.brand,
    );
    // The server cleans the line up itself (brand, weight, packaging words,
    // a brand that only names the store), so the journal and the search eval
    // see what the receipt really says.
    return await repository.search(
      query: rawQuery,
      store: store,
      brand: item.brand?.trim(),
      weight: item.weight?.trim(),
      limit: globalFoodReviewCandidateLimitPerSource,
      isReceiptLine: true,
      readableName: readableName,
    );
  }

  /// Maps an external result into a global food item candidate.
  GlobalFoodItem productFrom(OffProductSearchResult result) {
    return GlobalFoodItem.create(
      id: productIdFor(result),
      name: result.name,
      now: DateTime.now(),
      brand: result.brand,
      barcode: result.code,
      imageUrl: result.imageUrl,
      packageWeight: result.packageWeight,
      servingSize: result.servingSize,
      servingQuantity: result.servingQuantity,
      servingQuantityUnit: result.servingQuantityUnit,
      nutrition: result.nutrition,
    );
  }

  /// Builds a stable product id for an external result.
  String productIdFor(OffProductSearchResult result) {
    final code = result.code.trim();
    if (code.isNotEmpty) {
      return 'off-$code';
    }

    final normalizedName = normalizeGlobalFoodText(result.name);
    final normalizedBrand = normalizeGlobalFoodText(result.brand ?? '');
    final composite = [
      normalizedName,
      normalizedBrand,
    ].where((value) => value.isNotEmpty).join('-');
    return 'off-${composite.isEmpty ? 'product' : composite}';
  }
}

/// The store sent to OFF search for a receipt line: Aldi or Netto when the
/// store or the receipt brand names them, else the normalized store name.
String? offSearchStoreFor({String? storeName, String? brand}) {
  return _resolveExternalStore(
    normalizedStoreName: normalizeStoreName(storeName),
    brandStore: _normalizeSupportedExternalStore(brand),
  );
}

String? _resolveExternalStore({
  required String? normalizedStoreName,
  required String? brandStore,
}) {
  final normalizedStore = _normalizeSupportedExternalStore(normalizedStoreName);
  if (normalizedStore != null) {
    return normalizedStore;
  }
  if (_isGeneralFallbackStore(normalizedStoreName)) {
    return normalizedStoreName;
  }
  return brandStore;
}

String? _normalizeSupportedExternalStore(String? rawValue) {
  final normalized = normalizeStoreName(rawValue);
  return switch (normalized) {
    'Aldi' => 'Aldi',
    'Netto' => 'Netto',
    _ => null,
  };
}

bool _isGeneralFallbackStore(String? normalizedStoreName) {
  if (normalizedStoreName == null || normalizedStoreName.isEmpty) {
    return false;
  }
  return normalizedStoreName != 'Unknown';
}
