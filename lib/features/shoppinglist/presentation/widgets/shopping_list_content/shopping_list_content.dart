import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/widgets/app_state_views.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_scope.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_stock_images.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_suggestion.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_list_controller.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_list_ticks_controller.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_list_view.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_private_list_status.dart';
import 'package:yamt/features/shoppinglist/presentation/shopping_list_entry_flow.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shelf/shopping_list_shelf_grid.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_empty_message.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_cart_section.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_entry_sheet.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_progress_header.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_offer_sheet.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_suggestion_tab.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_tabs.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_tile_actions.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The switch between the lists, the progress head, and the picked tab: the
/// list as tiles with the cart under them, the suggestions, or the
/// favorites. Only the tiles in view are built.
class ShoppingListContent extends ConsumerWidget {
  /// The shopping list content.
  const new({
    required this.view,
    required this.tab,
    required this.suggestions,
    required this.listTabKey,
    required this.stockImages,
    this.favoritesTabKey,
    this.suggestionsError,
    this.scopeBar,
    super.key,
  });

  /// The list as it shows.
  final ShoppingListView view;

  /// The tab that is picked.
  final ShoppingTab tab;

  /// The products a later feature suggests.
  final AsyncValue<List<ShoppingSuggestion>> suggestions;

  /// The current image of each Vorrat item by its id, shown on the tiles of
  /// the entries tied to one and in their details sheet.
  final ValueListenable<Map<String, String>> stockImages;

  /// What shows in the tab "Vorschläge" when [suggestions] failed to load.
  final Widget? suggestionsError;

  /// The tab "Liste", into which a tapped suggestion or favorite flies.
  final GlobalKey listTabKey;

  /// The tab "Favoriten", into which a tile flies that became a favorite.
  final GlobalKey? favoritesTabKey;

  /// Optional slot at the top, for the switch between the lists.
  final Widget? scopeBar;

  void _toggle(BuildContext context, WidgetRef ref, ShoppingListItem item) =>
      unawaited(
        ref
            .read(shoppingListTicksControllerProvider.notifier)
            .toggle(
              item,
              save: ({required done}) => ShoppingListEntryFlow.run(
                context,
                ref,
                (controller) => controller.setDone(item.id, done: done),
              ),
            ),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sections = view.sections;
    final l10n = AppLocalizations.of(context)!;
    // Keyed by their child, so a section that comes or goes above keeps
    // the state of the ones below.
    Widget box(Widget child) =>
        SliverToBoxAdapter(key: child.key, child: child);
    const gap = SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md));
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xxl,
            AppSpacing.xs,
            AppSpacing.xxl,
            AppSpacing.xxxl,
          ),
          sliver: SliverMainAxisGroup(
            slivers: [
              if (scopeBar case final bar?) ...[box(bar), gap],
              if (view.scope != ShoppingListScope.household &&
                  ref.watch(shoppingPrivateListFailedProvider)) ...[
                box(
                  AppErrorRetryView(
                    message: l10n.shoppingPrivateListLoadFailed,
                    retryLabel: l10n.shoppingListRetryAction,
                    retryButtonKey: ShoppingListPageKeys.privateRetryButton,
                    onRetry: () => unawaited(
                      ref
                          .read(shoppingListControllerProvider.notifier)
                          .refresh(),
                    ),
                  ),
                ),
                gap,
              ],
              if (sections.entryCount > 0) ...[
                box(
                  ShoppingListProgressHeader(
                    doneCount: sections.doneCount,
                    entryCount: sections.entryCount,
                  ),
                ),
                gap,
              ],
              ..._tab(context, ref, l10n),
              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _tab(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) {
    final sections = view.sections;
    final markPrivate =
        view.scope == ShoppingListScope.both && scopeBar != null;
    switch (tab) {
      case ShoppingTab.list:
        return [
          if (sections.entryCount == 0)
            SliverToBoxAdapter(
              child: ShoppingEmptyMessage(
                message: l10n.shoppingListEmptyState,
                icon: Icons.shopping_bag_rounded,
              ),
            )
          else if (sections.tileGroups.isEmpty)
            SliverToBoxAdapter(
              child: ShoppingEmptyMessage(message: l10n.shoppingListAllInCart),
            )
          else
            ValueListenableBuilder(
              valueListenable: stockImages,
              builder: (_, images, _) => ShoppingListShelfGrid(
                groups: sections.tileGroups,
                actions: ShoppingTileActions(
                  markPrivate: markPrivate,
                  imageOf: (item) => shoppingItemImage(item, images),
                  onTap: (item) => _toggle(context, ref, item),
                  onLongPress: (item) => unawaited(
                    showShoppingListEntrySheet(
                      context,
                      item.id,
                      stockImages: stockImages,
                    ),
                  ),
                  favoritesTab: favoritesTabKey,
                  onDetails: (item) => showShoppingListEntrySheet(
                    context,
                    item.id,
                    stockImages: stockImages,
                  ),
                ),
              ),
            ),
          if (sections.cart.isNotEmpty) ...[
            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xs)),
            SliverToBoxAdapter(
              child: ShoppingListCartSection(
                items: sections.cart,
                onPutBack: (item) => _toggle(context, ref, item),
              ),
            ),
          ],
        ];
      case ShoppingTab.suggestions:
        return [
          ShoppingSuggestionTab(
            suggestions: suggestions,
            error: suggestionsError,
            flyTo: listTabKey,
          ),
        ];
      case ShoppingTab.favorites:
        return [
          if (sections.favoriteGroups.isEmpty)
            SliverToBoxAdapter(
              child: ShoppingEmptyMessage(
                message: l10n.shoppingFavoritesAllListed,
              ),
            )
          else
            ShoppingListShelfGrid(
              groups: sections.favoriteGroups,
              actions: ShoppingTileActions(
                markPrivate: markPrivate,
                flyTo: listTabKey,
                onTap: (item) => ShoppingListEntryFlow.run(
                  context,
                  ref,
                  (controller) => controller.addSavedItem(item.id),
                ),
                onLongPress: (item) => unawaited(
                  showShoppingOfferSheet(
                    context,
                    item: item,
                    isStored: true,
                    placement: sections.favoriteGroups
                        .expand((group) => group.tiles)
                        .firstWhere((tile) => tile.item.id == item.id)
                        .placement,
                  ),
                ),
              ),
            ),
        ];
    }
  }
}
