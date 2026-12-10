import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/preferences/preference_key.dart';

const _connectionEnabled = FlagPreference.stringSwitch(
  'ios_health_connection_enabled_v1',
  whenMissing: true,
);

/// Whether Apple Health is connected inside yamt. HealthKit access cannot be
/// revoked by the app, so a disconnect is remembered in [_preferences].
///
/// Off iOS or without preferences the flag always reads as connected and
/// is never written.
class IosHealthConnectionFlag {
  /// Creates the flag; [_isIOS] says whether the app runs on iOS.
  const new(this._preferences, {required this._isIOS});

  final AppPreferences? _preferences;
  final bool _isIOS;

  /// Whether the user has not disconnected Apple Health in yamt.
  Future<bool> isEnabled() async {
    if (!_isIOS || _preferences == null) {
      return true;
    }
    return await _connectionEnabled.isOn(_preferences);
  }

  /// Remembers that Apple Health is connected.
  Future<void> markEnabled() => _write(on: true);

  /// Remembers that the user disconnected Apple Health.
  Future<void> markDisabled() => _write(on: false);

  Future<void> _write({required bool on}) async {
    if (!_isIOS || _preferences == null) {
      return;
    }
    await _connectionEnabled.set(_preferences, on: on);
  }
}
