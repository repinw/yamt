import 'package:yamt/core/preferences/app_preferences.dart';

/// A device preference that holds one string, for example an enum name, JSON,
/// or a day key. The caller parses the string.
final class StringPreference {
  /// A string preference stored under [name].
  const new(this.name);

  /// The stored key.
  final String name;

  /// The value from the loaded [preferences], or null.
  String? readSync(AppPreferences preferences) =>
      preferences.getStringSync(name);

  /// The value from persistent storage, or null.
  Future<String?> read(AppPreferences preferences) =>
      preferences.getString(name);

  /// Saves [value]; false when the device did not save it.
  Future<bool> write(AppPreferences preferences, String value) =>
      preferences.setString(name, value);

  /// Removes the value; false when the device did not remove it.
  Future<bool> remove(AppPreferences preferences) => preferences.remove(name);
}

/// A device preference that holds one int.
final class IntPreference {
  /// An int preference stored under [name].
  const new(this.name);

  /// The stored key.
  final String name;

  /// The value from the loaded [preferences], or null.
  int? readSync(AppPreferences preferences) => preferences.getIntSync(name);

  /// Saves [value]; false when the device did not save it.
  Future<bool> write(AppPreferences preferences, int value) =>
      preferences.setInt(name, value);

  /// Removes the value; false when the device did not remove it.
  Future<bool> remove(AppPreferences preferences) => preferences.remove(name);
}

/// A device preference that is on or off. Each named constructor is one way
/// that the flag is stored, so a key states its stored shape where it is
/// declared, and an existing install keeps reading its stored value.
final class FlagPreference {
  /// On is the string `marker`, off removes the value. Anything else,
  /// and no value, reads as off.
  const new stringMarker(this.name, String this._marker)
    : _encoding = _FlagEncoding.stringMarker,
      _whenMissing = false;

  /// On is the int 1, off removes the value. Anything else, and no value,
  /// reads as off.
  const new intMarker(this.name)
    : _encoding = _FlagEncoding.intMarker,
      _marker = null,
      _whenMissing = false;

  /// On is the int 1, off is the int 0. No value reads as `whenMissing`.
  const new intSwitch(this.name, {required this._whenMissing})
    : _encoding = _FlagEncoding.intSwitch,
      _marker = null;

  /// On is the string '1', off is the string '0'. No value reads as
  /// `whenMissing`.
  const new stringSwitch(this.name, {required this._whenMissing})
    : _encoding = _FlagEncoding.stringSwitch,
      _marker = null;

  /// The stored key.
  final String name;

  final _FlagEncoding _encoding;
  final String? _marker;
  final bool _whenMissing;

  /// Whether the flag is on in the loaded [preferences].
  bool isOnSync(AppPreferences preferences) => switch (_encoding) {
    _FlagEncoding.stringMarker => preferences.getStringSync(name) == _marker,
    _FlagEncoding.intMarker => preferences.getIntSync(name) == 1,
    _FlagEncoding.intSwitch => _intSwitchOn(preferences.getIntSync(name)),
    _FlagEncoding.stringSwitch => _stringSwitchOn(
      preferences.getStringSync(name),
    ),
  };

  /// Whether the flag is on in persistent storage.
  Future<bool> isOn(AppPreferences preferences) async => switch (_encoding) {
    _FlagEncoding.stringMarker => await preferences.getString(name) == _marker,
    _FlagEncoding.intMarker => await preferences.getInt(name) == 1,
    _FlagEncoding.intSwitch => _intSwitchOn(await preferences.getInt(name)),
    _FlagEncoding.stringSwitch => _stringSwitchOn(
      await preferences.getString(name),
    ),
  };

  /// Turns the flag [on] or off; false when the device did not save it.
  Future<bool> set(AppPreferences preferences, {required bool on}) =>
      switch (_encoding) {
        _FlagEncoding.stringMarker =>
          on ? preferences.setString(name, _marker!) : preferences.remove(name),
        _FlagEncoding.intMarker =>
          on ? preferences.setInt(name, 1) : preferences.remove(name),
        _FlagEncoding.intSwitch => preferences.setInt(name, on ? 1 : 0),
        _FlagEncoding.stringSwitch => preferences.setString(
          name,
          on ? '1' : '0',
        ),
      };

  bool _intSwitchOn(int? stored) => stored == null ? _whenMissing : stored != 0;

  bool _stringSwitchOn(String? stored) =>
      stored == null ? _whenMissing : stored != '0';
}

/// A device preference that each user has once, stored as
/// `<prefix>:<userId>`, so a second account on the same device does not read
/// the first one's value. [K] is the kind of preference one user holds.
final class PerUserPreference<K> {
  /// Preferences named `<prefix>:<userId>`, made by [_create] from the name.
  const new(this.prefix, this._create);

  /// What every stored name starts with, before the colon.
  final String prefix;

  final K Function(String name) _create;

  /// The preference of [userId]. A [segment] adds a part behind the user, as
  /// in `<prefix>:<userId>:<segment>`.
  K forUser(String userId, {String? segment}) =>
      _create('$prefix:$userId${segment == null ? '' : ':$segment'}');

  /// The preference of [userId], or of `local` while nobody is signed in:
  /// when [userId] is null or blank.
  K forUserOrLocal(String? userId) {
    final trimmed = userId?.trim();
    return forUser(trimmed == null || trimmed.isEmpty ? 'local' : trimmed);
  }

  /// Whether the stored key [name] belongs to this preference, of any user.
  bool owns(String name) => name.startsWith('$prefix:');
}

enum _FlagEncoding { stringMarker, intMarker, intSwitch, stringSwitch }
