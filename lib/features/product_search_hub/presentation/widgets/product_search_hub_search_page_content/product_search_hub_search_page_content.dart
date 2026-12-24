import 'dart:developer' show log;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_product_search_constants.dart';
import 'package:yamt/core/device/voice_search_service.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/widgets/text_voice_search_bar/text_voice_search_bar.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_row.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'product_search_collection_controller.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'product_search_hub_recent_items.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'product_search_hub_rows.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_collection_save_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_search_coordinator.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_collection_bar.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_hub_recently_selected_tab/'
    'product_search_hub_recently_selected_tab.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_hub_search_actions/product_search_hub_search_actions.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_hub_search_results/product_search_hub_search_results.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_hub_top_bar.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_list_above_controls.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_row_tile.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_stock_note.dart';
import 'package:yamt/l10n/app_localizations.dart';

const _logName = 'ProductSearchHubSearchPageContent';

/// The search page: the top bar, "Zuletzt" or the hits, the two actions, and
/// the collection bar while foods are collected.
class ProductSearchHubSearchPageContent extends ConsumerWidget {
  /// Creates the page.
  const new({
    required this.args,
    required this.search,
    required this.searchController,
    required this.searchFocusNode,
    required this.voiceSearchService,
    required this.voiceSearchController,
    required this.isOffline,
    required this.onBackPressed,
    required this.onClear,
    required this.onScanPressed,
    required this.onAiPressed,
    required this.onCreateOwnPressed,
    required this.onRowSelected,
    required this.onRowPlus,
    required this.onOpenList,
    required this.onSaveCollection,
    super.key,
  });

  /// Route args.
  final ProductSearchHubRouteArgs args;

  /// The running search.
  final ProductSearchHubSearchCoordinator search;

  /// Search text controller.
  final TextEditingController searchController;

  /// Search field focus node.
  final FocusNode searchFocusNode;

  /// Voice search service.
  final VoiceSearchService voiceSearchService;

  /// Voice search controller.
  final TextVoiceSearchController voiceSearchController;

  /// Whether the device is offline.
  final bool isOffline;

  /// Leaves the search.
  final VoidCallback onBackPressed;

  /// Empties the search field.
  final VoidCallback onClear;

  /// Opens the barcode scan.
  final VoidCallback onScanPressed;

  /// Opens the AI estimate.
  final VoidCallback onAiPressed;

  /// Opens the own entry.
  final VoidCallback onCreateOwnPressed;

  /// Opens the food of a row.
  final ValueChanged<ProductSearchRow> onRowSelected;

  /// Called for the plus of a row.
  final ValueChanged<ProductSearchRow> onRowPlus;

  /// Opens the list of the collected foods.
  final VoidCallback onOpenList;

  /// Saves the collected foods.
  final VoidCallback onSaveCollection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    void logFailure(String message, AsyncValue<Object?> value) {
      if (value case AsyncError(:final error, :final stackTrace)) {
        log(message, name: _logName, error: error, stackTrace: stackTrace);
      }
    }

