import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/data/'
    'off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/generic_food.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_generic_rows.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_hit_order.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_row.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_rows.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_service.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'manual_product_search_value_utils.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'product_search_rules.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_search_config.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_search_lookup.dart';

/// Coordinates debounce, request lifecycle, and execution for hub search.
class ProductSearchHubSearchCoordinator {
  /// Creates a search coordinator.
  new({
    required this.onStateChanged,
    required this.searchLookup,
    required this.orderHits,
    required this.buildRows,
    required this.arrangeRows,
  });

  /// Callback to notify host widget of state changes.
  final VoidCallback onStateChanged;

  /// Underlying search lookup implementation.
  final ProductSearchHubSearchLookup searchLookup;

  /// Orders the hits of the query they belong to (K20), around the plain
  /// foods of the same answer.
  final List<OffProductSearchResult> Function(
    List<OffProductSearchResult> results,
    String query,
    List<GenericFood> genericFoods,
  )
  orderHits;

  /// Builds the rows of the hits for the query they belong to, with the plain
  /// foods of the same answer.
  final List<ProductSearchRow> Function(
    List<OffProductSearchResult> results,
    String query,
    List<GenericFood> genericFoods,
  )
  buildRows;

  /// Puts the rows of a search together: what stands on top, and the brand
  /// hits below.
  final ProductSearchShownRows Function(
    String query,
    List<ProductSearchRow> brandRows,
    List<GenericFood> genericFoods,
  )
  arrangeRows;

  static const ProductSearchShownRows _nothingShown = (cards: [], brands: []);

  Timer? _searchDebounce;
  int _activeRequestId = 0;
  String _query = '';
  List<OffProductSearchResult> _results = const [];
  List<ProductSearchRow> _brandRows = const [];
  List<GenericFood> _genericFoods = const [];
  ProductSearchShownRows _shown = _nothingShown;
  bool _isSearching = false;
  bool _hasFailed = false;
  bool _isDisposed = false;

  /// Current raw search query.
  String get query => _query;

  /// Visible product search results.
  List<OffProductSearchResult> get results => _results;

  /// The rows of [results].
  List<ProductSearchRow> get brandRows => _brandRows;

  /// The plain foods of the same answer as [results].
  List<GenericFood> get genericFoods => _genericFoods;

  /// The rows on top of the hits: the own packs and the plain foods (K14).
  List<ProductSearchRow> get cardRows => _shown.cards;

  /// The [brandRows] that stand below [cardRows].
  List<ProductSearchRow> get shownBrandRows => _shown.brands;

  /// Whether a search request is currently running.
  bool get isSearching => _isSearching;

  /// Whether the last search attempt failed.
  bool get hasFailed => _hasFailed;

  /// Whether the query length meets minimum requirement.
  bool get hasSearchQuery =>
      _query.trim().length >= productSearchHubSearchMinQueryLength;

  /// Starts initial search if [initialQuery] is valid.
  void startInitialSearch(String initialQuery) {
    _query = initialQuery;
    final normalized = normalizeManualProductText(initialQuery);
    if (normalized == null ||
        normalized.length < productSearchHubSearchMinQueryLength) {
      return;
    }
    _isSearching = true;
    _arrange();
    final requestId = ++_activeRequestId;
    _searchDebounce = Timer(productSearchHubSearchDebounceDuration, () {
      unawaited(_executeSearch(normalized, requestId));
    });
  }

  /// Handles search query change with debounce.
  void handleSearchChanged(String value) {
    _query = value;
    _searchDebounce?.cancel();
    final normalized = normalizeManualProductText(value);
    if (normalized == null ||
        normalized.length < productSearchHubSearchMinQueryLength) {
      _activeRequestId++;
      _isSearching = false;
      _hasFailed = false;
      _results = const [];
      _brandRows = const [];
      _genericFoods = const [];
      _publish();
      return;
    }

    final requestId = ++_activeRequestId;
    _isSearching = true;
    _hasFailed = false;
    _publish();

    _searchDebounce = Timer(productSearchHubSearchDebounceDuration, () {
      unawaited(_executeSearch(normalized, requestId));
    });
  }

