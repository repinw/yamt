import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_favorites.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_recently_used.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_running_out.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_suggestion.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_page_view.dart';

part 'shopping_tray_lists.g.dart';

/// The three lists of the tray: "Zuletzt verwendet", "Favoriten" and "Geht
/// aus".
typedef ShoppingTrayLists = ({
  List<ShoppingRecentTile> recent,
  List<ShoppingFavorite> favorites,
  List<ShoppingSuggestion> runningOut,
});

/// The suggestions that count: none after they failed, and the last ones
/// while they load again.
ShoppingSuggestionList shoppingSuggestionsOf(
  AsyncValue<List<ShoppingSuggestion>> suggestions,
) => ShoppingSuggestionList(
  suggestions.hasError ? const [] : suggestions.value ?? const [],
);

/// What the tray shows of the view picked, with [suggestions] of the plans
/// and the stock.
@riverpod
ShoppingTrayLists shoppingTrayLists(
  Ref ref,
  ShoppingSuggestionList suggestions,
) {
  final entries = ref.watch(shoppingViewEntriesProvider).value ?? const [];
  final now = ref.watch(clockProvider)();
  return (
    recent: shoppingRecentlyUsed(entries, suggestions.items),
    favorites: shoppingFavorites(entries),
    runningOut: shoppingRunningOut(entries, suggestions.items, today: now),
  );
}
