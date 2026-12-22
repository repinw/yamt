import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/constants/app_shopping_constants.dart';
import 'package:yamt/core/widgets/app_state_views.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_scope.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_suggestion.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_trip_summary.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_item_icons_controller.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_list_controller.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_list_order_controller.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_list_scope_controller.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_list_view.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_suggestion_views.dart';
import 'package:yamt/features/shoppinglist/presentation/shopping_import_flow.dart';
import 'package:yamt/features/shoppinglist/presentation/shopping_list_entry_flow.dart';
import 'package:yamt/features/shoppinglist/presentation/shopping_list_finish_page.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_content/shopping_list_content.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_footer.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_scope_bar.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_tabs.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Defines shopping list page.
class ShoppingListPage extends ConsumerStatefulWidget {
  /// The shopping list page.
  const new({
    this.suggestions = const AsyncData([]),
    this.suggestionsError,
    this.stockImages = const {},
    super.key,
  });

  /// Products a later feature suggests. They are the tiles of the tab
  /// "Vorschläge" and hits in the add line.
  final AsyncValue<List<ShoppingSuggestion>> suggestions;

  /// What shows in the tab "Vorschläge" when [suggestions] failed to load,
  /// composed by the feature that owns them.
  final Widget? suggestionsError;

  /// The current image of each Vorrat item by its id, which a later feature
  /// knows. An entry tied to one of them shows its image in place of its
  /// shelf icon; the entry keeps that image for when the item is gone.
  final Map<String, String> stockImages;

  @override
  ConsumerState<ShoppingListPage> createState() => _ShoppingListPageState();
}

class _ShoppingListPageState extends ConsumerState<ShoppingListPage> {
  final GlobalKey<State<StatefulWidget>> _listTabKey = GlobalKey();
  final GlobalKey<State<StatefulWidget>> _favoritesTabKey = GlobalKey();
  ShoppingTab _tab = ShoppingTab.list;
  var _isAdding = false;

  /// The images of [ShoppingListPage.stockImages] for the details sheet,
  /// which stays open while a new map arrives.
  late final ValueNotifier<Map<String, String>> _stockImages = ValueNotifier(
    widget.stockImages,
  );

  @override
  void initState() {
    super.initState();
    unawaited(ref.read(shoppingListControllerProvider.notifier).processDue());
    _keepStockImages();
  }

