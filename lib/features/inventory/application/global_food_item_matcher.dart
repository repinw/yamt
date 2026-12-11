import 'dart:developer' show log;

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/features/inventory/application/'
    'global_food_candidate_ranking.dart';
import 'package:yamt/features/inventory/application/'
    'global_food_local_candidate_matcher.dart';
import 'package:yamt/features/inventory/application/'
    'global_food_receipt_alias_matcher.dart';
import 'package:yamt/features/inventory/application/off_product_candidate_source.dart';
import 'package:yamt/features/inventory/data/global_food_item_repository.dart';
import 'package:yamt/features/inventory/data/'
    'global_food_receipt_alias_repository.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/global_food_match_candidate.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

part 'global_food_item_matcher.g.dart';

/// Global food item matcher.
@riverpod
GlobalFoodItemMatcher globalFoodItemMatcher(Ref ref) {
  return GlobalFoodItemMatcher(
    globalFoodItemRepository: ref.watch(globalFoodItemRepositoryProvider),
    globalFoodReceiptAliasRepository: ref.watch(
      globalFoodReceiptAliasRepositoryProvider,
    ),
    offProductSearchRepository: ref.watch(offProductSearchRepositoryProvider),
  );
}

/// Candidates for one item, and whether a source that could have added more
/// (the catalog or the product search) failed.
typedef GlobalFoodCandidateLookup = ({
  List<GlobalFoodMatchCandidate> candidates,
  bool sourceFailed,
});

/// What one source gave, and whether it failed.
typedef _SourceHits<T> = ({List<T> hits, bool failed});

/// Defines global food item matcher.
class GlobalFoodItemMatcher {
  /// Creates an instance.
  new({
    this._globalFoodItemRepository,
    GlobalFoodReceiptAliasRepository? globalFoodReceiptAliasRepository,
    OffProductSearchRepository? offProductSearchRepository,
    GlobalFoodReceiptAliasMatcher? receiptAliasMatcher,
  }) : _localCandidateMatcher = const GlobalFoodLocalCandidateMatcher(),
       _receiptAliasMatcher =
           receiptAliasMatcher ??
           GlobalFoodReceiptAliasMatcher(
             repository: globalFoodReceiptAliasRepository,
           ),
       _externalCandidateSource = OffProductCandidateSource(
         repository: offProductSearchRepository,
       );

  final GlobalFoodItemRepository? _globalFoodItemRepository;
  final GlobalFoodLocalCandidateMatcher _localCandidateMatcher;
  final GlobalFoodReceiptAliasMatcher _receiptAliasMatcher;
  final OffProductCandidateSource _externalCandidateSource;
  final GlobalFoodCandidateRanking _ranking =
      const GlobalFoodCandidateRanking();

  /// Find candidates.
  ///
  /// [readableName] is the name the receipt AI gave the line, sent to the
  /// product search next to the printed line.
  Future<List<GlobalFoodMatchCandidate>> findCandidates(
    InventoryItem item, {
    String? readableName,
  }) async {
    return (await lookUpCandidates(
      item,
      readableName: readableName,
    )).candidates;
  }

  /// Finds candidates like [findCandidates] and says whether the catalog or
  /// the product search failed. A failed source counts as empty, so the other
  /// sources still give their candidates.
  Future<GlobalFoodCandidateLookup> lookUpCandidates(
    InventoryItem item, {
    String? readableName,
  }) async {
    final localInput = _localCandidateMatcher.buildLocalMatchInput(item);
    final query = GlobalFoodLocalCandidateMatcher.buildQuery(localInput);
    final aliasMatchesFuture = _receiptAliasMatcher.findMatches(
      item: item,
      localInput: localInput,
    );
    final localMatchesFuture = query == null
        ? Future<_SourceHits<GlobalFoodMatchCandidate>>.value((
            hits: const <GlobalFoodMatchCandidate>[],
            failed: false,
          ))
        : _findLocalMatches(localInput: localInput, query: query);
    final externalResultsFuture = _searchExternal(item, readableName);

    final aliasMatches = await aliasMatchesFuture;
    final localMatches = await localMatchesFuture;
    final externalResults = await externalResultsFuture;
    final candidates = _ranking.finalize(
      localCandidates: <GlobalFoodMatchCandidate>[
        ...aliasMatches,
        ...localMatches.hits,
      ],
      externalCandidates: _buildExternalMatches(
        externalResults: externalResults.hits,
      ),
    );
    return (
      candidates: candidates,
      sourceFailed: localMatches.failed || externalResults.failed,
    );
  }

