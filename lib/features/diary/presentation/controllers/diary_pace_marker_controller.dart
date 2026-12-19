import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/preferences/preference_key.dart';

part 'diary_pace_marker_controller.g.dart';

// The marker is on unless the user turned it off. It moved from the key
// 'diary_pace_marker_v1' (off unless stored) to this key in 3.12.0, so every
// phone starts with the marker on once, whatever v1 held; v1 is no longer
// read and needs no removal code.
const _paceMarker = FlagPreference.intSwitch(
  'diary_pace_marker_v2',
  whenMissing: true,
);

/// Whether today's kcal line marks where the day should be by now, and the
/// meal times have their kcal targets, saved on the device. On until the user
/// turns it off in the budget card's menu.
@riverpod
class DiaryPaceMarkerController extends _$DiaryPaceMarkerController {
  @override
  bool build() => _paceMarker.isOnSync(ref.watch(appPreferencesProvider));

  /// Shows the marker when [visible] is true, hides it otherwise, and saves
  /// the choice.
  Future<void> show({required bool visible}) async {
    state = visible;
    await _paceMarker.set(ref.read(appPreferencesProvider), on: visible);
  }
}
