import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_shopping_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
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

/// The tabs in the foot of the page, each with its count: a soft pill with
/// the active tab raised in it. Every label shows whole: a tab that needs
/// more than its share takes more room from the others, and a label that
/// still does not fit shrinks instead of being cut.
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
    final theme = Theme.of(context);
    final style = theme.textTheme.labelLarge?.copyWith(
      fontSize: AppShopping.tabLabelSize,
      color: theme.colorScheme.onSurface,
    );
    final labels = {
      ShoppingTab.list: l10n.shoppingTabList(counts[ShoppingTab.list] ?? 0),
      ShoppingTab.suggestions: l10n.shoppingTabSuggestions(
        counts[ShoppingTab.suggestions] ?? 0,
      ),
      ShoppingTab.favorites: l10n.shoppingTabFavorites(
        counts[ShoppingTab.favorites] ?? 0,
      ),
    };
    final scaler = MediaQuery.textScalerOf(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppShopping.tabsInset),
        child: LayoutBuilder(
          builder: (context, room) {
            final widths = {
              for (final MapEntry(:key, :value) in labels.entries)
                key: _labelWidth(context, value, style, scaler),
            };
            final share =
                (room.maxWidth - 2 * AppShopping.tabsInset) / labels.length;
            final fits = widths.values.every((width) => width <= share);
            return Row(
              spacing: AppShopping.tabsInset,
              children: [
                for (final tab in ShoppingTab.values)
                  Expanded(
                    flex: fits ? 1 : widths[tab]!.ceil(),
                    child: _Tab(
                      key: switch (tab) {
                        ShoppingTab.list => ShoppingListPageKeys.listTab,
                        ShoppingTab.suggestions =>
                          ShoppingListPageKeys.suggestionsTab,
                        ShoppingTab.favorites =>
                          ShoppingListPageKeys.favoritesTab,
                      },
                      label: labels[tab]!,
                      labelKey: switch (tab) {
                        ShoppingTab.list => listTabKey,
                        ShoppingTab.favorites => favoritesTabKey,
                        ShoppingTab.suggestions => null,
                      },
                      style: style,
                      isSelected: tab == selected,
                      onTap: () => onSelected(tab),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// The width a tab needs for [label], with its padding.
double _labelWidth(
  BuildContext context,
  String label,
  TextStyle? style,
  TextScaler scaler,
) {
  final painter = TextPainter(
    text: TextSpan(text: label, style: style),
    textDirection: Directionality.of(context),
    textScaler: scaler,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width + 2 * AppSpacing.xxs;
}

class _Tab extends StatelessWidget {
  const new({
    required this.label,
    required this.labelKey,
    required this.style,
    required this.isSelected,
    required this.onTap,
    super.key,
  });

  final String label;
  final GlobalKey? labelKey;
  final TextStyle? style;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(AppShopping.tabRadius);
    return Semantics(
      button: true,
      selected: isSelected,
      inMutuallyExclusiveGroup: true,
      // The tap target is the whole row of the pill; the tab itself shows
      // smaller inside it.
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          height: AppSizes.minTapTarget,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: AppShopping.tabsInset,
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: radius,
                boxShadow: [
                  if (isSelected)
                    BoxShadow(
                      color: colors.shadow.withValues(
                        alpha: AppShopping.tabShadowOpacity,
                      ),
                      blurRadius: AppSpacing.xxs,
                      offset: const Offset(0, 1),
                    ),
                ],
              ),
              child: Material(
                color: isSelected ? colors.surface : Colors.transparent,
                borderRadius: radius,
                clipBehavior: Clip.antiAlias,
                child: AppInkWell(
                  onTap: onTap,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xxs,
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(label, key: labelKey, style: style),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
