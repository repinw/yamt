import 'dart:developer' show log;

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:yamt/features/product_search_hub/data/'
    'product_photo_repository.dart';
import 'package:yamt/features/product_search_hub/domain/product_photo.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'product_search_hub_exceptions.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'manual_product_photo_state.dart';

const _logName = 'ManualProductPhotoController';

/// A photo taken, or why there is none. When the scanner gave no answer,
/// `latePhoto` is the photo that may still come.
typedef TakenProductPhoto = ({
  ProductPhoto? photo,
  ManualProductPhotoOutcome? outcome,
  Future<ProductPhoto?>? latePhoto,
});

/// Takes a package photo with [repository], or tells why there is none.
Future<TakenProductPhoto> takeProductPhoto(
  ProductPhotoRepository repository,
) async {
  try {
    final photo = await repository.loadCameraPhoto();
    return (
      photo: photo,
      outcome: photo == null ? ManualProductPhotoOutcome.canceled : null,
      latePhoto: null,
    );
  } on ProductPhotoCameraUnsupportedException {
    return (
      photo: null,
      outcome: ManualProductPhotoOutcome.cameraUnsupported,
      latePhoto: null,
    );
  } on ProductPhotoLostException catch (lost) {
    debugPrint('[$_logName] The scanner gave no answer.');
    return (
      photo: null,
      outcome: ManualProductPhotoOutcome.photoLost,
      latePhoto: lost.latePhoto,
    );
  } on Object catch (error, stackTrace) {
    debugPrint('[$_logName] Taking a package photo failed: $error');
    log(
      'Taking a package photo failed.',
      name: _logName,
      error: error,
      stackTrace: stackTrace,
    );
    return (
      photo: null,
      outcome: ManualProductPhotoOutcome.cameraFailed,
      latePhoto: null,
    );
  }
}
