import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/utils/barcode_utils.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_receipt_manual_product_models.dart'
    as inventory_models;
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'product_search_collection_controller.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'manual_product_ai_search_result.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_ai_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_collect_page_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_editor_flow.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Edited product entry result with stable source key.
class ProductSearchHubEditedResult {
  /// Creates edited result.
  const new({required this.sourceKey, required this.result, this.photos});

  /// Key used for duplicate prevention.
  final String sourceKey;

  /// Edited product result.
  final inventory_models.InventoryReceiptManualProductResult result;

  /// The photos of its form, for the form opened again (K55).
  final ProductSearchHubFormPhotos? photos;
}

/// Opens AI entry flow. While foods are collected, the estimate joins them,
/// never the diary, and starts with their day and meal (S73).
Future<ProductSearchHubEditedResult?> openProductSearchHubAiEntry({
  required BuildContext context,
  required AppLocalizations l10n,
  required ProductSearchHubRouteArgs args,
  String initialPrompt = '',
}) async {
  var entryArgs = args;
  final container = ProviderScope.containerOf(context, listen: false);
  final collection = args.offersPlus
      ? container.read(productSearchCollectionControllerProvider)
      : const ProductSearchCollection();
  if (!collection.isEmpty) {
    final when = productSearchCollectionWhen(
      collection,
      args,
      container.read(clockProvider)(),
    );
    entryArgs = args.forCollecting(
      loggedAt: when.loggedAt,
      mealType: when.mealType,
    );
  }
  final result = await openProductSearchHubAiFlow(
    context: context,
    draftItem: buildProductSearchHubDraftItem(
      l10n: l10n,
      sourceItem: args.item,
    ),
    args: entryArgs,
    initialPrompt: initialPrompt,
    collects: !collection.isEmpty,
  );
  return _editedResult(result);
}

/// Edited result for a food picked on the AI page that the hub shows itself.
ProductSearchHubEditedResult productSearchHubAiEntryResult(
  ManualProductAiSearchResult result,
) {
  final edited = productSearchHubAiResult(result);
  return ProductSearchHubEditedResult(
    sourceKey: productSearchHubSourceKeyForResult(edited),
    result: edited,
  );
}

/// Opens custom product entry flow with an empty form.
///
/// A barcode in [searchQuery] is carried into the form. Other text is not.
Future<ProductSearchHubEditedResult?> openProductSearchHubCustomEntry({
  required BuildContext context,
  required AppLocalizations l10n,
  required ProductSearchHubRouteArgs args,
  String searchQuery = '',
}) async {
  final normalized = normalizeBarcode(searchQuery);
  final isBarcode = normalized.isNotEmpty && isSupportedBarcode(normalized);
  final photos = ProductSearchHubFormPhotos();
  final result = await openProductSearchHubCustomProductEditor(
    context: context,
    draftItem: buildProductSearchHubDraftItem(
      l10n: l10n,
      sourceItem: args.item,
    ),
    args: args,
    scannedBarcode: isBarcode ? normalized : null,
    photos: photos,
  );
  return _editedResult(result, photos);
}

/// Reopens the editor for a created product whose follow-up was canceled.
Future<ProductSearchHubEditedResult?> reopenProductSearchHubCreatedEntry({
  required BuildContext context,
  required ProductSearchHubRouteArgs args,
  required inventory_models.InventoryReceiptManualProductResult result,
  ProductSearchHubFormPhotos? photos,
}) async {
  // Without kept photos the food came from the AI page, where nothing was
  // chosen about a barcode. From now on it has been in the form.
  final kept = photos ?? ProductSearchHubFormPhotos();
  final edited = await openProductSearchHubCustomProductEditor(
    context: context,
    draftItem: result.item,
    args: args,
    photos: kept,
    isReopened: true,
    markedNoBarcode: photos != null && result.skipMissingBarcodePrompt,
  );
  return _editedResult(edited, kept);
}

ProductSearchHubEditedResult? _editedResult(
  inventory_models.InventoryReceiptManualProductResult? result, [
  ProductSearchHubFormPhotos? photos,
]) {
  if (result == null) {
    return null;
  }
  return ProductSearchHubEditedResult(
    sourceKey: productSearchHubSourceKeyForResult(result),
    result: result,
    photos: photos,
  );
}

/// Resolves duplicate-prevention key from edited result.
String productSearchHubSourceKeyForResult(
  inventory_models.InventoryReceiptManualProductResult result,
) {
  final barcode = result.item.normalizedBarcode;
  if (barcode != null && barcode.isNotEmpty) {
    return barcode;
  }
  return 'manual-${result.item.id}';
}