  /// Retries searching for current query.
  void retrySearch() {
    final normalized = normalizeManualProductText(_query);
    if (normalized == null ||
        normalized.length < productSearchHubSearchMinQueryLength) {
      return;
    }
    final requestId = ++_activeRequestId;
    unawaited(_executeSearch(normalized, requestId));
  }

  /// Runs the search for [value] at once, without the debounce, and returns
  /// its results; empty when it failed, null when a newer search replaced it.
  Future<List<OffProductSearchResult>?> searchNow(String value) async {
    _query = value;
    _searchDebounce?.cancel();
    final requestId = ++_activeRequestId;
    await _executeSearch(value.trim(), requestId);
    return _isCurrentRequest(requestId) ? _results : null;
  }

  /// Clears results and cancels pending requests.
  void clear() {
    _query = '';
    _searchDebounce?.cancel();
    _activeRequestId++;
    _isSearching = false;
    _hasFailed = false;
    _results = const [];
    _brandRows = const [];
    _genericFoods = const [];
    _publish();
  }

  Future<void> _executeSearch(String query, int requestId) async {
    if (!_isCurrentRequest(requestId)) {
      return;
    }
    _isSearching = true;
    _hasFailed = false;
    _publish();

    final lookupResult = await searchLookup(
      query: query,
      limit: productSearchHubSearchResultLimit,
    );

    if (!_isCurrentRequest(requestId)) {
      return;
    }

    _isSearching = false;
    _hasFailed = lookupResult.hasFailed;
    _genericFoods = lookupResult.genericFoods;
    _results = orderHits(lookupResult.results, query, _genericFoods);
    _brandRows = buildRows(_results, query, _genericFoods);
    _publish();
  }

  /// Puts the rows together again, after the Vorrat changed.
  void refreshRows() => _publish();

  void _publish() {
    _arrange();
    onStateChanged();
  }

  void _arrange() {
    _shown = hasSearchQuery
        ? arrangeRows(_query.trim(), _brandRows, _genericFoods)
        : _nothingShown;
  }

  bool _isCurrentRequest(int requestId) {
    return !_isDisposed && requestId == _activeRequestId;
  }

  /// Disposes timers and active requests.
  void dispose() {
    _isDisposed = true;
    _activeRequestId++;
    _searchDebounce?.cancel();
  }
}

/// The search of one search page: the lookup of its way in, the order of the
/// hits, and the rows of its brand hits. [args] and [lookupProducts] are read
/// at each search.
ProductSearchHubSearchCoordinator productSearchHubSearchCoordinator({
  required WidgetRef ref,
  required ProductSearchHubRouteArgs Function() args,
  required ProductSearchHubSearchLookup? Function() lookupProducts,
  required VoidCallback onStateChanged,
}) {
  List<InventoryItem> vorrat() =>
      ref.read(inventoryItemsProvider).value ?? const [];
  Set<String> milliliterFoods() => productSearchMilliliterFoods(vorrat());
  return ProductSearchHubSearchCoordinator(
    onStateChanged: onStateChanged,
    searchLookup: ({required query, required limit, store, brand, weight}) {
      return lookupProductSearchHubRouteProducts(
        service: ref.read(productSearchServiceProvider),
        lookupProducts: lookupProducts(),
        args: args(),
        query: query,
        limit: limit,
      );
    },
    orderHits: (results, query, genericFoods) => productSearchOrderHits(
      results,
      query: query,
      milliliterFoods: milliliterFoods(),
      generic: productSearchOrderFood(genericFoods),
    ),
    // The recipe view draws its own rows.
    buildRows: (results, query, genericFoods) => args().isRecipe
        ? const []
        : productSearchBrandRows(
            results,
            query: query,
            milliliterFoods: milliliterFoods(),
            genericFoods: genericFoods,
            isDiary: args().isDiary,
          ),
    arrangeRows: (query, brandRows, genericFoods) => productSearchShownRows(
      // The recipe view draws the Vorrat's foods itself. A code finds own
      // packs only where the foods are picked to eat or to buy (K51).
      vorrat:
          args().isRecipe ||
              (!args().offersPlus && productSearchBarcode(query) != null)
          ? const []
          : vorrat(),
      query: query,
      brandRows: brandRows,
      genericFoods: genericFoods,
    ),
  );
}
