import 'dart:async' show TimeoutException;
import 'dart:developer' show log;

import 'package:cloud_firestore/cloud_firestore.dart' show FirebaseException;
import 'package:http/http.dart' as http;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/inventory/application/'
    'manual_product_recent_items_service.dart';
import 'package:yamt/features/inventory/data/'
    'global_barcode_candidate_repository.dart';
import 'package:yamt/features/inventory/data/global_food_item_repository.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/data/off_product_search_result_quality.dart';
import 'package:yamt/features/inventory/domain/generic_food.dart';
import 'package:yamt/features/inventory/domain/global_barcode_candidate.dart';
import 'package:yamt/features/inventory/domain/global_food_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_sources.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'product_search_barcode_lookup_candidate.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'product_search_hub_exceptions.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'product_search_hub_search_lookup_result.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'product_search_rules.dart';

part 'product_search_service.g.dart';

/// Provides the product search service.
@riverpod
ProductSearchService productSearchService(Ref ref) {
  return ProductSearchService(
    offRepository: ref.watch(offProductSearchRepositoryProvider),
    globalFoodItemRepository: ref.watch(globalFoodItemRepositoryProvider),
    barcodeCandidateRepository: ref.watch(
      globalBarcodeCandidateRepositoryProvider,
    ),
    recentItemsService: ref.watch(manualProductRecentItemsServiceProvider),
    currentUserId: ref.watch(authStateChangesProvider).asData?.value?.uid,
  );
}

/// Searches products across Firebase global food items and Open Food Facts,
/// resolves barcode candidates, and reads recently selected products.
class ProductSearchService {
  /// Creates a product search service.
  const new({
    required this._offRepository,
    this._globalFoodItemRepository,
    this._barcodeCandidateRepository,
    this._recentItemsService,
    this._currentUserId,
  });

  final OffProductSearchRepository _offRepository;
  final GlobalFoodItemRepository? _globalFoodItemRepository;
  final GlobalBarcodeCandidateRepository? _barcodeCandidateRepository;
  final ManualProductRecentItemsService? _recentItemsService;

  /// The signed-in user, whose own catalog foods keep their rank.
  final String? _currentUserId;

  /// Searches candidate products matching [query]. With [genericFoods] the
  /// server also answers plain foods in that order (#967). With
  /// [everyBarcodeSource] a barcode asks every source that knows a code (K51).
  Future<ProductSearchHubSearchLookupResult> search({
    required String query,
    required int limit,
    String? store,
    String? brand,
    String? weight,
    GenericFoodOrder? genericFoods,
    bool everyBarcodeSource = false,
  }) {
    return lookupProductSearchHubProducts(
      repository: _offRepository,
      globalFoodItemRepository: _globalFoodItemRepository,
      barcodeCandidateRepository: _barcodeCandidateRepository,
      everyBarcodeSource: everyBarcodeSource,
      currentUserId: _currentUserId,
      query: query,
      limit: limit,
      store: store,
      brand: brand,
      weight: weight,
      genericFoods: genericFoods,
    );
  }

  /// Resolves barcode candidates from learned history and Open Food Facts.
  ///
  /// Throws [BarcodeLookupOfflineException] when no source found a candidate
  /// and at least one could not be reached, so a missing connection does not
  /// read as an unknown barcode.
  Future<List<InventoryBarcodeLookupCandidate>> resolveBarcodeCandidates({
    required String barcode,
  }) async {
    final learnedRead = _readBarcodeSource(
      source: 'Learned barcode candidate',
      barcode: barcode,
      read: () async =>
          await _barcodeCandidateRepository?.readCandidates(barcode: barcode) ??
          const <GlobalBarcodeCandidate>[],
    );
    final offRead = _readBarcodeSource(
      source: 'OFF barcode candidate',
      barcode: barcode,
      read: () => _offRepository.lookupCandidatesByBarcode(barcode: barcode),
    );
    final learned = await learnedRead;
    final off = await offRead;
    final candidates = mergeInventoryBarcodeCandidates(
      learnedCandidates: learned.candidates,
      offCandidates: off.candidates,
    );
    // Nothing found only means "unknown barcode" when every source answered.
    if (candidates.isEmpty && (learned.isUnreachable || off.isUnreachable)) {
      throw const BarcodeLookupOfflineException();
    }
    return candidates;
  }

  /// Reads recently selected manual products.
  Future<List<InventoryItem>> readRecentItems({String? withoutItemId}) async {
    final service = _recentItemsService;
    if (service == null) {
      return const <InventoryItem>[];
    }
    return await service.readRecentItems(withoutItemId: withoutItemId);
  }

