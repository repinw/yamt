import 'dart:async';
import 'dart:developer' show log;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';
import 'package:yamt/features/inventory/data/'
    'off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_receipt_manual_product_models.dart'
    as inventory_models;
import 'package:yamt/features/inventory/presentation/models/recipe_food_pick.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_row.dart';
import 'package:yamt/features/product_search_hub/domain/collected_amount.dart';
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
    'product_search_hub_collect_page_flow.dart';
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
    'product_search_hub_row_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_search_lookup.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_collection_host.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_hub_search_view/product_search_hub_search_view.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_replace_sheet.dart';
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
    // Watched on the AI page too, so what "Noch etwas" collects there stays.
    final isSavingCollection =
        widget.args.offersPlus &&
        ref.watch(
          productSearchCollectionControllerProvider.select((c) => c.isSaving),
        );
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
    final search = ProductSearchCollectionHost(
      args: widget.args,
      onSaved: () => _closeHub(true),
      builder: (onOpenList, onSaveCollection) => ProductSearchHubSearchView(
        args: widget.args,
        isBusy: _isSaving || isSavingCollection,
        lookupProducts: widget.lookupProducts,
        scanBarcode: widget.scanBarcode,
        onBackPressed: _leave,
        onProductSelected: _openProduct,
        onRowSelected: _openRow,
        onRowPlus: (row) => _runWhenIdle(
          () => takeProductSearchRow(
            context: context,
            row: row,
            take: () => toggleProductSearchRow(
              context: context,
              args: widget.args,
              row: row,
            ),
          ),
        ),
        onOpenList: onOpenList,
        onSaveCollection: onSaveCollection,
        onEntryResult: (entry) async {
          if (_isIdle) await _completeCreatedEntry(entry);
        },
        onInitialIntentCancelled: _closeHub,
        onStockPicked: (items) => _closeHub(RecipeFoodInStock(items)),
        onGuessed: _closeHub,
      ),
    );
    return widget.args.opensAsSheet
        ? ProductSearchReplaceSheet(child: search)
        : search;
  }

  ProductSearchCollection get _collection => widget.args.offersPlus
      ? ref.read(productSearchCollectionControllerProvider)
      : const ProductSearchCollection();

  // Back never waits for the save of a single pick: an offline write may not
  // finish. With something collected it asks first (K31); while that is
  // saved, it does nothing (S63).
  void _leave() {
    if (_collection.isSaving) return;
    if (_collection.isEmpty) {
      popProductSearchHubRoute(context: context, isBlocked: false);
    } else {
      Navigator.of(context).maybePop();
    }
  }

  bool get _isIdle => !_isSaving && !_collection.isSaving;

  void _runWhenIdle(Future<void> Function() action) {
    if (_isIdle) unawaited(action());
  }

  void _openRow(ProductSearchRow row) => _runWhenIdle(
    () => takeProductSearchRow(
      context: context,
      row: row,
      take: () async {
        final saved = await openProductSearchRow(
          context: context,
          args: widget.args,
          row: row,
          isCollecting: !_collection.isEmpty,
          isSourceBlocked: _isSourceBlocked,
          // A hit beside the own pack of its code joins under its own key
          // (K51), or it would replace that pack. Its page starts with the
          // typed amount (K62).
          completeResult: ({required sourceKey, required result}) =>
              _completeEditedResult(
                sourceKey: sourceKey,
                result: result,
                newKey: row.ownProductKey,
                typed: row.typedTake,
                // Its page is the only way to collect a row without a plus.
                offersMore: !row.hasPlusValues,
              ),
        );
        if (saved && mounted) _closeHub(true);
      },
    ),
  );

  void _openProduct(OffProductSearchResult product) => _runWhenIdle(
    () => editAndSaveProductSearchHubProduct(
      context: context,
      args: widget.args,
      product: product,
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

  /// Completes a created product, from the AI or entered by hand. Canceling
  /// the eat or save dialog that follows reopens the editor with the entered
  /// values.
  Future<void> _completeCreatedEntry(ProductSearchHubEditedResult entry) {
    return completeProductSearchHubCreatedEntry(
      context: context,
      args: widget.args,
      entry: entry,
      complete: ({required sourceKey, required result}) =>
          _completeEditedResult(
            sourceKey: sourceKey,
            result: result,
            newKey: const Uuid().v4(),
            offersMore: true,
          ),
    );
  }

  /// Completes [result] for the route mode. When the user cancels the
  /// follow-up dialog, returns the food with the edits made there.
  Future<inventory_models.InventoryReceiptManualProductResult?>
  _completeEditedResult({
    required String sourceKey,
    required inventory_models.InventoryReceiptManualProductResult result,
    String? newKey,
    CollectedMeasure? typed,
    bool offersMore = false,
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
        newKey: newKey,
        typed: typed,
      );
    }
    return await completeProductSearchHubPick(
      context: context,
      args: widget.args,
      sourceKey: sourceKey,
      result: result,
      setSaving: (isSaving) => setState(() => _isSaving = isSaving),
      close: _closeHub,
      typed: typed,
      newKey: newKey,
      offersMore: offersMore,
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
