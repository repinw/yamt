import 'package:yamt/core/preferences/preference_key.dart';

/// Whether a user closed the sheet that explains the diary, on this device.
final diaryIntroSeen = PerUserPreference<FlagPreference>(
  'diary_intro_seen_v1',
  (name) => FlagPreference.stringMarker(name, 'true'),
);