  @override
  void dispose() {
    _stockImages.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(ShoppingListPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!mapEquals(oldWidget.stockImages, widget.stockImages)) {
      // Not now: a sheet that listens must not rebuild during this build.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _stockImages.value = widget.stockImages;
      });
      _keepStockImages();
    }
  }

  /// Stores the images the tiles show on their entries, so that they keep
  /// the last one when its Vorrat item is gone.
  void _keepStockImages() {
    if (widget.stockImages.isEmpty) return;
    unawaited(
      ref
          .read(shoppingListControllerProvider.notifier)
          .keepStockImages(widget.stockImages),
    );
  }

  void _setAdding({required bool adding}) => setState(() {
    _isAdding = adding;
    // "Artikel hinzufügen" always adds to the list.
    if (adding) _tab = ShoppingTab.list;
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // The entries shown here get their drawn icons.
    ref.watch(shoppingItemIconsControllerProvider);
    final controller = ref.read(shoppingListControllerProvider.notifier);
    final isShared = ref.watch(shoppingListIsSharedProvider);
    final viewAsync = ref.watch(shoppingListViewProvider);
    final trip = viewAsync.value?.trip;
    final scope = ref.watch(shoppingListScopeControllerProvider);
    final suggestions = widget.suggestions.asData?.value ?? const [];
    final suggestionCount = ref
        .watch(
          shoppingVisibleSuggestionsProvider(
            ShoppingSuggestionList(suggestions),
          ),
        )
        .length;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () => _onBackPressed(context),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(l10n.homeShopping),
        actions: [
          // While the add line is open "Import" stands where the sort button
          // stands.
          if (_isAdding)
            TextButton.icon(
              key: ShoppingListPageKeys.importButton,
              onPressed: _import,
              icon: const Icon(Icons.playlist_add_rounded),
              label: Text(l10n.shoppingAddLineImportAction),
            )
          else
            _OrderButton(),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      // The room above the keyboard, which the body already leaves free.
      body: LayoutBuilder(
        builder: (context, room) => Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  IgnorePointer(
                    ignoring: _isAdding,
                    child: AnimatedOpacity(
                      duration: AppDurations.shoppingFooter,
                      opacity: _isAdding ? AppOpacities.shoppingDimmed : 1,
                      child: viewAsync.when(
                        data: (view) => ShoppingListContent(
                          view: view,
                          tab: _tab,
                          suggestions: widget.suggestions,
                          suggestionsError: widget.suggestionsError,
                          stockImages: _stockImages,
                          listTabKey: _listTabKey,
                          favoritesTabKey: _favoritesTabKey,
                          scopeBar: isShared
                              ? ShoppingListScopeBar(counts: view.scopeCounts)
                              : null,
                        ),
                        loading: () => const AppLoadingView(),
                        error: (error, stackTrace) => AppErrorRetryView(
                          onRetry: controller.refresh,
                          message: l10n.shoppingListLoadFailed,
                          retryLabel: l10n.shoppingListRetryAction,
                        ),
                      ),
                    ),
                  ),
                  if (_isAdding)
                    Positioned.fill(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _setAdding(adding: false),
                      ),
                    ),
                ],
              ),
            ),
            ShoppingListFooter(
              tab: _tab,
              counts: {
                ShoppingTab.list: viewAsync.value?.sections.openCount ?? 0,
                ShoppingTab.suggestions: suggestionCount,
                ShoppingTab.favorites:
                    viewAsync.value?.sections.favoriteCount ?? 0,
              },
              listTabKey: _listTabKey,
              favoritesTabKey: _favoritesTabKey,
              onTab: (tab) => setState(() => _tab = tab),
              isAdding: _isAdding,
              onOpenAdd: () => _setAdding(adding: true),
              onCloseAdd: () => _setAdding(adding: false),
              suggestions: suggestions,
              hitsMaxHeight: room.maxHeight * AppShopping.addHitsHeightFraction,
              addLabel: switch (scope) {
                ShoppingListScope.household => l10n.shoppingListAddHousehold,
                ShoppingListScope.private => l10n.shoppingListAddPrivate,
                ShoppingListScope.both => null,
              },
              onFinish: trip == null || trip.cart.isEmpty
                  ? null
                  : () => _finish(trip),
            ),
          ],
        ),
      ),
    );
  }

  void _import() {
    _setAdding(adding: false);
    unawaited(showShoppingListImport(context));
  }

  Future<void> _finish(ShoppingTripSummary trip) async {
    final finish = await showShoppingListFinishPage(context, trip: trip);
    if (finish != true || !mounted) return;
    await ShoppingListEntryFlow.run(
      context,
      ref,
      (controller) => controller.finishTrip(
        shows: ref.read(shoppingListScopeControllerProvider).shows,
      ),
    );
  }

  void _onBackPressed(BuildContext context) {
    final router = GoRouter.of(context);
    if (router.canPop()) {
      context.pop();
      return;
    }
    context.go(AppRoutes.homeInventory);
  }
}

/// Switches the list between "by shelf" and "as added"; shows the order in
/// use.
class _OrderButton extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final order = ref.watch(shoppingListOrderControllerProvider);
    return TextButton.icon(
      key: ShoppingListPageKeys.orderButton,
      onPressed: () => unawaited(
        ref.read(shoppingListOrderControllerProvider.notifier).toggle(),
      ),
      icon: const Icon(Icons.sort_rounded),
      label: Text(
        order == ShoppingListOrder.byShelf
            ? l10n.shoppingListOrderByShelf
            : l10n.shoppingListOrderByName,
      ),
    );
  }
}