    ref
      // The rows hold what the Vorrat has.
      ..listen(inventoryItemsProvider, (_, next) {
        logFailure('Failed to load the Vorrat.', next);
        search.refreshRows();
      })
      // Listened to for the whole visit, so "Zuletzt" stands there at once
      // when the field is emptied.
      ..listen(
        productSearchHubRecentItemsProvider(withoutItemId: args.replacedItemId),
        (_, next) => logFailure('Failed to load the recent foods.', next),
      );
    // Only the diary and the Vorrat collect (K28).
    final collection = args.offersPlus
        ? ref.watch(productSearchCollectionControllerProvider)
        : const ProductSearchCollection();
    final vorratFailed = ref.watch(
      inventoryItemsProvider.select((v) => v.hasError && !v.hasValue),
    );
    // "Zuletzt" says itself that it could not be loaded.
    final recentFailed = ref.watch(
      productSearchHubRecentRowsProvider(withoutItemId: args.replacedItemId)
          .select((rows) => rows.hasError),
    );
    // The scaffold takes the keyboard's inset away from its body.
    final isKeyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    // For a later day the bar plans instead (K53).
    final plans = productSearchCollectionPlans(
      collection,
      args,
      ref.watch(clockProvider)(),
    );
    final canSave = plans ? collection.canPlan : collection.canSave;
    final cardRows = search.cardRows;
    final brandRows = search.shownBrandRows;
    final actions = Padding(
      key: const Key('product_search_hub_search_actions_section'),
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: ProductSearchHubSearchActions(
        onAiPressed: onAiPressed,
        onCreateOwnPressed: onCreateOwnPressed,
      ),
    );
    // "Nothing found" shows the actions itself, with or without keyboard.
    final showsNothingFound =
        search.hasSearchQuery &&
        ProductSearchHubSearchResults.showsNothingFound(
          hasRows: cardRows.isNotEmpty || brandRows.isNotEmpty,
          isSearching: search.isSearching,
          hasFailed: search.hasFailed,
          isOffline: isOffline,
        );
    // Large text leaves little room above the keyboard: there the actions end
    // the list (S70) and the bar is one line (S72).
    final isCramped =
        isKeyboardOpen &&
        MediaQuery.textScalerOf(context).scale(1) >
            AppProductSearch.largeTextScale;
    final listEnd = isCramped && !showsNothingFound ? actions : null;
    final actionsAboveBar = !isCramped && !showsNothingFound;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              // Nothing below, so the line above the card has room and no
              // row moves while the cook types (K58).
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.xs,
                AppSpacing.xl,
                0,
              ),
              child: ProductSearchHubTopBar(
                hint: collection.isEmpty
                    ? args.searchHint(l10n)
                    : l10n.productSearchHintMore,
                isCollecting: !collection.isEmpty,
                controller: searchController,
                focusNode: searchFocusNode,
                voiceSearchService: voiceSearchService,
                voiceSearchController: voiceSearchController,
                onChanged: search.handleSearchChanged,
                onClear: onClear,
                onBackPressed: onBackPressed,
                onScanPressed: onScanPressed,
                closes: args.opensAsSheet,
              ),
            ),
            // On the empty start one message is enough (S68).
            if ((vorratFailed || collection.isStockUnread) &&
                (search.hasSearchQuery || !recentFailed))
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                child: ProductSearchStockNote(),
              ),
            Expanded(
              child: ProductSearchListAboveControls(
                list: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xl,
                  ),
                  child: search.hasSearchQuery
                      ? ProductSearchHubSearchResults(
                          cardRows: cardRows,
                          brandRows: brandRows,
                          cardLine: search.cardLine,
                          brandLine: search.brandLine,
                          isSearching: search.isSearching,
                          hasFailed: search.hasFailed,
                          isOffline: isOffline,
                          onRetry: search.retrySearch,
                          nothingFoundActions: actions,
                          footer: listEnd,
                          rowBuilder: (row) => _row(row, collection),
                        )
                      : ProductSearchHubRecentlySelectedTab(
                          withoutItemId: args.replacedItemId,
                          isCollecting: !collection.isEmpty,
                          footer: listEnd,
                          rowBuilder: (row) => _row(row, collection),
                        ),
                ),
                controls: [
                  if (actionsAboveBar)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xl,
                      ),
                      child: actions,
                    ),
                  if (!collection.isEmpty)
                    // 8 pixels between the buttons and the bar (K58).
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        AppSpacing.xl,
                        actionsAboveBar ? 0 : AppSpacing.xs,
                        AppSpacing.xl,
                        AppSpacing.xs,
                      ),
                      child: ProductSearchCollectionBar(
                        foods: collection.foods,
                        latest: collection.latest!,
                        isDiary: args.isDiary,
                        isCompact: isCramped,
                        plans: plans,
                        onOpenList: onOpenList,
                        onSave: canSave ? onSaveCollection : null,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(ProductSearchRow row, ProductSearchCollection collection) =>
      ProductSearchRowTile(
        row: row,
        isDiary: args.isDiary,
        listed: search.typedMacros,
        isCollected: collection.keyOf(row) != null,
        onTap: () => onRowSelected(row),
        // No plus where the cook looks for one food (K28).
        onPlus: args.offersPlus ? () => onRowPlus(row) : null,
      );
}
