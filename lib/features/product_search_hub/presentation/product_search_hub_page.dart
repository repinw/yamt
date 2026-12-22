import 'dart:async';
import 'dart:developer' show log;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/data/'
    'off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_receipt_manual_product_models.dart'
    as inventory_models;
import 'package:yamt/features/inventory/presentation/models/recipe_food_pick.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_rows.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'product_search_collection_controller.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'manual_product_ai_search_result.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_ai_search_page.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_barcode_scanner.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_collect_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_collection_save_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_editor_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_entry_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/product_search_hub_navigation.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_pick_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_quick_eat_config.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_result_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_search_lookup.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_collection_guard.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_hub_search_view/product_search_hub_search_view.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Product search page shared by inventory, diary, and product pickers.
///
/// The search view handles input. This page completes a picked product for
/// the route mode and closes; one product per visit (#519, #532). With the
/// plus, the diary and the Vorrat collect several and save them at once
/// (#940); while something is collected, a picked product joins them.
class ProductSearchHubPage extends ConsumerStatefulWidget {
  /// Creates a product search hub page.
  const new({
    super.key,
    this.args = const ProductSearchHubRouteArgs.inventory(),
    this.lookupProducts,
    this.scanBarcode = openProductSearchHubBarcodeScanner,
  });

  /// Route args.
  final ProductSearchHubRouteArgs args;

  /// Optional lookup override for widget tests.
  final ProductSearchHubSearchLookup? lookupProducts;

  /// Scans a barcode; widget tests pass their own.
  final ProductSearchHubBarcodeScan scanBarcode;

  @override
  ConsumerState<ProductSearchHubPage> createState() =>
      _ProductSearchHubPageState();
}

class _ProductSearchHubPageState extends ConsumerState<ProductSearchHubPage> {
  var _isSaving = false;

