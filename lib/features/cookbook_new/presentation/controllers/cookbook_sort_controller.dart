import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/preferences/preference_key.dart';
import 'package:yamt/features/cookbook_new/domain/cookbook_recipe_order.dart';

part 'cookbook_sort_controller.g.dart';

const _preference = StringPreference('cookbook_sort_order_v1');

/// The order of the recipes in the Kochbuch, remembered on this phone.
@riverpod
class CookbookSortController extends _$CookbookSortController {
  @override
  CookbookSortOrder build() {
    final stored = _preference.readSync(ref.watch(appPreferencesProvider));
    return CookbookSortOrder.values.asNameMap()[stored] ??
        CookbookSortOrder.lastCooked;
  }

  /// Sorts the recipes by [order] from now on.
  Future<void> choose(CookbookSortOrder order) async {
    state = order;
    await _preference.write(ref.read(appPreferencesProvider), order.name);
  }
}
