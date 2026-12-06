import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_shopping_constants.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_suggestion.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_add_line.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_tabs.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The foot of the list page: the tabs, and under them the button that grows
/// into the add line, with "Fertig" beside it while something is in the
/// cart. While the line is open the tabs are gone.
class ShoppingListFooter extends StatelessWidget {
  /// Creates the foot.
  const new({
    required this.tab,
    required this.counts,
    required this.listTabKey,
    required this.onTab,
    required this.isAdding,
    required this.onOpenAdd,
    required this.onCloseAdd,
    required this.suggestions,
    required this.hitsMaxHeight,
    required this.onFinish,
    this.addLabel,
    this.favoritesTabKey,
    super.key,
  });

  /// The tab that is picked.
  final ShoppingTab tab;

  /// The count each tab shows.
  final Map<ShoppingTab, int> counts;

  /// Marks the label of the tab "Liste".
  final GlobalKey listTabKey;

  /// Called with the tab the user picks.
  final ValueChanged<ShoppingTab> onTab;

  /// Whether the add line is open.
  final bool isAdding;

  /// Opens the add line.
  final VoidCallback onOpenAdd;

  /// Closes the add line.
  final VoidCallback onCloseAdd;

  /// Products a later feature suggests, offered as hits in the line.
  final List<ShoppingSuggestion> suggestions;

  /// Most height the hits of the open line take.
  final double hitsMaxHeight;

  /// Finishes the trip; null while nothing is in the cart.
  final VoidCallback? onFinish;

  /// Marks the label of the tab "Favoriten".
  final GlobalKey? favoritesTabKey;

  /// The label of the add button, which says where an entry goes; the plain
  /// add label when null.
  final String? addLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final stacked =
        MediaQuery.textScalerOf(context).scale(1) >=
        AppShopping.addSideLargeTextScale;
    final finish = onFinish == null
        ? null
        : FilledButton(
            key: ShoppingListPageKeys.finishButton,
            onPressed: onFinish,
            child: Text(l10n.shoppingListFinishAction),
          );
    // At large text "Fertig" stands above the line, in its full width.
    final finishAbove = finish == null
        ? null
        : Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: finish,
          );
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(
        AppSpacing.xxl,
        AppSpacing.xs,
        AppSpacing.xxl,
        AppSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AnimatedSize(
            duration: AppDurations.shoppingFooter,
            alignment: Alignment.bottomCenter,
            child: isAdding
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                    child: ShoppingTabs(
                      selected: tab,
                      counts: counts,
                      onSelected: onTab,
                      listTabKey: listTabKey,
                      favoritesTabKey: favoritesTabKey,
                    ),
                  ),
          ),
          AnimatedSize(
            duration: AppDurations.shoppingFooter,
            alignment: Alignment.bottomCenter,
            child: isAdding
                ? ShoppingAddLine(
                    suggestions: suggestions,
                    hitsMaxHeight: hitsMaxHeight,
                    onClose: onCloseAdd,
                    side: stacked ? finishAbove : finish,
                    sideAbove: stacked,
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (stacked) ?finishAbove,
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton.tonalIcon(
                              key: ShoppingListPageKeys.addButton,
                              onPressed: onOpenAdd,
                              icon: const Icon(Icons.add_rounded),
                              label: Text(
                                addLabel ?? l10n.shoppingListAddAction,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                          if (!stacked && finish != null) ...[
                            const SizedBox(width: AppSpacing.xs),
                            finish,
                          ],
                        ],
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
