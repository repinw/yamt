import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/preferences/preference_key.dart';

import '../../helpers/memory_app_preferences.dart';

void main() {
  group('StringPreference', () {
    const preference = StringPreference('some_string_v1');

    test('reads nothing before a write, sync and async', () async {
      final preferences = MemoryAppPreferences();

      expect(preference.readSync(preferences), isNull);
      expect(await preference.read(preferences), isNull);
    });

    test('writes the raw value under its name and reads it back', () async {
      final preferences = MemoryAppPreferences();

      expect(await preference.write(preferences, 'dark'), isTrue);

      expect(preferences.getStringSync('some_string_v1'), 'dark');
      expect(preference.readSync(preferences), 'dark');
      expect(await preference.read(preferences), 'dark');
    });

    test('reads a raw value that an install stored', () async {
      final preferences = MemoryAppPreferences(
        initialStrings: {'some_string_v1': '{"a":1}'},
      );

      expect(preference.readSync(preferences), '{"a":1}');
      expect(await preference.read(preferences), '{"a":1}');
    });

    test('remove deletes the stored value', () async {
      final preferences = MemoryAppPreferences(
        initialStrings: {'some_string_v1': 'x'},
      );

      expect(await preference.remove(preferences), isTrue);

      expect(preferences.getStringSync('some_string_v1'), isNull);
      expect(await preferences.keys(), isEmpty);
    });

    test('keeps the value of another name untouched', () async {
      final preferences = MemoryAppPreferences(
        initialStrings: {'other_v1': 'keep'},
      );

      await preference.write(preferences, 'a');
      await preference.remove(preferences);

      expect(preferences.getStringSync('other_v1'), 'keep');
    });
  });

  group('IntPreference', () {
    const preference = IntPreference('some_int_v1');

    test('reads nothing before a write', () async {
      final preferences = MemoryAppPreferences();

      expect(preference.readSync(preferences), isNull);
    });

    test('writes the raw int under its name and reads it back', () async {
      final preferences = MemoryAppPreferences();

      expect(await preference.write(preferences, 8000), isTrue);

      expect(preferences.getIntSync('some_int_v1'), 8000);
      expect(preferences.getStringSync('some_int_v1'), isNull);
      expect(preference.readSync(preferences), 8000);
    });

    test('reads a raw int that an install stored', () async {
      final preferences = MemoryAppPreferences(
        initialInts: {'some_int_v1': 20260615},
      );

      expect(preference.readSync(preferences), 20260615);
    });

    test('remove deletes the stored value', () async {
      final preferences = MemoryAppPreferences(initialInts: {'some_int_v1': 5});

      expect(await preference.remove(preferences), isTrue);

      expect(preferences.getIntSync('some_int_v1'), isNull);
    });
  });

  group('FlagPreference.stringMarker', () {
    const flag = FlagPreference.stringMarker('flag_v1', 'set');

    Future<void> expectOn(
      MemoryAppPreferences preferences, {
      required bool on,
    }) async {
      expect(flag.isOnSync(preferences), on);
      expect(await flag.isOn(preferences), on);
    }

    test('the marker reads as on', () async {
      await expectOn(
        MemoryAppPreferences(initialStrings: {'flag_v1': 'set'}),
        on: true,
      );
    });

    test('a missing value reads as off', () async {
      await expectOn(MemoryAppPreferences(), on: false);
    });

    test('a foreign value reads as off', () async {
      for (final foreign in ['', '1', 'true', 'SET', 'shown']) {
        await expectOn(
          MemoryAppPreferences(initialStrings: {'flag_v1': foreign}),
          on: false,
        );
      }
    });

    test('an int under the name does not count', () async {
      await expectOn(
        MemoryAppPreferences(initialInts: {'flag_v1': 1}),
        on: false,
      );
    });

    test('on stores the marker string, off removes the value', () async {
      final preferences = MemoryAppPreferences();

      expect(await flag.set(preferences, on: true), isTrue);
      expect(preferences.getStringSync('flag_v1'), 'set');
      await expectOn(preferences, on: true);

      expect(await flag.set(preferences, on: false), isTrue);
      expect(preferences.getStringSync('flag_v1'), isNull);
      expect(await preferences.keys(), isEmpty);
      await expectOn(preferences, on: false);
    });

    test('the marker is part of the encoding, per flag', () async {
      const shown = FlagPreference.stringMarker('flag_v1', 'shown');
      final preferences = MemoryAppPreferences();

      await shown.set(preferences, on: true);

      expect(preferences.getStringSync('flag_v1'), 'shown');
      expect(flag.isOnSync(preferences), isFalse);
    });
  });

  group('FlagPreference.intMarker', () {
    const flag = FlagPreference.intMarker('int_flag_v1');

    Future<void> expectOn(
      MemoryAppPreferences preferences, {
      required bool on,
    }) async {
      expect(flag.isOnSync(preferences), on);
      expect(await flag.isOn(preferences), on);
    }

    test('the int 1 reads as on', () async {
      await expectOn(
        MemoryAppPreferences(initialInts: {'int_flag_v1': 1}),
        on: true,
      );
    });

    test('a missing value reads as off', () async {
      await expectOn(MemoryAppPreferences(), on: false);
    });

    test('a foreign int reads as off', () async {
      for (final foreign in [0, 2, -1]) {
        await expectOn(
          MemoryAppPreferences(initialInts: {'int_flag_v1': foreign}),
          on: false,
        );
      }
    });

    test('a string under the name does not count', () async {
      await expectOn(
        MemoryAppPreferences(initialStrings: {'int_flag_v1': '1'}),
        on: false,
      );
    });

    test('on stores the int 1, off removes the value', () async {
      final preferences = MemoryAppPreferences();

      expect(await flag.set(preferences, on: true), isTrue);
      expect(preferences.getIntSync('int_flag_v1'), 1);
      expect(preferences.getStringSync('int_flag_v1'), isNull);
      await expectOn(preferences, on: true);

      expect(await flag.set(preferences, on: false), isTrue);
      expect(preferences.getIntSync('int_flag_v1'), isNull);
      expect(await preferences.keys(), isEmpty);
      await expectOn(preferences, on: false);
    });
  });

  group('FlagPreference.intSwitch', () {
    const defaultOn = FlagPreference.intSwitch('switch_v1', whenMissing: true);
    const defaultOff = FlagPreference.intSwitch(
      'switch_v1',
      whenMissing: false,
    );

    Future<void> expectOn(
      FlagPreference flag,
      MemoryAppPreferences preferences, {
      required bool on,
    }) async {
      expect(flag.isOnSync(preferences), on);
      expect(await flag.isOn(preferences), on);
    }

    test('a missing value reads as the default of the flag', () async {
      await expectOn(defaultOn, MemoryAppPreferences(), on: true);
      await expectOn(defaultOff, MemoryAppPreferences(), on: false);
    });

    test('the int 1 reads as on and 0 as off, whatever the default', () async {
      for (final flag in [defaultOn, defaultOff]) {
        await expectOn(
          flag,
          MemoryAppPreferences(initialInts: {'switch_v1': 1}),
          on: true,
        );
        await expectOn(
          flag,
          MemoryAppPreferences(initialInts: {'switch_v1': 0}),
          on: false,
        );
      }
    });

    test('any other int reads as on', () async {
      await expectOn(
        defaultOff,
        MemoryAppPreferences(initialInts: {'switch_v1': 2}),
        on: true,
      );
    });

    test('a string under the name reads as missing', () async {
      await expectOn(
        defaultOn,
        MemoryAppPreferences(initialStrings: {'switch_v1': '0'}),
        on: true,
      );
    });

    test('stores 1 for on and 0 for off, never removes', () async {
      final preferences = MemoryAppPreferences();

      await defaultOn.set(preferences, on: true);
      expect(preferences.getIntSync('switch_v1'), 1);

      await defaultOn.set(preferences, on: false);
      expect(preferences.getIntSync('switch_v1'), 0);
      expect(preferences.getStringSync('switch_v1'), isNull);
      await expectOn(defaultOn, preferences, on: false);
    });
  });

  group('FlagPreference.stringSwitch', () {
    const defaultOn = FlagPreference.stringSwitch(
      'sswitch_v1',
      whenMissing: true,
    );
    const defaultOff = FlagPreference.stringSwitch(
      'sswitch_v1',
      whenMissing: false,
    );

    Future<void> expectOn(
      FlagPreference flag,
      MemoryAppPreferences preferences, {
      required bool on,
    }) async {
      expect(flag.isOnSync(preferences), on);
      expect(await flag.isOn(preferences), on);
    }

    test('a missing value reads as the default of the flag', () async {
      await expectOn(defaultOn, MemoryAppPreferences(), on: true);
      await expectOn(defaultOff, MemoryAppPreferences(), on: false);
    });

    test('"1" reads as on and "0" as off, whatever the default', () async {
      for (final flag in [defaultOn, defaultOff]) {
        await expectOn(
          flag,
          MemoryAppPreferences(initialStrings: {'sswitch_v1': '1'}),
          on: true,
        );
        await expectOn(
          flag,
          MemoryAppPreferences(initialStrings: {'sswitch_v1': '0'}),
          on: false,
        );
      }
    });

    test('a foreign string reads as on, like the install before', () async {
      await expectOn(
        defaultOff,
        MemoryAppPreferences(initialStrings: {'sswitch_v1': 'yes'}),
        on: true,
      );
    });

    test('an int under the name reads as missing', () async {
      await expectOn(
        defaultOn,
        MemoryAppPreferences(initialInts: {'sswitch_v1': 0}),
        on: true,
      );
    });

    test('stores "1" for on and "0" for off, never removes', () async {
      final preferences = MemoryAppPreferences();

      await defaultOn.set(preferences, on: true);
      expect(preferences.getStringSync('sswitch_v1'), '1');

      await defaultOn.set(preferences, on: false);
      expect(preferences.getStringSync('sswitch_v1'), '0');
      expect(preferences.getIntSync('sswitch_v1'), isNull);
      await expectOn(defaultOn, preferences, on: false);
    });
  });

  group('PerUserPreference', () {
    const perUser = PerUserPreference<StringPreference>(
      'per_user_v1',
      StringPreference.new,
    );

    test('forUser names the preference <prefix>:<uid>', () {
      expect(perUser.forUser('u1').name, 'per_user_v1:u1');
    });

    test('forUser with a segment appends it after the user', () {
      expect(
        perUser.forUser('u1', segment: '2026-06-15').name,
        'per_user_v1:u1:2026-06-15',
      );
    });

    test('forUser keeps the id as it is, no trimming', () {
      expect(perUser.forUser(' u1 ').name, 'per_user_v1: u1 ');
    });

    test('forUserOrLocal uses the user id', () {
      expect(perUser.forUserOrLocal('u1').name, 'per_user_v1:u1');
    });

    test('forUserOrLocal falls back to local for null, empty and blank', () {
      for (final missing in <String?>[null, '', '   ', '\t']) {
        expect(
          perUser.forUserOrLocal(missing).name,
          'per_user_v1:local',
          reason: 'user "$missing"',
        );
      }
    });

    test('forUserOrLocal trims a padded id', () {
      expect(perUser.forUserOrLocal('  u1 ').name, 'per_user_v1:u1');
    });

    test('the made preference stores raw under that name', () async {
      final preferences = MemoryAppPreferences();

      await perUser.forUser('u1').write(preferences, 'v');
      await perUser.forUserOrLocal(null).write(preferences, 'w');

      expect(preferences.getStringSync('per_user_v1:u1'), 'v');
      expect(preferences.getStringSync('per_user_v1:local'), 'w');
      expect(await preferences.keys(), {'per_user_v1:u1', 'per_user_v1:local'});
    });

    test('two users do not read each other', () async {
      final preferences = MemoryAppPreferences(
        initialStrings: {'per_user_v1:u1': 'one'},
      );

      expect(perUser.forUser('u1').readSync(preferences), 'one');
      expect(perUser.forUser('u2').readSync(preferences), isNull);
    });

    test('owns is true for <prefix>: of any user, segment or local', () {
      expect(perUser.owns('per_user_v1:u1'), isTrue);
      expect(perUser.owns('per_user_v1:u1:2026-06-15'), isTrue);
      expect(perUser.owns('per_user_v1:local'), isTrue);
      expect(perUser.owns('per_user_v1:'), isTrue);
    });

    test('owns is false for the bare prefix and for other names', () {
      expect(perUser.owns('per_user_v1'), isFalse);
      expect(perUser.owns('per_user_v10:u1'), isFalse);
      expect(perUser.owns('other_v1:u1'), isFalse);
      expect(perUser.owns('x_per_user_v1:u1'), isFalse);
      expect(perUser.owns(''), isFalse);
    });

    test('a versioned builder does not own the key of another version', () {
      const v7 = PerUserPreference<StringPreference>(
        'diary_day_dashboard_v7',
        StringPreference.new,
      );

      expect(v7.owns('diary_day_dashboard_v7:u1:2026-06-15'), isTrue);
      expect(v7.owns('diary_day_dashboard_v6:x'), isFalse);
      expect(v7.owns('diary_day_dashboard_v5:a:b'), isFalse);
      expect(v7.owns('diary_day_dashboard_v70:a:b'), isFalse);
    });

    test('the kind decides what forUser makes', () async {
      const flags = PerUserPreference<FlagPreference>(
        'user_flag_v1',
        _trueMarker,
      );
      final preferences = MemoryAppPreferences();

      await flags.forUser('u1').set(preferences, on: true);

      expect(preferences.getStringSync('user_flag_v1:u1'), 'true');
      expect(flags.forUser('u1').isOnSync(preferences), isTrue);
      expect(flags.forUser('u2').isOnSync(preferences), isFalse);
    });
  });
}

FlagPreference _trueMarker(String name) =>
    FlagPreference.stringMarker(name, 'true');
