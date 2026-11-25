import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The three tabs of the shopping list.
enum ShoppingTab {
  /// The entries to buy, and the cart.
  list,

  /// Products that the Vorrat or the plans say are missing.
  suggestions,

  /// Saved products that are not on the list.
  favorites,
}

/// The tabs in the foot of the page, each with its count.
class ShoppingTabs extends StatelessWidget {
  /// Creates the tabs.
  const new({
    required this.selected,
    required this.counts,
    required this.onSelected,
    required this.listTabKey,
    this.favoritesTabKey,
    super.key,
  });

  /// The tab that is picked.
  final ShoppingTab selected;

  /// The count each tab shows.
  final Map<ShoppingTab, int> counts;

  /// Called with the tab the user picks.
  final ValueChanged<ShoppingTab> onSelected;

  /// Marks the label of the tab "Liste", for tiles that fly into it.
  final GlobalKey listTabKey;

  /// Marks the label of the tab "Favoriten", for tiles that fly into it.
  final GlobalKey? favoritesTabKey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    String label(ShoppingTab tab) => switch (tab) {
      ShoppingTab.list => l10n.shoppingTabList(counts[tab] ?? 0),
      ShoppingTab.suggestions => l10n.shoppingTabSuggestions(counts[tab] ?? 0),
      ShoppingTab.favorites => l10n.shoppingTabFavorites(counts[tab] ?? 0),
    };
    return SegmentedButton<ShoppingTab>(
      showSelectedIcon: false,
      segments: [
        for (final tab in ShoppingTab.values)
          ButtonSegment(
            value: tab,
            label: KeyedSubtree(
              key: switch (tab) {
                ShoppingTab.list => ShoppingListPageKeys.listTab,
                ShoppingTab.suggestions => ShoppingListPageKeys.suggestionsTab,
                ShoppingTab.favorites => ShoppingListPageKeys.favoritesTab,
              },
              child: Text(
                label(tab),
                key: switch (tab) {
                  ShoppingTab.list => listTabKey,
                  ShoppingTab.favorites => favoritesTabKey,
                  ShoppingTab.suggestions => null,
                },
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
      ],
      selected: {selected},
      onSelectionChanged: (selection) => onSelected(selection.single),
    );
  }
}
