import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/preferences/preference_key.dart';

part 'kochmodus_pick_sort_controller.g.dart';

const _byName = FlagPreference.stringMarker('kochmodus_pick_sort_az_v1', '1');

/// Whether "Alles im Vorrat" of "Welches nimmst du?" stands A–Z instead of
/// "Neu dazu". Saved on the device, apart from the Vorrat page's sorting.
@riverpod
class KochmodusPickSortController extends _$KochmodusPickSortController {
  @override
  bool build() => _byName.isOnSync(ref.watch(appPreferencesProvider));

  /// Sorts A–Z ([byName]) or by what came last.
  Future<void> select({required bool byName}) async {
    state = byName;
    await _byName.set(ref.read(appPreferencesProvider), on: byName);
  }
}