  /// Reads one barcode source. A failed source counts as empty, so the other
  /// source can still show its candidates. `isUnreachable` marks an empty
  /// result that proves nothing, because the source could not be reached.
  Future<({List<T> candidates, bool isUnreachable})> _readBarcodeSource<T>({
    required String source,
    required String barcode,
    required Future<List<T>> Function() read,
  }) async {
    try {
      return (candidates: await read(), isUnreachable: false);
    } on Object catch (error, stackTrace) {
      log(
        '$source lookup failed for $barcode.',
        name: productSearchHubSearchLogName,
        error: error,
        stackTrace: stackTrace,
      );
      return (candidates: <T>[], isUnreachable: _isConnectionFailure(error));
    }
  }
}

/// Whether [error] means that a source could not be reached, for example
/// without a connection. The HTTP client reports socket errors as
/// [http.ClientException], Firestore as `unavailable` or `deadline-exceeded`.
bool _isConnectionFailure(Object error) {
  return switch (error) {
    http.ClientException() || TimeoutException() => true,
    FirebaseException(code: 'unavailable' || 'deadline-exceeded') => true,
    _ => false,
  };
}

/// Runs product search and applies hub dedupe rules across Firebase and OFF.
///
/// Catalog results come first, then OFF results, and last the catalog foods
/// without barcode that [currentUserId] did not create, such as another
/// user's AI meal (#655). Plain foods come only with [genericFoods] (#967).
///
/// With [everyBarcodeSource], a barcode asks every source that knows a code,
/// and only products with the same values count as one (K51).
Future<ProductSearchHubSearchLookupResult> lookupProductSearchHubProducts({
  required OffProductSearchRepository repository,
  required String query,
  required int limit,
  GlobalFoodItemRepository? globalFoodItemRepository,
  GlobalBarcodeCandidateRepository? barcodeCandidateRepository,
  String? currentUserId,
  String? store,
  String? brand,
  String? weight,
  GenericFoodOrder? genericFoods,
  bool everyBarcodeSource = false,
}) async {
  try {
    final barcode = productSearchBarcode(query);
    final asksEverySource = everyBarcodeSource && barcode != null;

    final catalogItemsFuture = lookupCatalogSearchSource(
      repository: globalFoodItemRepository,
      query: query,
      barcode: barcode,
      store: store,
      limit: limit,
    );
    final offResultsFuture = asksEverySource
        ? lookupEveryBarcodeSource(
            repository: repository,
            candidateRepository: barcodeCandidateRepository,
            barcode: barcode,
            store: store,
            brand: brand,
            weight: weight,
            limit: limit,
          )
        : lookupOffSearchSource(
            repository: repository,
            query: query,
            barcode: barcode,
            store: store,
            brand: brand,
            weight: weight,
            limit: limit,
            genericFoodOrder: genericFoods,
          );
    final catalog = await catalogItemsFuture;
    final off = await offResultsFuture;

    final combined = <OffProductSearchResult>[
      for (final item in catalog.results)
        if (!_isOtherUsersFood(item, currentUserId))
          OffProductSearchResult.fromGlobalFoodItem(item),
      ...off.results,
      for (final item in catalog.results)
        if (_isOtherUsersFood(item, currentUserId))
          OffProductSearchResult.fromGlobalFoodItem(item),
    ];

    // Nothing found only means "no product" when every source answered.
    if (combined.isEmpty &&
        off.genericFoods.isEmpty &&
        (catalog.failed || off.failed)) {
      return const ProductSearchHubSearchLookupResult.failed();
    }
    return ProductSearchHubSearchLookupResult.success(
      asksEverySource
          ? mergeEqualProductHits(combined)
          : collapseDominatedOffProductSearchResults(combined),
      genericFoods: off.genericFoods,
    );
  } on Object catch (error, stackTrace) {
    log(
      'Product search hub search failed for query "$query".',
      name: productSearchHubSearchLogName,
      error: error,
      stackTrace: stackTrace,
    );
    return const ProductSearchHubSearchLookupResult.failed();
  }
}

/// Whether [item] is a food without barcode, such as an AI estimate of a
/// meal, that [currentUserId] did not create. Such a food belongs to its
/// author, not to a package other users can buy. An item from before the
/// catalog recorded its author counts as another user's.
bool _isOtherUsersFood(GlobalFoodItem item, String? currentUserId) {
  return item.normalizedBarcode == null &&
      (currentUserId == null || item.createdByUid != currentUserId);
}
