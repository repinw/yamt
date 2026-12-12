import 'dart:async' show unawaited;
import 'dart:developer' show log;

import 'package:flutter/foundation.dart' show debugPrint;

import 'package:riverpod_annotation/riverpod_annotation.dart';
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
    'manual_product_photo_taking.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'manual_product_search_controller.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'manual_product_search_models.dart';

part 'manual_product_photo_controller.g.dart';

const _logName = 'ManualProductPhotoController';

typedef _ReadPhoto = Future<ManualProductPhotoOutcome> Function(
  ProductPhotoRepository repository,
  ProductPhoto photo,
);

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
  ///
  /// When the scanner gives no answer, this returns
  /// [ManualProductPhotoOutcome.photoLost]. A photo that still comes later,
  /// because the scanner was only slow, is read like a normal one and its
  /// outcome goes to [onLatePhoto]; after the controller is gone that
  /// outcome is photoLost.
  Future<ManualProductPhotoOutcome> takeFrontPhoto({
    void Function(ManualProductPhotoOutcome outcome)? onLatePhoto,
  }) async {
    // The other photo may still be read; only this one waits.
    if (state.isReadingFront || state.isSaving) {
      return ManualProductPhotoOutcome.canceled;
    }
    return await _takeAndRead(_readFront, onLatePhoto);
  }

  Future<ManualProductPhotoOutcome> _readFront(
    ProductPhotoRepository repository,
    ProductPhoto photo,
  ) async {
    // A photo can arrive after the tap that asked for it, while another
    // read or the save runs: that one carries on, this one is not used.
    if (state.isReadingFront || state.isSaving) {
      return ManualProductPhotoOutcome.photoLost;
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

  /// Takes a photo of the nutrition table and fills the values from it. A
  /// photo that comes late is handled as for [takeFrontPhoto].
  Future<ManualProductPhotoOutcome> takeNutritionTablePhoto({
    void Function(ManualProductPhotoOutcome outcome)? onLatePhoto,
  }) async {
    if (state.isReadingNutritionTable || state.isSaving) {
      return ManualProductPhotoOutcome.canceled;
    }
    return await _takeAndRead(_readNutritionTable, onLatePhoto);
  }

  Future<ManualProductPhotoOutcome> _readNutritionTable(
    ProductPhotoRepository repository,
    ProductPhoto photo,
  ) async {
    if (state.isReadingNutritionTable || state.isSaving) {
      return ManualProductPhotoOutcome.photoLost;
    }
    state = state.copyWith(
      nutritionTable: photo,
      isReadingNutritionTable: true,
      hasReadNutritionTable: false,
    );
    try {
      await _applyScannedBarcode(repository, photo);
      if (!ref.mounted) return ManualProductPhotoOutcome.canceled;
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

  /// Takes a photo and reads it with [read]. A photo that comes after the
  /// scanner counted as lost is read the same way, and its outcome goes to
  /// [onLatePhoto]. Without a mounted controller the photo cannot be shown,
  /// so the outcome is photoLost.
  Future<ManualProductPhotoOutcome> _takeAndRead(
    _ReadPhoto read,
    void Function(ManualProductPhotoOutcome outcome)? onLatePhoto,
  ) async {
    final repository = ref.read(productPhotoRepositoryProvider);
    final taken = await takeProductPhoto(repository);
    final late = taken.latePhoto;
    if (late != null) {
      unawaited(_readLatePhoto(late, repository, read, onLatePhoto));
    }
    final photo = taken.photo;
    if (photo != null && !ref.mounted) {
      // Release builds drop developer.log; debugPrint still reaches logcat.
      debugPrint('[$_logName] A photo came after the controller was gone.');
      return ManualProductPhotoOutcome.photoLost;
    }
    if (photo == null || !ref.mounted) {
      return taken.outcome ?? ManualProductPhotoOutcome.canceled;
    }
    return await read(repository, photo);
  }

  Future<void> _readLatePhoto(
    Future<ProductPhoto?> latePhoto,
    ProductPhotoRepository repository,
    _ReadPhoto read,
    void Function(ManualProductPhotoOutcome outcome)? onLatePhoto,
  ) async {
    final ProductPhoto? photo;
    try {
      photo = await latePhoto;
    } on Object catch (error, stackTrace) {
      log(
        'The late package photo could not be read.',
        name: _logName,
        error: error,
        stackTrace: stackTrace,
      );
      return;
    }
    if (photo == null) return;
    if (!ref.mounted) {
      onLatePhoto?.call(ManualProductPhotoOutcome.photoLost);
      return;
    }
    onLatePhoto?.call(await read(repository, photo));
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
