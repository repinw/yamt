import 'dart:async';
import 'dart:developer' show log;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'manual_product_eat_now_nutrition.dart';
import 'package:yamt/features/product_search_hub/domain/manual_product_search_value_utils.dart';
import 'package:yamt/features/product_search_hub/domain/product_photo.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'manual_product_photo_controller.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/manual_product_photo_state.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'manual_product_search_controller.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'manual_product_search_models.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'manual_product_search_state.dart';
import 'package:yamt/features/product_search_hub/presentation/models/manual_product_missing_field.dart';
import 'package:yamt/features/product_search_hub/presentation/photo_upload_queued_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'manual_product_search_page_types.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Checks whether the form can currently be saved.
bool canSaveManualProduct({
  required InventoryReceiptManualProductState state,
  required InventoryReceiptManualProductAction selectedAction,
}) {
  return manualProductMissingFields(
    state: state,
    selectedAction: selectedAction,
  ).isEmpty;
}

/// Inputs the form still needs before it can be saved, in form order. The
/// package size is optional when the product is eaten right away.
List<ManualProductMissingField> manualProductMissingFields({
  required InventoryReceiptManualProductState state,
  required InventoryReceiptManualProductAction selectedAction,
}) {
  bool empty(String text) => parseManualProductDouble(text) == null;
  final needsPackage =
      selectedAction != InventoryReceiptManualProductAction.eatNow;
  return [
    if (normalizeManualProductText(state.nameText) == null)
      ManualProductMissingField.name,
    if (state.selectedWeightUnit == null ||
        (needsPackage && !state.hasPackageWeightInput))
      ManualProductMissingField.packageSize,
    if (!state.hasBarcodeDecision) ManualProductMissingField.barcode,
    if (empty(state.kcalText)) ManualProductMissingField.energy,
    if (empty(state.fatText)) ManualProductMissingField.fat,
    if (empty(state.saturatedFatText)) ManualProductMissingField.saturatedFat,
    if (empty(state.carbsText)) ManualProductMissingField.carbs,
    if (empty(state.sugarText)) ManualProductMissingField.sugar,
    if (empty(state.proteinText)) ManualProductMissingField.protein,
    if (empty(state.saltText)) ManualProductMissingField.salt,
  ];
}

/// Formats localized error message for [error].
String? resolveManualProductErrorText(
  AppLocalizations l10n,
  InventoryReceiptManualProductError? error,
) {
  return switch (error) {
    null => null,
    InventoryReceiptManualProductError.requiredProductOrNutrition =>
      l10n.inventoryReceiptReviewManualDataRequired,
    InventoryReceiptManualProductError.requiredPackageWeight =>
      '${l10n.inventoryManualAddPackageSizeLabel}: '
          '${l10n.caloriesRequiredField}',
  };
}

/// Builds a direct eat result from an [OffProductSearchResult] if possible.
InventoryReceiptManualProductResult? tryBuildDirectEatResultFromSearchResult({
  required OffProductSearchResult product,
  required InventoryReceiptManualProductController controller,
}) {
  const action = InventoryReceiptManualProductAction.eatNow;
  return controller
      .buildDirectSearchResultPayload(product: product, action: action)
      ?.toResult(action);
}

/// Builds a direct eat result from an [InventoryItem] if possible.
InventoryReceiptManualProductResult? tryBuildDirectEatResultFromInventoryItem({
  required InventoryItem item,
  required String? selectedGlobalFoodItemId,
  required String? globalPackageWeight,
}) {
  if (!hasRequiredEatNowNutrition(item.nutrition)) {
    return null;
  }
  return InventoryReceiptManualProductResult(
    item: item,
    action: InventoryReceiptManualProductAction.eatNow,
    selectedGlobalFoodItemId: selectedGlobalFoodItemId,
    requiresGlobalPersistence: false,
    globalPackageWeight: globalPackageWeight,
  );
}

/// Validates, starts storing the package photos, builds payload, and saves
/// the manual product.
///
/// The save does not wait for the photo upload: the product keeps the
/// Storage address of the front photo, which shows from the image cache
/// until it is uploaded. When the upload cannot start, [onPhotosNotSaved]
/// tells the user; when it fails, the photos wait on the device for a later
/// try and [onPhotosQueued] tells the user. Both work after the page closed.
Future<void> executeEditorSave({
  required WidgetRef ref,
  required InventoryReceiptManualProductConfig config,
  required InventoryReceiptManualProductController controller,
  required InventoryReceiptManualProductAction selectedAction,
  required bool Function() isMounted,
  required VoidCallback onPhotosNotSaved,
  required VoidCallback onPhotosQueued,
  required void Function(InventoryReceiptManualProductResult) onClosePage,
}) async {
  final state = ref.read(
    inventoryReceiptManualProductControllerProvider(config),
  );
  final photos = manualProductPhotoControllerProvider(config);
  if (ref.read(photos).isBusy ||
      !canSaveManualProduct(state: state, selectedAction: selectedAction)) {
    return;
  }
  // Validate before the upload starts, so a form that cannot be saved leaves
  // no photos in Storage; Storage rules forbid deleting them afterwards.
  // Today the save gate above already rules this out; this keeps it so if
  // the two rules ever differ.
  if (controller.buildSavePayload(action: selectedAction) == null) {
    return;
  }
  ProductPhotoUpload? upload;
  try {
    upload = await ref
        .read(photos.notifier)
        .savePhotos(barcode: state.barcode, name: state.nameText.trim());
  } on Object catch (error, stackTrace) {
    log(
      'Storing the package photos failed.',
      name: 'ManualProductEditor',
      error: error,
      stackTrace: stackTrace,
    );
    onPhotosNotSaved();
  }
  whenPhotoUploadQueued(upload?.done, onPhotosQueued);
  if (!isMounted()) return;
  // Built again with the photo address, which can change how the product is
  // stored. Null means the form changed while savePhotos started the upload:
  // nothing is saved.
  final payload = controller.buildSavePayload(
    action: selectedAction,
    photoImageUrl: upload?.frontAddress,
  );
  if (payload == null) {
    return;
  }

  onClosePage(
    payload.toResult(
      selectedAction,
      // Read with the payload, as the chip can change while savePhotos runs.
      skipMissingBarcodePrompt: ref
          .read(inventoryReceiptManualProductControllerProvider(config))
          .hasNoBarcode,
    ),
  );
}

