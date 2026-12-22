import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/device/voice_search_service.dart';
import 'package:yamt/core/provider/network_connectivity.dart';
import 'package:yamt/core/widgets/text_voice_search_bar/text_voice_search_bar.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/models/recipe_food_pick.dart';
import 'package:yamt/features/product_search_hub/application/product_search_rows.dart';
import 'package:yamt/features/product_search_hub/application/product_search_service.dart';
import 'package:yamt/features/product_search_hub/presentation/models/product_search_hub_route_args.dart';
import 'package:yamt/features/product_search_hub/presentation/product_search_hub_barcode_scanner.dart';
import 'package:yamt/features/product_search_hub/presentation/product_search_hub_entry_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/product_search_hub_recipe_food_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/product_search_hub_search_context.dart';
import 'package:yamt/features/product_search_hub/presentation/product_search_hub_search_coordinator.dart';
import 'package:yamt/features/product_search_hub/presentation/product_search_hub_search_entry_launcher.dart';
import 'package:yamt/features/product_search_hub/presentation/product_search_hub_search_lookup.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/product_search_hub_recipe_view/product_search_hub_recipe_view.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/product_search_hub_search_page_content/product_search_hub_search_page_content.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/product_search_hub_search_view/product_search_hub_search_keyboard.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Search screen of the product search hub.
///
/// It owns the search field, the keyboard, and the initial barcode or AI
/// intent. Picked products go to the hub page through the callbacks.
class ProductSearchHubSearchView extends ConsumerStatefulWidget {
  /// Creates the product search view.
  const new({
    required this.args,
    required this.isBusy,
    required this.onBackPressed,
    required this.onProductSelected,
    required this.onRowSelected,
    required this.onRowPlus,
    required this.onEntryResult,
    required this.onInitialIntentCancelled,
    required this.onStockPicked,
    required this.onGuessed,
    this.lookupProducts,
    super.key,
  });

  /// Route args.
  final ProductSearchHubRouteArgs args;

  /// Whether a picked product is still being saved.
  final bool isBusy;

  /// Back callback.
  final VoidCallback onBackPressed;

  /// Called when a search result is selected.
  final ValueChanged<OffProductSearchResult> onProductSelected;

  /// Opens the food of a row.
  final ValueChanged<ProductSearchRow> onRowSelected;

  /// Called for the plus of a row.
  final ValueChanged<ProductSearchRow> onRowPlus;

  /// Called when the AI or custom product editor returns a product.
  final ValueChanged<ProductSearchHubEditedResult> onEntryResult;

  /// Called when the initial barcode scan or AI entry is cancelled.
  final VoidCallback onInitialIntentCancelled;

  /// Called when the cook picks foods of the Vorrat for a recipe line.
  final ValueChanged<List<InventoryItem>> onStockPicked;

  /// Called with the food "Egal, irgendeins" estimated for a recipe line.
  final ValueChanged<RecipeFoodPick> onGuessed;

  /// Optional lookup override for widget tests.
  final ProductSearchHubSearchLookup? lookupProducts;

  @override
  ConsumerState<ProductSearchHubSearchView> createState() =>
      _ProductSearchHubSearchViewState();
}

