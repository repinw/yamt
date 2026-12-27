import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/preferences/preference_key.dart';

part 'cookbook_row_controller.g.dart';

/// The rows of cards the Kochbuch switches between, in the order of its
/// buttons.
enum CookbookRow {
  /// The recipes cooked last.
  recent,

  /// The favourites.
  favourites,

  /// The Vorlagen.
  templates,
}

const _preference = StringPreference('cookbook_row_v1');

/// The row of cards the Kochbuch shows, remembered on this phone.
@riverpod
class CookbookRowController extends _$CookbookRowController {
  @override
  CookbookRow build() {
    final stored = _preference.readSync(ref.watch(appPreferencesProvider));
    return CookbookRow.values.asNameMap()[stored] ?? CookbookRow.recent;
  }

  /// Shows [row] from now on.
  Future<void> choose(CookbookRow row) async {
    state = row;
    await _preference.write(ref.read(appPreferencesProvider), row.name);
  }
}