  // Opened for AI, the page shows the AI page itself, so back leaves straight
  // to the caller instead of passing the search page.
  late var _showsAiPage =
      widget.args.initialIntent == ProductSearchHubInitialIntent.ai;
  InventoryItem? _aiDraftItem;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_showsAiPage) {
      _aiDraftItem ??= buildProductSearchHubDraftItem(
        l10n: AppLocalizations.of(context)!,
        sourceItem: widget.args.item,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final aiDraftItem = _aiDraftItem;
    if (_showsAiPage && aiDraftItem != null) {
      return ManualProductAiSearchPage(
        item: aiDraftItem,
        initialPrompt: widget.args.initialQuery ?? '',
        quickEatConfig: productSearchHubQuickEatConfig(widget.args),
        initialAction: widget.args.initialManualProductAction,
        offersEatInstead: widget.args.offersEatInstead,
        reestimates: widget.args.reestimates,
        onResult: (result) => _runWhenIdle(() => _completeAiResult(result)),
      );
    }
    // Only a search with the plus sees the collection, so a search opened
    // over it never takes its foods.
    final collection = widget.args.offersPlus
        ? ref.watch(productSearchCollectionControllerProvider)
        : const ProductSearchCollection();
    return ProductSearchCollectionGuard(
      count: collection.foods.length,
      isDiary: widget.args.isDiary,
      child: ProductSearchHubSearchView(
        args: widget.args,
        isBusy: _isSaving || collection.isSaving,
        lookupProducts: widget.lookupProducts,
        scanBarcode: widget.scanBarcode,
        onBackPressed: _leave,
        onProductSelected: _openProduct,
        onRowSelected: _openRow,
        onRowPlus: (row) => _plus(row, toggleProductSearchRow),
        onScanned: (row) => _plus(row, collectProductSearchRow),
        onOpenList: () => _closeWhenSaved(
          openProductSearchCollectionList(context: context, args: widget.args),
        ),
        onSaveCollection: () => _closeWhenSaved(
          saveProductSearchCollection(context: context, args: widget.args),
        ),
        onEntryResult: (entry) =>
            _runWhenIdle(() => _completeCreatedEntry(entry)),
        onInitialIntentCancelled: _closeHub,
        onStockPicked: (items) => _closeHub(RecipeFoodInStock(items)),
        onGuessed: _closeHub,
      ),
    );
  }

  ProductSearchCollection get _collection => widget.args.offersPlus
      ? ref.read(productSearchCollectionControllerProvider)
      : const ProductSearchCollection();

  // Back never waits for a save: an offline write may not finish. With
  // something collected it asks first (K31).
  void _leave() {
    if (_collection.isEmpty) {
      popProductSearchHubRoute(context: context, isBlocked: false);
    } else {
      Navigator.of(context).maybePop();
    }
  }

  void _runWhenIdle(Future<void> Function() action) {
    if (!_isSaving && !_collection.isSaving) {
      unawaited(action());
    }
  }

  /// Opens the page for the one food of [row] (K29). An own pack in the diary
  /// is eaten from the Vorrat; elsewhere it starts from one new package, as a
  /// recent food does. While collecting, every food of the Vorrat with
  /// something left is taken from there in the diary.
  void _openRow(ProductSearchRow row) {
    if (widget.args.isDiary && !_collection.isEmpty && row.packs.isNotEmpty) {
      return _runWhenIdle(
        () => collectProductSearchStockPage(
          context: context,
          args: widget.args,
          packs: row.packs,
        ),
      );
    }
    switch (row.source) {
      case ProductSearchHitSource(:final hit):
        _openProduct(hit);
      case ProductSearchRecentSource(:final item):
        _openRecentItem(item);
      case ProductSearchOwnPackSource(:final packs) when widget.args.isDiary:
        _eatOwnPack(packs.first);
      case ProductSearchOwnPackSource(:final packs):
        _openRecentItem(packs.first);
    }
  }

  void _plus(
    ProductSearchRow row,
    Future<void> Function({
      required BuildContext context,
      required ProductSearchHubRouteArgs args,
      required ProductSearchRow row,
    })
    action,
  ) =>
      _runWhenIdle(() => action(context: context, args: widget.args, row: row));

  void _closeWhenSaved(Future<bool> save) => unawaited(
    save.then((saved) {
      if (saved && mounted) _closeHub(true);
    }),
  );

  void _eatOwnPack(InventoryItem pack) => _runWhenIdle(() async {
    final saved = await eatProductSearchHubOwnPack(
      context: context,
      args: widget.args,
      pack: pack,
    );
    if (saved && mounted) _closeHub(true);
  });

  void _openProduct(OffProductSearchResult product) => _runWhenIdle(
    () => editAndSaveProductSearchHubProduct(
      context: context,
      args: widget.args,
      product: product,
      isSourceBlocked: _isSourceBlocked,
      completeResult: _completeEditedResult,
    ),
  );

  void _openRecentItem(InventoryItem item) => _runWhenIdle(
    () => editAndSaveProductSearchHubRecentItem(
      context: context,
      args: widget.args,
      item: item,
      isSourceBlocked: _isSourceBlocked,
      completeResult: _completeEditedResult,
    ),
  );

  // A save in progress blocks the next pick.
  bool _isSourceBlocked(String _) => _isSaving;

  /// Completes the food from the AI page. When the page stays open, for
  /// example after a canceled save, it continues with the search.
  Future<void> _completeAiResult(ManualProductAiSearchResult result) async {
    await _completeCreatedEntry(productSearchHubAiEntryResult(result));
    if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? false)) return;
    // A food estimated again takes only an estimate, never a search pick.
    if (widget.args.reestimates) return _closeHub();
    setState(() => _showsAiPage = false);
  }

  /// Completes a created product. Canceling the eat or save dialog that
  /// follows reopens the editor with the entered values.
  Future<void> _completeCreatedEntry(ProductSearchHubEditedResult entry) {
    return completeProductSearchHubCreatedEntry(
      context: context,
      args: widget.args,
      entry: entry,
      complete: _completeEditedResult,
    );
  }

  /// Completes [result] for the route mode. When the user cancels the
  /// follow-up dialog, returns the food with the edits made there.
  Future<inventory_models.InventoryReceiptManualProductResult?>
  _completeEditedResult({
    required String sourceKey,
    required inventory_models.InventoryReceiptManualProductResult result,
  }) async {
    if (_isSourceBlocked(sourceKey)) {
      log(
        'Ignoring product search hub result $sourceKey: a save is running.',
        name: 'ProductSearchHubPage',
      );
      return null;
    }
    // While something is collected, a picked food joins it (K29).
    if (!_collection.isEmpty) {
      return await collectProductSearchResult(
        context: context,
        args: widget.args,
        result: result,
      );
    }
    return await completeProductSearchHubPick(
      context: context,
      args: widget.args,
      sourceKey: sourceKey,
      result: result,
      setSaving: (isSaving) => setState(() => _isSaving = isSaving),
      close: _closeHub,
    );
  }

  void _closeHub([Object? result]) {
    popProductSearchHubRoute(
      context: context,
      isBlocked: _isSaving,
      result: result,
    );
  }
}