/// Takes a photo of the package front. The photo is first of all the
/// product's picture, so what the AI reads from it fills the form silently:
/// a field it cannot read stays empty for the user. Only the camera's own
/// problems are reported, and a photo that did not arrive, even after the
/// page is gone (#764). A photo that comes after the scanner counted as lost
/// is reported like any other.
Future<void> takeEditorFrontPhoto({
  required ManualProductPhotoController photos,
  required BuildContext context,
  required void Function(String message, {AppSnackBarAction? action})
  onShowSnackBar,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context)!;
  void show(ManualProductPhotoOutcome outcome) {
    if (outcome == ManualProductPhotoOutcome.photoLost) {
      _showPhotoLost(messenger, l10n);
      return;
    }
    if (!context.mounted) return;
    switch (outcome) {
      case ManualProductPhotoOutcome.cameraUnsupported:
        onShowSnackBar(l10n.productEditorCameraUnsupported);
      case ManualProductPhotoOutcome.cameraFailed:
        onShowSnackBar(l10n.productEditorCameraFailed);
      case _:
        return;
    }
  }

  show(await photos.takeFrontPhoto(onLatePhoto: show));
}

/// Takes a photo of the nutrition table and reports problems, a photo that
/// did not arrive included, even after the page is gone (#764). A photo that
/// comes after the scanner counted as lost is reported like any other.
Future<void> takeEditorNutritionTablePhoto({
  required ManualProductPhotoController photos,
  required BuildContext context,
  required void Function(String message, {AppSnackBarAction? action})
  onShowSnackBar,
}) async {
  // The retake action of an older snack bar can outlive the page.
  if (!context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context)!;
  void retake() => unawaited(
    takeEditorNutritionTablePhoto(
      photos: photos,
      context: context,
      onShowSnackBar: onShowSnackBar,
    ),
  );
  void show(ManualProductPhotoOutcome outcome) {
    if (outcome == ManualProductPhotoOutcome.photoLost) {
      _showPhotoLost(messenger, l10n);
      return;
    }
    if (!context.mounted) return;
    _showPhotoOutcome(
      outcome,
      l10n: l10n,
      onShowSnackBar: onShowSnackBar,
      retake: retake,
      retakeMessage: l10n.caloriesOcrRetakePhoto,
      failedMessage: l10n.caloriesOcrFailed,
    );
  }

  show(await photos.takeNutritionTablePhoto(onLatePhoto: show));
}

/// The page may be gone, so the app's messenger shows it.
void _showPhotoLost(ScaffoldMessengerState messenger, AppLocalizations l10n) {
  messenger.showAppSnackBar(
    l10n.productEditorPhotoLost,
    tone: AppSnackBarTone.error,
  );
}

void _showPhotoOutcome(
  ManualProductPhotoOutcome outcome, {
  required AppLocalizations l10n,
  required void Function(String message, {AppSnackBarAction? action})
  onShowSnackBar,
  required VoidCallback retake,
  required String retakeMessage,
  required String failedMessage,
}) {
  final retakeAction = (
    label: l10n.caloriesOcrRetakePhotoAction,
    onPressed: retake,
  );
  switch (outcome) {
    case ManualProductPhotoOutcome.read:
    case ManualProductPhotoOutcome.canceled:
    // Only a front photo is checked for a package.
    case ManualProductPhotoOutcome.notProduct:
    // Shown by the caller before this, because the page may be gone.
    case ManualProductPhotoOutcome.photoLost:
      return;
    case ManualProductPhotoOutcome.cameraUnsupported:
      onShowSnackBar(l10n.productEditorCameraUnsupported);
    case ManualProductPhotoOutcome.cameraFailed:
      onShowSnackBar(l10n.productEditorCameraFailed);
    case ManualProductPhotoOutcome.retakePhoto:
      onShowSnackBar(retakeMessage, action: retakeAction);
    case ManualProductPhotoOutcome.appCheckThrottled:
      onShowSnackBar(l10n.caloriesOcrAppCheckThrottled);
    case ManualProductPhotoOutcome.failed:
      onShowSnackBar(failedMessage);
  }
}
