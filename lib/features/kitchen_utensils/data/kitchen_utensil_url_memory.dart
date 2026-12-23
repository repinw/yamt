import 'dart:developer' show log;

import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/preferences/preference_key.dart';

/// The download URL resolved for a stored file, kept per user on this device.
const _rememberedUrl = PerUserPreference<StringPreference>(
  'kitchen_utensil_image_url',
  StringPreference.new,
);

/// Remembers the download URLs of utensil photos on this device, per user, so
/// that a photo shown once stays visible offline.
class KitchenUtensilUrlMemory {
  /// Creates the memory. Without a user it remembers nothing.
  const new({required this._userId, required this._preferences});

  final String? _userId;
  final AppPreferences _preferences;

  /// The remembered URL of the file at [path], or null.
  Future<String?> recall(String path) async =>
      await _key(path)?.read(_preferences);

  /// Remembers [url] for the file at [path]. Never throws.
  Future<void> remember(String path, String url) =>
      _change(() => _key(path)?.write(_preferences, url));

  /// Forgets the URL of the file at [path]. Never throws.
  Future<void> forget(String path) =>
      _change(() => _key(path)?.remove(_preferences));

  StringPreference? _key(String path) {
    final userId = _userId;
    return userId == null
        ? null
        : _rememberedUrl.forUser(userId, segment: path);
  }

  /// A URL that is not remembered only costs a lookup later.
  Future<void> _change(Future<bool>? Function() change) async {
    try {
      await change();
    } on Object catch (error, stackTrace) {
      log(
        'Failed to update a remembered URL.',
        name: 'KitchenUtensilUrlMemory',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}
