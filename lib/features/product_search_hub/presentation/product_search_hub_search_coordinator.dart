import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:yamt/features/inventory/data/'
    'off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/generic_food.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_generic_rows.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_row.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_row_end.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'manual_product_search_value_utils.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_search_config.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_search_lookup.dart';

/// Coordinates debounce, request lifecycle, and execution for hub search.
class ProductSearchHubSearchCoordinator {
  /// Creates a search coordinator.
  new({
    required this.onStateChanged,
    required this.searchWords,
    required this.searchLookup,
    required this.orderHits,
    required this.buildRows,
    required this.arrangeRows,
  });

  /// Callback to notify host widget of state changes.
  final VoidCallback onStateChanged;

  /// What is searched of the typed text: all of it, or without the amount
  /// typed with the food (K62).
  final String Function(String text) searchWords;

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

  static const ProductSearchShownRows _nothingShown = (
    cards: [],
    brands: [],
    cardLine: null,
    brandLine: null,
  );

  Timer? _searchDebounce;
  int _activeRequestId = 0;
  String _query = '';
  // The hits as the lookup found them, and the query they belong to, so the
  // rows can be built again.
  List<OffProductSearchResult> _foundHits = const [];
  String _foundQuery = '';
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

  /// The plain foods of the same answer as [results].
  List<GenericFood> get genericFoods => _genericFoods;

  /// The rows on top of the hits: the own packs and the plain foods (K14).
  List<ProductSearchRow> get cardRows => _shown.cards;

  /// The brand hits that stand below [cardRows].
  List<ProductSearchRow> get shownBrandRows => _shown.brands;

  /// The line above [cardRows] (K62), if one stands there.
  ProductSearchGroupLine? get cardLine => _shown.cardLine;

  /// The line beside the heading of [shownBrandRows] (K62); null for the usual.
  ProductSearchGroupLine? get brandLine => _shown.brandLine;

  /// Whether a search request is currently running.
  bool get isSearching => _isSearching;

  /// Whether the last search attempt failed.
  bool get hasFailed => _hasFailed;

  /// Whether the query length meets minimum requirement.
  bool get hasSearchQuery =>
      searchWords(_query).trim().length >= productSearchHubSearchMinQueryLength;

  /// Starts initial search if [initialQuery] is valid.
  void startInitialSearch(String initialQuery) {
    _query = initialQuery;
    final normalized = normalizeManualProductText(searchWords(initialQuery));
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
    final normalized = normalizeManualProductText(searchWords(value));
    if (normalized == null ||
        normalized.length < productSearchHubSearchMinQueryLength) {
      _activeRequestId++;
      _isSearching = false;
      _hasFailed = false;
      _foundHits = const [];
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
    final normalized = normalizeManualProductText(searchWords(_query));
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
    _foundHits = const [];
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
    _foundHits = lookupResult.results;
    _foundQuery = query;
    _buildHits();
    _publish();
  }

  /// Builds the rows again, after the Vorrat changed, which orders the hits
  /// and says which foods count per 100 ml (K12).
  void refreshRows() {
    _buildHits();
    _publish();
  }

  void _buildHits() {
    _results = orderHits(_foundHits, _foundQuery, _genericFoods);
    _brandRows = buildRows(_results, _foundQuery, _genericFoods);
  }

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
