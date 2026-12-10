import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/preferences/preference_key.dart';

part 'home_widget_verbose_mode_controller.g.dart';

const _verboseMode = FlagPreference.stringMarker(
  'home_widget_verbose_mode_v1',
  'shown',
);

/// Whether the home-screen widget shows its verbose layout (eaten / target
/// grams next to each macro bar, like the expanded Diary card) instead of
/// the silent one. The choice is saved on the device.
@riverpod
class HomeWidgetVerboseModeController
    extends _$HomeWidgetVerboseModeController {
  @override
  bool build() {
    return _verboseMode.isOnSync(ref.watch(appPreferencesProvider));
  }

  /// Switches between the silent and the verbose widget layout.
  Future<void> toggle() async {
    final verbose = !state;
    state = verbose;
    await _verboseMode.set(ref.read(appPreferencesProvider), on: verbose);
  }
}