class _ProductSearchHubSearchViewState
    extends ConsumerState<ProductSearchHubSearchView> {
  late final TextEditingController _searchController;
  late final VoiceSearchService _voiceSearchService;
  late final ProductSearchHubSearchCoordinator _searchCoordinator;
  final _voiceSearchController = TextVoiceSearchController();
  final _keyboard = ProductSearchHubSearchKeyboard();
  var _isOpeningEntry = false;

  @override
  void initState() {
    super.initState();
    final initialQuery = productSearchHubInitialSearchQuery(widget.args) ?? '';
    _searchController = TextEditingController(text: initialQuery);
    _voiceSearchService = ref.read(voiceSearchServiceProvider);

    _searchCoordinator = ProductSearchHubSearchCoordinator(
      onStateChanged: () {
        if (mounted) setState(() {});
      },
      searchLookup: ({required query, required limit, store, brand, weight}) {
        return lookupProductSearchHubRouteProducts(
          service: ref.read(productSearchServiceProvider),
          lookupProducts: widget.lookupProducts,
          args: widget.args,
          query: query,
          limit: limit,
        );
      },
      // The recipe view draws its own rows.
      buildRows: (results, query) => widget.args.isRecipe
          ? const []
          : productSearchBrandRows(
              results,
              query: query,
              milliliterFoods: productSearchMilliliterFoods(
                ref.read(inventoryItemsProvider).value ?? const [],
              ),
            ),
    );

    _searchCoordinator.startInitialSearch(initialQuery);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_startInitialIntent());
    });
  }

  @override
  void dispose() {
    _searchCoordinator.dispose();
    _voiceSearchController.dispose();
    _keyboard.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _startInitialIntent() async {
    switch (widget.args.initialIntent) {
      // The page shows the AI page itself for the AI intent.
      case ProductSearchHubInitialIntent.launcher ||
          ProductSearchHubInitialIntent.ai:
        return;
      case ProductSearchHubInitialIntent.search:
        if (widget.args.autofocusSearchField) {
          await _keyboard.showAfterRoute(context);
        }
      case ProductSearchHubInitialIntent.barcode:
        await _scanBarcodeIntoSearch(cancelClosesPage: true);
      // Closing the editor leaves the search open.
      case ProductSearchHubInitialIntent.create:
        _openEditedEntry(_openCustomEntry);
    }
  }

  // A canceled scan or entry brings an open keyboard back, not for a recipe.
  void _restoreSearchKeyboard() {
    if (!widget.args.isRecipe) _keyboard.show(context);
  }

  void _clearSearch() {
    _searchController.clear();
    _searchCoordinator.clear();
    _keyboard.show(context);
  }

  @override
  Widget build(BuildContext context) {
    // A search that found nothing offline runs again once the device is online.
    ref.listen(deviceOfflineProvider, (previous, next) {
      final foundNothing =
          _searchCoordinator.results.isEmpty || _searchCoordinator.hasFailed;
      if (previous?.value == true && next.value == false && foundNothing) {
        _searchCoordinator.retrySearch();
      }
    });
    final isOffline = ref.watch(deviceOfflineProvider).value ?? false;

    if (widget.args.isRecipe) {
      return ProductSearchHubRecipeView(
        args: widget.args,
        search: _searchCoordinator,
        searchController: _searchController,
        searchFocusNode: _keyboard.focusNode,
        voiceSearchService: _voiceSearchService,
        voiceSearchController: _voiceSearchController,
        isOffline: isOffline,
        onBackPressed: widget.onBackPressed,
        onScanPressed: () => unawaited(_scanBarcodeIntoSearch()),
        onSearchChanged: _searchCoordinator.handleSearchChanged,
        onClear: _clearSearch,
        onResultSelected: widget.onProductSelected,
        onStockPicked: widget.onStockPicked,
        onOwnEntryPressed: () => _openEditedEntry(_openCustomEntry),
        onGuessed: widget.onGuessed,
      );
    }
    return ProductSearchHubSearchPageContent(
      args: widget.args,
      search: _searchCoordinator,
      searchController: _searchController,
      searchFocusNode: _keyboard.focusNode,
      voiceSearchService: _voiceSearchService,
      voiceSearchController: _voiceSearchController,
      isOffline: isOffline,
      onBackPressed: widget.onBackPressed,
      onClear: _clearSearch,
      onScanPressed: () => unawaited(_scanBarcodeIntoSearch()),
      onAiPressed: () => _openEditedEntry(_openAiEntry),
      onCreateOwnPressed: () => _openEditedEntry(_openCustomEntry),
      onRowSelected: widget.onRowSelected,
      onRowPlus: widget.onRowPlus,
    );
  }

  Future<void> _scanBarcodeIntoSearch({bool cancelClosesPage = false}) async {
    if (widget.isBusy) return;
    final hadKeyboard = _keyboard.isOpen;
    _keyboard.hide();
    final scannedBarcode = await openProductSearchHubBarcodeScanner(
      context: context,
    );
    if (!mounted) return;
    if (scannedBarcode == null || scannedBarcode.trim().isEmpty) {
      if (cancelClosesPage) {
        widget.onInitialIntentCancelled();
      } else if (hadKeyboard) {
        _restoreSearchKeyboard();
      }
      return;
    }
    final barcode = scannedBarcode.trim();
    _searchController.text = barcode;
    if (!widget.args.isRecipe) {
      return _searchCoordinator.handleSearchChanged(barcode);
    }
    // A recipe takes a Vorrat pack, or the one catalog hit, without a tap.
    final packs = productSearchHubStockPacks(context, widget.args, barcode);
    if (packs.isNotEmpty) return widget.onStockPicked(packs);
    final found = await _searchCoordinator.searchNow(barcode);
    if (mounted && found.length == 1) widget.onProductSelected(found.single);
  }

  Future<ProductSearchHubEditedResult?> _openAiEntry(AppLocalizations l10n) {
    return openProductSearchHubAiEntry(
      context: context,
      l10n: l10n,
      args: widget.args,
      initialPrompt: _searchController.text,
    );
  }

  Future<ProductSearchHubEditedResult?> _openCustomEntry(
    AppLocalizations l10n,
  ) {
    return openProductSearchHubCustomEntry(
      context: context,
      l10n: l10n,
      args: widget.args,
      searchQuery: _searchController.text,
    );
  }

  void _openEditedEntry(ProductSearchHubSearchEditedEntryOpener openEntry) {
    if (widget.isBusy) return;
    final hadKeyboard = _keyboard.isOpen;
    unawaited(
      openProductSearchHubSearchEditedEntry(
        context: context,
        isOpeningEntry: _isOpeningEntry,
        setOpeningEntry: (value) => setState(() => _isOpeningEntry = value),
        hideKeyboard: _keyboard.hide,
        onCancelled: () {
          if (hadKeyboard) _restoreSearchKeyboard();
        },
        onResult: widget.onEntryResult,
        openEntry: openEntry,
      ),
    );
  }
}
