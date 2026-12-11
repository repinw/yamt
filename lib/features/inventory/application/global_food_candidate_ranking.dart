import 'package:yamt/features/inventory/application/'
    'global_food_matcher_limits.dart';
import 'package:yamt/features/inventory/domain/global_food_match_candidate.dart';

const int _otherRank = 2;

/// Orders and trims the candidates of the matcher sources.
class GlobalFoodCandidateRanking {
  /// Creates an instance.
  const new();

  /// Dedupes and ranks the [localCandidates] and the [externalCandidates],
  /// drops external ones that an exact alias already names, and lists the
  /// local ones first.
  List<GlobalFoodMatchCandidate> finalize({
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
}
