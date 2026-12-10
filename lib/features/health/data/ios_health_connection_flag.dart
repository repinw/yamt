import 'package:yamt/core/preferences/app_preferences.dart';

const _iosHealthConnectionEnabledPreferenceKey =
    'ios_health_connection_enabled_v1';
const _iosConnectionEnabledValue = '1';
const _iosConnectionDisabledValue = '0';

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
    final value = await _preferences.getString(
      _iosHealthConnectionEnabledPreferenceKey,
    );
    return value != _iosConnectionDisabledValue;
  }

  /// Remembers that Apple Health is connected.
  Future<void> markEnabled() => _write(_iosConnectionEnabledValue);

  /// Remembers that the user disconnected Apple Health.
  Future<void> markDisabled() => _write(_iosConnectionDisabledValue);

  Future<void> _write(String value) async {
    if (!_isIOS || _preferences == null) {
      return;
    }
    await _preferences.setString(
      _iosHealthConnectionEnabledPreferenceKey,
      value,
    );
  }
}
