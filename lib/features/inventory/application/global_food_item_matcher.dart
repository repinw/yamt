import 'dart:developer' show log;

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/features/inventory/application/'
    'global_food_local_candidate_matcher.dart';
import 'package:yamt/features/inventory/application/'
    'global_food_matcher_limits.dart';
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

const int _otherRank = 2;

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

  /// Find candidates.
  ///
  /// [readableName] is the name the receipt AI gave the line, sent to the
  /// product search next to the printed line.
  Future<List<GlobalFoodMatchCandidate>> findCandidates(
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
        ? Future<List<GlobalFoodMatchCandidate>>.value(
            const <GlobalFoodMatchCandidate>[],
          )
        : _findLocalMatches(localInput: localInput, query: query);
    final externalResultsFuture = _searchExternal(item, readableName);

    final aliasMatches = await aliasMatchesFuture;
    final localMatches = await localMatchesFuture;
    final externalResults = await externalResultsFuture;
    return _finalizeCandidates(
      localCandidates: <GlobalFoodMatchCandidate>[
        ...aliasMatches,
        ...localMatches,
      ],
      externalCandidates: _buildExternalMatches(
        externalResults: externalResults,
      ),
    );
  }

  /// Find candidates by item id.
  ///
  /// [readableNames] holds the AI's readable name of a line by item id.
  Future<Map<String, List<GlobalFoodMatchCandidate>>> findCandidatesByItemId(
    Iterable<InventoryItem> items, {
    Map<String, String> readableNames = const <String, String>{},
  }) async {
    final entries = await Future.wait(
      items.map((item) async {
        return MapEntry<String, List<GlobalFoodMatchCandidate>>(
          item.id,
          await findCandidates(item, readableName: readableNames[item.id]),
        );
      }),
    );
    return Map<String, List<GlobalFoodMatchCandidate>>.fromEntries(entries);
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

  List<GlobalFoodMatchCandidate> _finalizeCandidates({
    required List<GlobalFoodMatchCandidate> localCandidates,
    required List<GlobalFoodMatchCandidate> externalCandidates,
  }) {
    final finalizedLocal = _finalizeSourceBucket(localCandidates);
    final aliasBarcodes = <String>{
      for (final candidate in finalizedLocal)
        if (_exactAliasRank(candidate) < _otherRank)
          ?candidate.item.normalizedBarcode,
    };
    final finalizedExternal = _finalizeExternalBucket(
      externalCandidates
          .where(
            (candidate) =>
                !aliasBarcodes.contains(candidate.item.normalizedBarcode),
          )
          .toList(growable: false),
    );
    return <GlobalFoodMatchCandidate>[...finalizedLocal, ...finalizedExternal];
  }

  List<GlobalFoodMatchCandidate> _dedupeCandidates(
    List<GlobalFoodMatchCandidate> candidates,
  ) {
    final bestByKey = <String, GlobalFoodMatchCandidate>{};
    for (final candidate in candidates) {
      final key = _candidateKey(candidate);
      final existing = bestByKey[key];
      final byRank = existing == null
          ? 0
          : _exactAliasRank(candidate).compareTo(_exactAliasRank(existing));
      final shouldReplace =
          existing == null ||
          byRank < 0 ||
          (byRank == 0 &&
              (candidate.score > existing.score ||
                  (candidate.score == existing.score &&
                      !candidate.requiresPersistence &&
                      existing.requiresPersistence)));
      if (shouldReplace) {
        bestByKey[key] = candidate;
      }
    }
    return bestByKey.values.toList(growable: false);
  }

  /// The cook's own exact alias comes first, then the exact alias of others,
  /// before any score decides.
  int _exactAliasRank(GlobalFoodMatchCandidate candidate) {
    return switch (candidate.reason) {
      GlobalFoodMatchReason.receiptAliasOwnExact => 0,
      GlobalFoodMatchReason.receiptAliasOthersExact => 1,
      _ => _otherRank,
    };
  }

  String _candidateKey(GlobalFoodMatchCandidate candidate) {
    final barcode = candidate.item.normalizedBarcode;
    if (barcode != null && barcode.isNotEmpty) {
      return 'barcode:$barcode';
    }

    return 'name:${candidate.item.normalizedName}'
        '|brand:${candidate.item.normalizedBrand ?? ''}';
  }

  List<GlobalFoodMatchCandidate> _finalizeSourceBucket(
    List<GlobalFoodMatchCandidate> candidates,
  ) {
    return (_dedupeCandidates(candidates)..sort((left, right) {
          final byRank = _exactAliasRank(left)
              .compareTo(_exactAliasRank(right));
          if (byRank != 0) {
            return byRank;
          }
          final byScore = right.score.compareTo(left.score);
          if (byScore != 0) {
            return byScore;
          }
          if (left.requiresPersistence != right.requiresPersistence) {
            return left.requiresPersistence ? 1 : -1;
          }
          return left.item.id.compareTo(right.item.id);
        }))
        .take(globalFoodReviewCandidateLimitPerSource)
        .toList(growable: false);
  }

  List<GlobalFoodMatchCandidate> _finalizeExternalBucket(
    List<GlobalFoodMatchCandidate> candidates,
  ) {
    return candidates
        .take(globalFoodReviewCandidateLimitPerSource)
        .toList(growable: false);
  }

  /// Asks the product search. A failed search counts as empty, like a failed
  /// catalog in [_findLocalMatches].
  Future<List<OffProductSearchResult>> _searchExternal(
    InventoryItem item,
    String? readableName,
  ) async {
    try {
      return await _externalCandidateSource.search(
        item,
        readableName: readableName,
      );
    } on Object catch (error, stackTrace) {
      log(
        'Product search failed for receipt line suggestions.',
        name: 'GlobalFoodItemMatcher',
        error: error,
        stackTrace: stackTrace,
      );
      return const <OffProductSearchResult>[];
    }
  }

  Future<List<GlobalFoodMatchCandidate>> _findLocalMatches({
    required LocalMatchInput localInput,
    required GlobalFoodMatcherQuery query,
  }) async {
    final repository = _globalFoodItemRepository;
    if (repository == null) {
      return const <GlobalFoodMatchCandidate>[];
    }

    try {
      final products = await repository.searchCandidates(
        normalizedName: query.normalizedName,
        normalizedStoreName: query.normalizedStoreName,
        barcode: query.barcode,
        foodFingerprint: query.foodFingerprint,
        searchTokens: query.searchTokens,
      );
      return _localCandidateMatcher.scoreCandidates(localInput, products);
    } on Object catch (error, stackTrace) {
      // A failed catalog must not hide the alias and Open Food Facts
      // suggestions, so this source counts as empty.
      log(
        'Catalog search failed for receipt line suggestions.',
        name: 'GlobalFoodItemMatcher',
        error: error,
        stackTrace: stackTrace,
      );
      return const <GlobalFoodMatchCandidate>[];
    }
  }
}
