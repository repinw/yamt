import 'dart:developer' show log;

import 'package:flutter/foundation.dart' show debugPrint;

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/device/document_scanner.dart';
import 'package:yamt/features/product_nutrition/data/'
    'nutrition_label_ocr_repository.dart';
import 'package:yamt/features/product_nutrition/domain/'
    'nutrition_label_ocr_models.dart';
import 'package:yamt/features/product_search_hub/data/'
    'product_photo_repository.dart';
import 'package:yamt/features/product_search_hub/domain/product_photo.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'product_search_hub_exceptions.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'manual_product_photo_state.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'manual_product_search_controller.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'manual_product_search_models.dart';

part 'manual_product_photo_controller.g.dart';

const _logName = 'ManualProductPhotoController';

/// Takes the package photos of the product editor, reads them into the
/// product, and stores them when the product is saved.
///
/// The barcode scanner looks at every photo first. Only when it finds no
/// barcode does the barcode the AI read on the front count.
@riverpod
class ManualProductPhotoController extends _$ManualProductPhotoController {
  @override
  ManualProductPhotoState build(InventoryReceiptManualProductConfig config) {
    return const ManualProductPhotoState();
  }

  InventoryReceiptManualProductController get _product => ref.read(
    inventoryReceiptManualProductControllerProvider(config).notifier,
  );

  /// Takes a photo of the package front and fills name, brand, package
  /// size, and barcode from it.
  Future<ManualProductPhotoOutcome> takeFrontPhoto() async {
    // The other photo may still be read; only this one waits.
    if (state.isReadingFront || state.isSaving) {
      return ManualProductPhotoOutcome.canceled;
    }
    final repository = ref.read(productPhotoRepositoryProvider);
    final taken = await _takePhoto(repository);
    final photo = taken.photo;
    if (photo != null && !ref.mounted) {
      // Release builds drop developer.log; debugPrint still reaches logcat.
      debugPrint(
        '[$_logName] The front photo came after the controller was gone.',
      );
      return ManualProductPhotoOutcome.photoLost;
    }
    if (photo == null || !ref.mounted) {
      return taken.outcome ?? ManualProductPhotoOutcome.canceled;
    }
    state = state.copyWith(
      front: photo,
      isReadingFront: true,
      hasReadFront: false,
      frontShowsNoPackage: false,
    );
    try {
      await _applyScannedBarcode(repository, photo);
      final details = await repository.loadFrontDetails(photo);
      if (!ref.mounted) return ManualProductPhotoOutcome.canceled;
      _product.applyFrontDetails(details);
      state = state.copyWith(hasReadFront: true, frontDetails: details);
      return ManualProductPhotoOutcome.read;
    } on ProductFrontNotProductException {
      if (ref.mounted) state = state.copyWith(frontShowsNoPackage: true);
      return ManualProductPhotoOutcome.notProduct;
    } on ProductFrontUnreadableException {
      return ManualProductPhotoOutcome.retakePhoto;
    } on Object catch (error, stackTrace) {
      debugPrint('[$_logName] Reading the package front failed: $error');
      log(
        'Reading the package front failed.',
        name: _logName,
        error: error,
        stackTrace: stackTrace,
      );
      return ManualProductPhotoOutcome.failed;
    } finally {
      if (ref.mounted) state = state.copyWith(isReadingFront: false);
    }
  }

