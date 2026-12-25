import 'dart:async';
import 'dart:developer' show log;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/data/firestore_own_serving_portions.dart';
import 'package:yamt/features/inventory/data/global_catalog_created_by_field.dart';
import 'package:yamt/features/inventory/data/own_serving_portion_document.dart';
import 'package:yamt/features/inventory/domain/'
    'global_food_serving_suggestion.dart';
import 'package:yamt/features/inventory/domain/'
    'global_food_serving_suggestion_repository_contract.dart';
import 'package:yamt/features/inventory/domain/inventory_parsing_utils.dart';

// Temporary compatibility, added in 3.4.1: the JSON defaults, unknown enum
// fallbacks, and flexible converters in this file go from 3.7.0 on, once a
// migration has re-saved the stored data in the strict shape.

const String _repositoryLogName =
    'FirestoreGlobalFoodServingSuggestionRepository';
const String _globalSuggestionsCollection = 'global_food_item_serving_sizes';
const String _votesCollection = 'global_food_item_serving_votes';

/// Defines firestore global food serving suggestion repository.
///
/// Reads answer from the local cache when the phone has loaded the food
/// before, also without a connection, and load from the server in the
/// background for the next time. Only a food the phone never loaded waits for
/// the server, and only briefly.
class FirestoreGlobalFoodServingSuggestionRepository
    implements GlobalFoodServingSuggestionRepository {
  /// The firestore global food serving suggestion repository.
  const new({required this._firestore, required this._currentUserId});

  final FirebaseFirestore _firestore;
  final String? _currentUserId;

  FirestoreOwnServingPortions get _ownPortions => FirestoreOwnServingPortions(
    firestore: _firestore,
    currentUserId: _currentUserId,
  );

  @override
  Future<GlobalFoodServingSuggestionSet> readSuggestions({
    required String foodFingerprint,
    String? globalFoodItemId,
    int limit = 5,
  }) async {
    final fingerprintKey = buildFingerprintServingItemKey(foodFingerprint);
    final globalKey = buildGlobalServingItemKey(globalFoodItemId);
    if (fingerprintKey == null && globalKey == null) {
      return const GlobalFoodServingSuggestionSet.empty();
    }

    try {
      final safeLimit = limit < 1 ? 1 : limit;
      Future<GlobalFoodServingSuggestionSet> fromServer() => _readFromServer(
        foodFingerprint: foodFingerprint,
        fingerprintKey: fingerprintKey,
        globalKey: globalKey,
        limit: safeLimit,
      );
      final cached = await _readFromCache(
        foodFingerprint: foodFingerprint,
        fingerprintKey: fingerprintKey,
        globalKey: globalKey,
        limit: safeLimit,
      );
      if (cached != null) {
        unawaited(refreshServingCache(fromServer()));
        return cached;
      }
      return await fromServer().timeout(
        servingFirstReadPatience,
        onTimeout: () => const GlobalFoodServingSuggestionSet.empty(),
      );
    } on Object catch (error, stackTrace) {
      log(
        'Failed to read serving suggestions.',
        name: _repositoryLogName,
        error: error,
        stackTrace: stackTrace,
      );
      return const GlobalFoodServingSuggestionSet.empty();
    }
  }

  @override
  Future<void> recordSelection({
    required String foodFingerprint,
    required double amount,
    required double totalAmount,
    required ConsumedUnit unit,
    required DateTime selectedAt,
    String? globalFoodItemId,
    String? label,
    bool share = true,
  }) async {
    final currentUserId = _currentUserId?.trim();
    if (currentUserId == null || currentUserId.isEmpty) {
      return;
    }

    final normalizedAmount = normalizeServingSuggestionAmount(amount);
    final normalizedTotal = normalizeServingSuggestionAmount(totalAmount);
    if (normalizedAmount <= 0 || normalizedTotal <= 0) {
      return;
    }
    final normalizedLabel = _readOptionalString(label);

    final fingerprintKey = buildFingerprintServingItemKey(foodFingerprint);
    final globalKey = buildGlobalServingItemKey(globalFoodItemId);
    if (fingerprintKey == null && globalKey == null) {
      return;
    }

    final nowText = selectedAt.toIso8601String();
    final preferences = [
      for (final itemKey in <String>{?fingerprintKey, ?globalKey})
        (
          document: _userDocument(
            userId: currentUserId,
            collectionName: servingPrefsCollection,
            documentId: itemKey,
          ),
          data: buildServingPreferenceData(
            itemKey: itemKey,
            globalFoodItemId: globalKey == null ? null : globalFoodItemId,
            foodFingerprint: foodFingerprint,
            amount: normalizedTotal,
            unit: unit,
            label: normalizedLabel,
            updatedAtText: nowText,
          ),
        ),
    ];

    final sharedKey = globalKey ?? fingerprintKey;
    // Plain writes, so the food is remembered offline too, where a
    // transaction fails. They reach the cache at once.
    await Future.wait([
      for (final (:document, :data) in preferences) document.set(data),
    ]);
    // A private food remembers the serving for its user only (#701).
    if (sharedKey == null || !share) return;

    final suggestionId = buildServingSuggestionDocumentId(
      itemKey: sharedKey,
      amount: normalizedAmount,
      unit: unit,
    );
    final suggestionRef = _globalCollection().doc(suggestionId);
    final voteRef = _userDocument(
      userId: currentUserId,
      collectionName: _votesCollection,
      documentId: suggestionId,
    );

    try {
      await _firestore.runTransaction((transaction) async {
        final suggestionSnapshot = await transaction.get(suggestionRef);
        final voteSnapshot = await transaction.get(voteRef);
        final currentData =
            suggestionSnapshot.data() ?? const <String, dynamic>{};
        final selectionCount = _readPositiveInt(currentData['selection_count']);
        final uniqueUserCount = _readPositiveInt(
          currentData['unique_user_count'],
        );
        final nextSelectionCount = (selectionCount ?? 0) + 1;
        final nextUniqueUserCount =
            (uniqueUserCount ?? 0) + (voteSnapshot.exists ? 0 : 1);
        final globalId = globalKey == null ? null : globalFoodItemId?.trim();
        transaction
          ..set(suggestionRef, <String, dynamic>{
            'id': suggestionId,
            'item_key': sharedKey,
            'global_food_item_id': globalId,
            'food_fingerprint': foodFingerprint.trim(),
            'amount': normalizedAmount,
            'unit': unit.jsonValue,
            // A name the user sees may be their own or one of the app, so it
            // is never shared; a name already stored stays.
            'label': _readOptionalString(currentData['label']),
            'selection_count': nextSelectionCount,
            'unique_user_count': nextUniqueUserCount,
            'created_at': currentData['created_at'] ?? nowText,
            'updated_at': nowText,
            ...globalCatalogCreatedBy(
              suggestionSnapshot.exists
                  ? currentData[globalCatalogCreatedByField]
                  : currentUserId,
            ),
          })
          ..set(voteRef, <String, dynamic>{
            'item_key': sharedKey,
            'suggestion_id': suggestionId,
            'global_food_item_id': globalId,
            'food_fingerprint': foodFingerprint.trim(),
            'amount': normalizedAmount,
            'unit': unit.jsonValue,
            'created_at': voteSnapshot.data()?['created_at'] ?? nowText,
            'updated_at': nowText,
          });
      });
    } on FirebaseException catch (error, stackTrace) {
      log(
        'Failed to record serving suggestion.',
        name: _repositoryLogName,
        error: error,
        stackTrace: stackTrace,
      );
      Error.throwWithStackTrace(error, stackTrace);
    }
  }

  @override
  Future<void> saveOwnPortion({
    required String foodFingerprint,
    required double amount,
    required ConsumedUnit unit,
    required String label,
    required DateTime savedAt,
    String? globalFoodItemId,
  }) => _ownPortions.save(
    foodFingerprint: foodFingerprint,
    amount: amount,
    unit: unit,
    label: label,
    savedAt: savedAt,
    globalFoodItemId: globalFoodItemId,
  );

  @override
  Future<void> deleteOwnPortion({
    required String foodFingerprint,
    required String label,
  }) => _ownPortions.delete(foodFingerprint: foodFingerprint, label: label);

  @override
  Future<List<ServingSizeSuggestion>> readOwnPortions({
    required String foodFingerprint,
  }) => _ownPortions.read(foodFingerprint: foodFingerprint);

  Future<GlobalFoodServingSuggestionSet> _readFromServer({
    required String foodFingerprint,
    required String? fingerprintKey,
    required String? globalKey,
    required int limit,
  }) async {
    final (preferences, shared, own) = await (
      Future.wait([
        for (final document in _preferenceDocuments(fingerprintKey, globalKey))
          document.get(),
      ]),
      _readSharedSuggestions(
        fingerprintKey: fingerprintKey,
        globalKey: globalKey,
        limit: limit,
      ),
      _ownPortions.readFrom(foodFingerprint),
    ).wait;
    return GlobalFoodServingSuggestionSet(
      personalSuggestion: _newestPreference(preferences),
      globalSuggestions: shared,
      ownPortions: own,
    );
  }

  /// What this phone already holds of a food, or null when it never loaded
  /// it: it holds no portion of it, and not every preference document of the
  /// food is in the cache.
  Future<GlobalFoodServingSuggestionSet?> _readFromCache({
    required String foodFingerprint,
    required String? fingerprintKey,
    required String? globalKey,
    required int limit,
  }) async {
    try {
      final (preferences, shared, own) = await (
        Future.wait([
          for (final document in _preferenceDocuments(
            fingerprintKey,
            globalKey,
          ))
            _readCachedDocument(document),
        ]),
        _readSharedSuggestions(
          fingerprintKey: fingerprintKey,
          globalKey: globalKey,
          limit: limit,
          options: servingCacheOnly,
        ),
        _ownPortions.readFrom(foodFingerprint, servingCacheOnly),
      ).wait;
      final personal = _newestPreference(preferences.nonNulls);
      final hasLoaded =
          personal != null ||
          shared.isNotEmpty ||
          own.isNotEmpty ||
          (preferences.isNotEmpty && !preferences.contains(null));
      return hasLoaded
          ? GlobalFoodServingSuggestionSet(
              personalSuggestion: personal,
              globalSuggestions: shared,
              ownPortions: own,
            )
          : null;
    } on Object catch (error, stackTrace) {
      log(
        'Failed to read cached serving suggestions.',
        name: _repositoryLogName,
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  /// The cached [document], which may be one that does not exist, or null
  /// when the cache does not know it.
  Future<DocumentSnapshot<Map<String, dynamic>>?> _readCachedDocument(
    DocumentReference<Map<String, dynamic>> document,
  ) async {
    try {
      return await document.get(servingCacheOnly);
    } on FirebaseException {
      return null;
    }
  }

  List<DocumentReference<Map<String, dynamic>>> _preferenceDocuments(
    String? fingerprintKey,
    String? globalKey,
  ) {
    final currentUserId = _currentUserId?.trim();
    if (currentUserId == null || currentUserId.isEmpty) {
      return const [];
    }
    return [
      for (final itemKey in <String>{?globalKey, ?fingerprintKey})
        _userDocument(
          userId: currentUserId,
          collectionName: servingPrefsCollection,
          documentId: itemKey,
        ),
    ];
  }

  ServingSizeSuggestion? _newestPreference(
    Iterable<DocumentSnapshot<Map<String, dynamic>>> snapshots,
  ) {
    Map<String, dynamic>? newestData;
    DateTime? newestUpdatedAt;
    for (final snapshot in snapshots) {
      final data = snapshot.data();
      if (data == null) {
        continue;
      }
      final updatedAt = _readDateTime(data['updated_at']) ?? DateTime(0);
      if (newestUpdatedAt == null || updatedAt.isAfter(newestUpdatedAt)) {
        newestUpdatedAt = updatedAt;
        newestData = data;
      }
    }
    if (newestData == null) {
      return null;
    }

    final amount = _readPositiveDouble(newestData['amount']);
    if (amount == null) {
      return null;
    }
    return ServingSizeSuggestion(
      amount: amount,
      unit: ConsumedUnit.fromJsonValue(newestData['unit'] as String?),
      label: _readOptionalString(newestData['label']),
    );
  }

  Future<List<GlobalFoodServingSuggestion>> _readSharedSuggestions({
    required String? fingerprintKey,
    required String? globalKey,
    required int limit,
    GetOptions? options,
  }) async {
    final itemKeys = <String>[
      ?globalKey,
      if (fingerprintKey != globalKey) ?fingerprintKey,
    ];
    if (itemKeys.isEmpty) {
      return const <GlobalFoodServingSuggestion>[];
    }

    final results = await Future.wait(
      itemKeys.map((itemKey) {
        return _readGlobalSuggestions(
          itemKey: itemKey,
          limit: limit,
          options: options,
        );
      }),
    );
    final suggestions = <GlobalFoodServingSuggestion>[
      for (final result in results) ...result,
    ];
    return _dedupeSharedSuggestions(suggestions, limit);
  }

  Future<List<GlobalFoodServingSuggestion>> _readGlobalSuggestions({
    required String itemKey,
    required int limit,
    GetOptions? options,
  }) async {
    final snapshot = await _globalCollection()
        .where('item_key', isEqualTo: itemKey)
        .orderBy('unique_user_count', descending: true)
        .orderBy('selection_count', descending: true)
        .orderBy('updated_at', descending: true)
        .limit(limit)
        .get(options);

    final suggestions = <GlobalFoodServingSuggestion>[];
    for (var index = 0; index < snapshot.docs.length; index++) {
      final document = snapshot.docs[index];
      final data = Map<String, dynamic>.from(document.data());
      if ((data['id'] as String?)?.trim().isEmpty ?? true) {
        data['id'] = document.id;
      }
      try {
        suggestions.add(GlobalFoodServingSuggestion.fromJson(data));
      } on Object catch (error, stackTrace) {
        log(
          'Skipping corrupted serving suggestion at index $index.',
          name: _repositoryLogName,
          error: error,
          stackTrace: stackTrace,
        );
      }
    }

    suggestions.sort(compareServingSuggestions);
    if (suggestions.length <= limit) {
      return suggestions;
    }
    return suggestions.take(limit).toList(growable: false);
  }

  List<GlobalFoodServingSuggestion> _dedupeSharedSuggestions(
    List<GlobalFoodServingSuggestion> suggestions,
    int limit,
  ) {
    suggestions.sort(compareServingSuggestions);
    final indexByValue = <String, int>{};
    final deduped = <GlobalFoodServingSuggestion>[];
    for (final suggestion in suggestions) {
      final key = _suggestionValueKey(suggestion);
      final existingIndex = indexByValue[key];
      if (existingIndex != null) {
        final existing = deduped[existingIndex];
        if (existing.label == null && suggestion.label != null) {
          deduped[existingIndex] = existing.copyWith(label: suggestion.label);
        }
        continue;
      }
      if (deduped.length == limit) {
        continue;
      }
      indexByValue[key] = deduped.length;
      deduped.add(suggestion);
    }
    return deduped;
  }

  String _suggestionValueKey(GlobalFoodServingSuggestion suggestion) {
    return '${suggestion.unit.jsonValue}:'
        '${buildServingSuggestionAmountKey(suggestion.amount)}';
  }

  CollectionReference<Map<String, dynamic>> _globalCollection() {
    return _firestore.collection(_globalSuggestionsCollection);
  }

  DocumentReference<Map<String, dynamic>> _userDocument({
    required String userId,
    required String collectionName,
    required String documentId,
  }) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection(collectionName)
        .doc(documentId);
  }
}

int? _readPositiveInt(Object? value) {
  return readPositiveInt(value);
}

double? _readPositiveDouble(Object? value) {
  final parsed = readPositiveDouble(value);
  if (parsed == null) {
    return null;
  }
  return normalizeServingSuggestionAmount(parsed);
}

DateTime? _readDateTime(Object? value) {
  return readDateTime(value);
}

String? _readOptionalString(Object? value) {
  if (value is! String) {
    return null;
  }
  final trimmed = value.trim();
  if (trimmed.isEmpty) {
    return null;
  }
  return trimmed;
}
