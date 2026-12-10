import 'dart:developer' show log;

import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/features/kitchen_utensils/data/'
    'kitchen_utensil_image_store.dart';

const String _keyPrefix = 'kitchen_utensil_image_url:';
const String _logName = 'KitchenUtensilImageUrlMemory';

/// Remembers on this device the download URLs that were resolved for utensil
/// images, so that a photo shown once stays visible without network, also
/// after the app was closed.
///
/// Writes never throw: a URL that is not remembered only costs a network
/// lookup later.
class KitchenUtensilImageUrlMemory {
  /// Creates the memory on top of [_preferences].
  const new(this._preferences);

  final AppPreferences _preferences;

  /// The remembered URL of the stored file at [storagePath], if any.
  Future<String?> recall(String storagePath) {
    return _preferences.getString('$_keyPrefix$storagePath');
  }

  /// Remembers [url] as the download URL of the stored file at [storagePath].
  Future<void> remember(String storagePath, String url) async {
    try {
      await _preferences.setString('$_keyPrefix$storagePath', url);
    } on Object catch (error, stackTrace) {
      _logFailure(error, stackTrace);
    }
  }

  /// Forgets the URL of the stored file at [storagePath].
  Future<void> forget(String storagePath) async {
    try {
      await _preferences.remove('$_keyPrefix$storagePath');
    } on Object catch (error, stackTrace) {
      _logFailure(error, stackTrace);
    }
  }

  /// Forgets the URLs of the photo at [photoStoragePath] and of its
  /// thumbnail.
  Future<void> forgetImage(String photoStoragePath) async {
    await forget(photoStoragePath);
    await forget(kitchenUtensilThumbnailStoragePath(photoStoragePath));
  }

  void _logFailure(Object error, StackTrace stackTrace) {
    log(
      'Failed to update the remembered kitchen utensil image URLs.',
      name: _logName,
      error: error,
      stackTrace: stackTrace,
    );
  }
}
