import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';
import 'package:yamt/features/inventory/application/'
    'inventory_manual_add_product_factory.dart';
import 'package:yamt/features/inventory/data/'
    'off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/'
    'inventory_manual_product_save_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'manual_product_photo_controller.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'manual_product_photo_state.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'manual_product_search_models.dart'
    as manual_product_models;
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_quick_eat_config.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'manual_product_search_page_route.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'manual_product_search_page_types.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'manual_product_search_route_args.dart';
import 'package:yamt/l10n/app_localizations.dart';

const _productSearchHubDraftItemId = Uuid();

/// The photos of a product form, kept for the form that opens again when the
/// page of its food is closed (K55).
class ProductSearchHubFormPhotos {
  ManualProductPhotoState? _photos;

  // The picture of the food the photos gave. A food that got another one
  // since, through "Bearbeiten", does not show the old photos again.
  String? _imageUrl;
}

/// Builds the base draft item used by the product search hub editor.
InventoryItem buildProductSearchHubDraftItem({
  required AppLocalizations l10n,
  InventoryItem? sourceItem,
}) {
  if (sourceItem != null) {
    return sourceItem;
  }
  return buildInventoryManualAddDraftItem(
    id: _productSearchHubDraftItemId.v4(),
    now: DateTime.now(),
    storeName: l10n.inventoryManualAddStoreName,
    scannedBarcode: '',
    name: '',
  );
}

/// Opens the existing manual product editor for a selected search product.
Future<InventoryReceiptManualProductResult?>
openProductSearchHubSelectedProductEditor({
  required BuildContext context,
  required InventoryItem draftItem,
  required OffProductSearchResult product,
  required ProductSearchHubRouteArgs args,
  String? initialInfoMessage,
  ProductSearchHubFormPhotos? photos,
}) {
  return _openProductSearchHubEditor(
    context: context,
    draftItem: args.replacesProduct ? _withoutOldProduct(draftItem) : draftItem,
    args: args,
    selectedProduct: product,
    initialInfoMessage: initialInfoMessage,
    photos: photos,
  );
}

// The Vorrat [item] whose product a picked hit or recent food replaces
// ("Produkt wechseln", K66), without what belongs to the old product: the form
// takes all of that from the pick, and stays empty where the pick does not
// know it. The unit and the stock stay.
InventoryItem _withoutOldProduct(InventoryItem item) => item.copyWith(
  nutrition: null,
  barcode: null,
  imageUrl: null,
  category: null,
  weight: null,
  servingSize: null,
  servingQuantity: null,
  servingQuantityUnit: null,
  // Else the catalog files the new product under the old one's.
  foodFingerprint: null,
);

/// Opens the existing manual product editor for a recent inventory item.
Future<InventoryReceiptManualProductResult?>
openProductSearchHubRecentItemEditor({
  required BuildContext context,
  required InventoryItem draftItem,
  required InventoryItem recentItem,
  required ProductSearchHubRouteArgs args,
  String? initialInfoMessage,
  ProductSearchHubFormPhotos? photos,
}) {
  return _openProductSearchHubEditor(
    context: context,
    draftItem: args.replacesProduct ? _withoutOldProduct(draftItem) : draftItem,
    args: args,
    initialRecentItem: recentItem,
    initialInfoMessage: initialInfoMessage,
    photos: photos,
  );
}

/// Opens the existing manual product editor for a new custom item. With
/// [isReopened], the form that comes back after its food's page was closed,
/// closing it asks first (K55).
Future<InventoryReceiptManualProductResult?>
openProductSearchHubCustomProductEditor({
  required BuildContext context,
  required InventoryItem draftItem,
  required ProductSearchHubRouteArgs args,
  String? scannedBarcode,
  String? initialInfoMessage,
  ProductSearchHubFormPhotos? photos,
  bool isReopened = false,
  bool markedNoBarcode = false,
}) {
  return _openProductSearchHubEditor(
    context: context,
    draftItem: draftItem.copyWith(barcode: scannedBarcode ?? draftItem.barcode),
    args: args,
    initialInfoMessage: initialInfoMessage,
    photos: photos,
    isReopened: isReopened,
    markedNoBarcode: markedNoBarcode,
  );
}

Future<InventoryReceiptManualProductResult?> _openProductSearchHubEditor({
  required BuildContext context,
  required InventoryItem draftItem,
  required ProductSearchHubRouteArgs args,
  OffProductSearchResult? selectedProduct,
  InventoryItem? initialRecentItem,
  String? initialInfoMessage,
  bool isEdit = false,
  ProductSearchHubFormPhotos? photos,
  bool isReopened = false,
  bool markedNoBarcode = false,
}) async {
  final config = manual_product_models.InventoryReceiptManualProductConfig(
    item: draftItem,
    selectedProduct: selectedProduct,
    isEdit: isEdit,
    replacesPlainFood: args.replacesPlainFood,
    markedNoBarcode: markedNoBarcode,
  );
  final container = ProviderScope.containerOf(context, listen: false);
  final provider = manualProductPhotoControllerProvider(config);
  // Listening before the page does keeps the photos past its close.
  final taken = container.listen(provider, (_, _) {});
  if (photos?._photos case final kept?
      when photos?._imageUrl == draftItem.imageUrl) {
    container.read(provider.notifier).restore(kept);
  }
  try {
    final result =
        await pushManualProductSearchPage<InventoryReceiptManualProductResult>(
          context: context,
          args: ManualProductSearchRouteArgs.editor(
            config: config,
            showEatImmediatelyOption: args.isDiary,
            initialAction: args.initialManualProductAction,
            showActionSelector: false,
            quickEatConfig: productSearchHubQuickEatConfig(args),
            initialRecentItem: initialRecentItem,
            initialInfoMessage: initialInfoMessage,
            isEdit: isEdit,
            isReopened: isReopened,
          ),
        );
    if (result != null && photos != null) {
      photos
        .._photos = taken.read()
        .._imageUrl = result.item.imageUrl;
    }
    // "Erstellen" shares a product with a barcode at once in Essen and Vorrat,
    // which save it themselves. Elsewhere the hub only returns it, and the
    // caller's save shares it.
    if (result != null && !isEdit && args.offersPlus) {
      shareCreatedManualProduct(container: container, result: result);
    }
    return result;
  } finally {
    taken.close();
  }
}

/// Shows a page for a picked food until the user leaves it with a step that
/// is no edit. [show] opens the page for the current food; a step for which
/// [isEdit] is true opens the editor, and the page shows again with the
/// edited food. An edit keeps the user's own copy; the catalog product
/// stays. The editor saves with "Änderungen speichern"; "Fertig" leaves the
/// food as it is.
///
/// Returns the last version of the food with the final step, which is null
/// when the user closed the page or the hub went away.
Future<({InventoryReceiptManualProductResult result, S? step})>
showProductSearchHubPickPage<S extends Object>({
  required BuildContext context,
  required ProductSearchHubRouteArgs args,
  required InventoryReceiptManualProductResult result,
  required Future<S?> Function(InventoryReceiptManualProductResult current)
  show,
  required bool Function(S step) isEdit,
}) async {
  var current = result;
  while (true) {
    final step = await show(current);
    if (!context.mounted || step == null || !isEdit(step)) {
      return (result: current, step: context.mounted ? step : null);
    }
    final edited = await _openProductSearchHubEditor(
      context: context,
      draftItem: current.item,
      args: args,
      isEdit: true,
    );
    if (!context.mounted) {
      return (result: current, step: null);
    }
    if (edited != null) {
      current = edited;
    }
  }
}