  /// Find candidates by item id.
  ///
  /// [readableNames] holds the AI's readable name of a line by item id.
  Future<Map<String, GlobalFoodCandidateLookup>> findCandidatesByItemId(
    Iterable<InventoryItem> items, {
    Map<String, String> readableNames = const <String, String>{},
  }) async {
    final entries = await Future.wait(
      items.map((item) async {
        return MapEntry<String, GlobalFoodCandidateLookup>(
          item.id,
          await lookUpCandidates(item, readableName: readableNames[item.id]),
        );
      }),
    );
    return Map<String, GlobalFoodCandidateLookup>.fromEntries(entries);
  }

  /// Default selection for.
  String? defaultSelectionFor(List<GlobalFoodMatchCandidate> candidates) {
    if (candidates.isEmpty) {
      return null;
    }
    return candidates.first.item.id;
  }

  /// Default selection needs review for.
  bool defaultSelectionNeedsReviewFor(List<GlobalFoodMatchCandidate> _) {
    return false;
  }

  /// Candidate from external result.
  GlobalFoodMatchCandidate candidateFromExternalResult(
    OffProductSearchResult result,
  ) {
    final product = _externalCandidateSource.productFrom(result);
    return GlobalFoodMatchCandidate(
      item: product,
      score: result.score,
      reason: GlobalFoodMatchReason.externalSearch,
      requiresPersistence: true,
    );
  }

  List<GlobalFoodMatchCandidate> _buildExternalMatches({
    required List<OffProductSearchResult> externalResults,
  }) {
    return externalResults
        .map(candidateFromExternalResult)
        .toList(growable: false);
  }

  /// Asks the product search. A failed search counts as empty, like a failed
  /// catalog in [_findLocalMatches], and is reported as failed.
  Future<_SourceHits<OffProductSearchResult>> _searchExternal(
    InventoryItem item,
    String? readableName,
  ) async {
    try {
      final results = await _externalCandidateSource.search(
        item,
        readableName: readableName,
      );
      return (hits: results, failed: false);
    } on Object catch (error, stackTrace) {
      log(
        'Product search failed for receipt line suggestions.',
        name: 'GlobalFoodItemMatcher',
        error: error,
        stackTrace: stackTrace,
      );
      return (hits: const <OffProductSearchResult>[], failed: true);
    }
  }

  Future<_SourceHits<GlobalFoodMatchCandidate>> _findLocalMatches({
    required LocalMatchInput localInput,
    required GlobalFoodMatcherQuery query,
  }) async {
    final repository = _globalFoodItemRepository;
    if (repository == null) {
      return (hits: const <GlobalFoodMatchCandidate>[], failed: false);
    }

    try {
      final products = await repository.searchCandidates(
        normalizedName: query.normalizedName,
        normalizedStoreName: query.normalizedStoreName,
        barcode: query.barcode,
        foodFingerprint: query.foodFingerprint,
        searchTokens: query.searchTokens,
      );
      return (
        hits: _localCandidateMatcher.scoreCandidates(localInput, products),
        failed: false,
      );
    } on Object catch (error, stackTrace) {
      // A failed catalog must not hide the alias and Open Food Facts
      // suggestions, so this source counts as empty.
      log(
        'Catalog search failed for receipt line suggestions.',
        name: 'GlobalFoodItemMatcher',
        error: error,
        stackTrace: stackTrace,
      );
      return (hits: const <GlobalFoodMatchCandidate>[], failed: true);
    }
  }
}
