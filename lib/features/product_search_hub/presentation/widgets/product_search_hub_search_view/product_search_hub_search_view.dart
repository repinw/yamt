import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/device/voice_search_service.dart';
import 'package:yamt/core/provider/network_connectivity.dart';
import 'package:yamt/core/widgets/barcode_scanner/inline_barcode_scanner.dart';
import 'package:yamt/core/widgets/text_voice_search_bar/text_voice_search_bar.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/models/recipe_food_pick.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_row.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/product_search_collection_controller.dart';
import 'package:yamt/features/product_search_hub/presentation/models/product_search_hub_route_args.dart';
import 'package:yamt/features/product_search_hub/presentation/product_search_hub_entry_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/product_search_hub_scan_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/product_search_hub_search_context.dart';
import 'package:yamt/features/product_search_hub/presentation/product_search_hub_search_coordinator.dart';
import 'package:yamt/features/product_search_hub/presentation/product_search_hub_search_entry_launcher.dart';
import 'package:yamt/features/product_search_hub/presentation/product_search_hub_search_lookup.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/product_search_hub_recipe_view/product_search_hub_recipe_view.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/product_search_hub_search_page_content/product_search_hub_search_page_content.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/product_search_hub_search_view/product_search_hub_search_camera.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/product_search_hub_search_view/product_search_hub_search_keyboard.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/product_search_hub_search_view/product_search_hub_search_setup.dart';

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
    required this.onOpenList,
    required this.onSaveCollection,
    required this.onEntryResult,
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

  /// Opens the list of the collected foods.
  final VoidCallback onOpenList;

  /// Saves the collected foods.
  final VoidCallback onSaveCollection;

  /// Saves or collects the product of the AI or the custom product editor.
  final Future<void> Function(ProductSearchHubEditedResult) onEntryResult;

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
  late final _searchController = TextEditingController(
    text: productSearchHubInitialSearchQuery(widget.args),
  );
  late final ProductSearchHubSearchCoordinator _searchCoordinator;
  final _voiceSearchController = TextVoiceSearchController();
  final _keyboard = ProductSearchHubSearchKeyboard();
  late final _camera = ProductSearchHubSearchCamera(
    _keyboard,
    isOpen: widget.args.startsWithCamera,
  );
  var _isOpeningEntry = false;

  @override
  void initState() {
    super.initState();
    _camera.addListener(() => setState(() {}));
    _searchCoordinator = productSearchHubSearchCoordinator(
      ref: ref,
      args: () => widget.args,
      lookupProducts: () => widget.lookupProducts,
      onStateChanged: () {
        if (mounted) setState(() {});
      },
    );
    _searchCoordinator.startInitialSearch(_searchController.text);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_startInitialIntent());
    });
  }

  @override
  void dispose() {
    _searchCoordinator.dispose();
    _voiceSearchController.dispose();
    _camera.dispose();
    _keyboard.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _startInitialIntent() async {
    switch (widget.args.initialIntent) {
      // The page shows the AI page itself for the AI intent.
      // The camera is open for the barcode intent (K93).
      case ProductSearchHubInitialIntent.launcher ||
          ProductSearchHubInitialIntent.ai ||
          ProductSearchHubInitialIntent.barcode:
        return;
      case ProductSearchHubInitialIntent.search:
        if (widget.args.autofocusSearchField) {
          await _keyboard.showAfterRoute(context);
        }
      // Closing the editor leaves the search open.
      case ProductSearchHubInitialIntent.create:
        _openCustomEntry();
    }
  }

  // A canceled scan or entry brings an open keyboard back, not for a recipe.
  void _restoreSearchKeyboard() {
    if (!widget.args.isRecipe) _keyboard.show(context);
  }

  void _searchTyped(String text) {
    _camera.close();
    _searchCoordinator.handleSearchChanged(text);
  }

  // The hits for the code show; nothing is collected by itself (K51).
  void _searchScanned(String barcode) {
    _camera.closeAfterScan();
    _searchController.text = barcode;
    _searchCoordinator.handleSearchChanged(barcode);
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
      if (previous?.value == true && next.value == false) {
        _searchCoordinator.retryWhenNothingFound();
      }
    });
    final isOffline = ref.watch(deviceOfflineProvider).value ?? false;
    // After a food joined the collection, the search starts over (K22).
    ref.listen(
      productSearchCollectionControllerProvider.select((c) => c.additions),
      (_, _) {
        _searchController.clear();
        _searchCoordinator.clear();
        _camera.reopenAfterCollecting();
      },
    );

    final voiceSearchService = ref.watch(voiceSearchServiceProvider);
    if (widget.args.isRecipe) {
      return ProductSearchHubRecipeView(
        args: widget.args,
        search: _searchCoordinator,
        searchController: _searchController,
        searchFocusNode: _keyboard.focusNode,
        voiceSearchService: voiceSearchService,
        voiceSearchController: _voiceSearchController,
        isOffline: isOffline,
        onBackPressed: widget.onBackPressed,
        onScanPressed: () => unawaited(_scanBarcodeIntoSearch()),
        onSearchChanged: _searchCoordinator.handleSearchChanged,
        onClear: _clearSearch,
        onResultSelected: widget.onProductSelected,
        onStockPicked: widget.onStockPicked,
        onOwnEntryPressed: _openCustomEntry,
        onGuessed: widget.onGuessed,
      );
    }
    return ProductSearchHubSearchPageContent(
      args: widget.args,
      search: _searchCoordinator,
      searchController: _searchController,
      searchFocusNode: _keyboard.focusNode,
      voiceSearchService: voiceSearchService,
      voiceSearchController: _voiceSearchController,
      isOffline: isOffline,
      onBackPressed: widget.onBackPressed,
      onSearchChanged: _searchTyped,
      onClear: _clearSearch,
      onScanPressed: widget.args.scansInline
          ? _camera.toggle
          : () => unawaited(_scanBarcodeIntoSearch()),
      scanner: _camera.isOpen
          ? InlineBarcodeScanner(onScanned: _searchScanned)
          : null,
      onAiPressed: _openAiEntry,
      onCreateOwnPressed: _openCustomEntry,
      onRowSelected: widget.onRowSelected,
      onRowPlus: widget.onRowPlus,
      onOpenList: widget.onOpenList,
      onSaveCollection: widget.onSaveCollection,
    );
  }

  Future<void> _scanBarcodeIntoSearch() async {
    if (widget.isBusy) return;
    final hadKeyboard = _keyboard.isOpen;
    _keyboard.hide();
    await scanIntoProductSearch(
      context: context,
      args: widget.args,
      searchController: _searchController,
      search: _searchCoordinator,
      onNothingScanned: () {
        if (hadKeyboard) _restoreSearchKeyboard();
      },
      onStockPicked: widget.onStockPicked,
      onProductSelected: widget.onProductSelected,
    );
  }

  void _openAiEntry() => _openEditedEntry(
    productSearchHubAiEntryOpener(context, widget.args, _searchController.text),
  );

  void _openCustomEntry() => _openEditedEntry(
    productSearchHubOwnEntryOpener(
      context,
      widget.args,
      _searchController.text,
    ),
  );

  void _openEditedEntry(ProductSearchHubSearchEditedEntryOpener openEntry) {
    if (widget.isBusy) return;
    final hadKeyboard = _keyboard.isOpen;
    unawaited(
      openProductSearchHubSearchEditedEntry(
        context: context,
        isOpeningEntry: _isOpeningEntry,
        setOpeningEntry: (value) => setState(() => _isOpeningEntry = value),
        hideKeyboard: _keyboard.hide,
        restoreKeyboard: () {
          if (hadKeyboard) _restoreSearchKeyboard();
        },
        onResult: widget.onEntryResult,
        openEntry: openEntry,
      ),
    );
  }
}