  /// Takes a photo of the nutrition table and fills the values from it.
  Future<ManualProductPhotoOutcome> takeNutritionTablePhoto() async {
    if (state.isReadingNutritionTable || state.isSaving) {
      return ManualProductPhotoOutcome.canceled;
    }
    final repository = ref.read(productPhotoRepositoryProvider);
    final taken = await _takePhoto(repository);
    final photo = taken.photo;
    if (photo != null && !ref.mounted) {
      debugPrint(
        '[$_logName] The nutrition table photo came after the controller '
        'was gone.',
      );
      return ManualProductPhotoOutcome.photoLost;
    }
    if (photo == null || !ref.mounted) {
      return taken.outcome ?? ManualProductPhotoOutcome.canceled;
    }
    state = state.copyWith(
      nutritionTable: photo,
      isReadingNutritionTable: true,
      hasReadNutritionTable: false,
    );
    try {
      await _applyScannedBarcode(repository, photo);
      final result = await ref
          .read(nutritionLabelOcrRepositoryProvider)
          .readNutritionLabel(
            imageBytes: photo.bytes,
            mimeType: photo.mimeType,
            barcode: ref
                .read(inventoryReceiptManualProductControllerProvider(config))
                .barcode,
          );
      if (!ref.mounted) return ManualProductPhotoOutcome.canceled;
      final draft = result.draft;
      if (result.status == NutritionLabelOcrStatus.succeeded && draft != null) {
        _product.applyNutritionLabelDraft(draft);
        state = state.copyWith(
          hasReadNutritionTable: true,
          // The seven EU values always come with a read label.
          nutritionValueCount:
              7 +
              [
                draft.per100PolyunsaturatedFat,
                draft.per100Fiber,
              ].nonNulls.length,
        );
        return ManualProductPhotoOutcome.read;
      }
      return switch (result.errorCode) {
        NutritionLabelOcrErrorCodes.appCheckThrottled =>
          ManualProductPhotoOutcome.appCheckThrottled,
        NutritionLabelOcrErrorCodes.retakePhoto =>
          ManualProductPhotoOutcome.retakePhoto,
        _ => ManualProductPhotoOutcome.failed,
      };
    } finally {
      if (ref.mounted) state = state.copyWith(isReadingNutritionTable: false);
    }
  }

  /// Starts storing the photos as shared product images. Returns null
  /// without a photo.
  ///
  /// A front photo that shows no package is stored as the user's private
  /// food photo instead (#658); the nutrition table photo is shared as
  /// usual, and the product itself still goes into the catalog. The save
  /// does not wait for [ProductPhotoUpload.done]. Throws when the upload
  /// cannot start.
  Future<ProductPhotoUpload?> savePhotos({
    required String barcode,
    required String name,
  }) async {
    if (!state.hasPhoto) return null;
    final front = state.front;
    state = state.copyWith(isSaving: true);
    try {
      final repository = ref.read(productPhotoRepositoryProvider);
      if (state.frontShowsNoPackage && front != null) {
        final private = await repository.savePrivateFrontPhoto(front);
        final table = state.nutritionTable;
        if (table == null) return private;
        final shared = await repository.saveProductPhotos(
          front: null,
          nutritionTable: table,
          barcode: barcode,
          name: name,
        );
        return ProductPhotoUpload(
          frontAddress: private.frontAddress,
          done: Future.wait([private.done, shared.done]).then((_) {}),
        );
      }
      return await repository.saveProductPhotos(
        front: front,
        nutritionTable: state.nutritionTable,
        barcode: barcode,
        name: name,
      );
    } finally {
      if (ref.mounted) state = state.copyWith(isSaving: false);
    }
  }

  /// Takes a photo, or tells why there is none.
  Future<({ProductPhoto? photo, ManualProductPhotoOutcome? outcome})>
  _takePhoto(ProductPhotoRepository repository) async {
    try {
      final photo = await repository.loadCameraPhoto();
      return (
        photo: photo,
        outcome: photo == null ? ManualProductPhotoOutcome.canceled : null,
      );
    } on ProductPhotoCameraUnsupportedException {
      return (
        photo: null,
        outcome: ManualProductPhotoOutcome.cameraUnsupported,
      );
    } on DocumentScanLostException {
      debugPrint('[$_logName] The scanner gave no answer.');
      return (photo: null, outcome: ManualProductPhotoOutcome.photoLost);
    } on Object catch (error, stackTrace) {
      debugPrint('[$_logName] Taking a package photo failed: $error');
      log(
        'Taking a package photo failed.',
        name: _logName,
        error: error,
        stackTrace: stackTrace,
      );
      return (photo: null, outcome: ManualProductPhotoOutcome.cameraFailed);
    }
  }

  /// Hands a barcode the scanner finds on [photo] to the product. A photo
  /// without a readable barcode is normal, so a scanner failure only logs.
  Future<void> _applyScannedBarcode(
    ProductPhotoRepository repository,
    ProductPhoto photo,
  ) async {
    try {
      final barcode = await repository.loadBarcode(photo);
      if (barcode != null && ref.mounted) _product.applyPhotoBarcode(barcode);
    } on Object catch (error, stackTrace) {
      log(
        'The barcode scanner could not read the photo.',
        name: _logName,
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}
