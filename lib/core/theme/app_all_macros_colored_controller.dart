import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/preferences/preference_key.dart';

part 'app_all_macros_colored_controller.g.dart';

const _allMacrosColored = FlagPreference.stringMarker(
  'app_all_macros_colored_v1',
  '1',
);

/// Whether every macro shows its color, instead of only the one with the
/// lowest share of its target. One choice for every design, saved on the
/// device; off by default.
@riverpod
class AppAllMacrosColoredController extends _$AppAllMacrosColoredController {
  @override
  bool build() => _allMacrosColored.isOnSync(ref.watch(appPreferencesProvider));

  /// Shows every macro in its color, or only the lowest one.
  Future<void> select({required bool value}) async {
    state = value;
    await _allMacrosColored.set(ref.read(appPreferencesProvider), on: value);
  }
}
