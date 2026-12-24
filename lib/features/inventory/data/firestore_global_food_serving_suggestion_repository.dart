import 'dart:async';
import 'dart:developer' show log;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:yamt/core/data/firestore_offline_writes.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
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
const String _prefsCollection = 'global_food_item_serving_prefs';
const String _votesCollection = 'global_food_item_serving_votes';
const _fromCache = GetOptions(source: Source.cache);

/// How long the first read of a food that this phone never loaded waits for
/// the server, before it counts as a food never eaten (K123).
const _firstReadPatience = Duration(milliseconds: 500);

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
        unawaited(_refreshCache(fromServer()));
        return cached;
      }
      return await fromServer().timeout(
        _firstReadPatience,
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
            collectionName: _prefsCollection,
            documentId: itemKey,
          ),
          data: _buildPreferenceData(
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
  }) async {
    final currentUserId = _currentUserId?.trim();
    if (currentUserId == null || currentUserId.isEmpty) {
      throw StateError('No user is signed in.');
    }
    final fingerprintKey = buildFingerprintServingItemKey(foodFingerprint);
    final normalizedAmount = normalizeServingSuggestionAmount(amount);
    final normalizedLabel = label.trim();
    if (fingerprintKey == null ||
        normalizedAmount <= 0 ||
        normalizedLabel.isEmpty) {
      throw ArgumentError('A portion needs a food, a weight, and a name.');
    }

    final itemKey = buildOwnServingPortionKey(
      fingerprintKey: fingerprintKey,
      amount: normalizedAmount,
      unit: unit,
      label: normalizedLabel,
    );
    final batch = _firestore.batch();
    for (final portion in await _ownPortionsNamed(
      currentUserId,
      foodFingerprint,
      normalizedLabel,
    )) {
      // The new portion may sit under the key of the old one; then the write
      // below replaces it.
      if (portion.id != itemKey) batch.delete(portion);
    }
    batch.set(
      _userDocument(
        userId: currentUserId,
        collectionName: _prefsCollection,
        documentId: itemKey,
      ),
      _buildPreferenceData(
        itemKey: itemKey,
        globalFoodItemId: buildGlobalServingItemKey(globalFoodItemId) == null
            ? null
            : globalFoodItemId,
        foodFingerprint: foodFingerprint,
        amount: normalizedAmount,
        unit: unit,
        label: normalizedLabel,
        updatedAtText: savedAt.toIso8601String(),
      ),
    );
    // Offline the server only answers later, so the page does not wait.
    commitBatchInBackground(
      batch,
      failureMessage: 'Failed to save the portion $itemKey.',
      logName: _repositoryLogName,
    );
  }

  @override
  Future<void> deleteOwnPortion({
    required String foodFingerprint,
    required String label,
  }) async {
    final currentUserId = _currentUserId?.trim();
    if (currentUserId == null || currentUserId.isEmpty) {
      throw StateError('No user is signed in.');
    }
    final batch = _firestore.batch();
    for (final portion in await _ownPortionsNamed(
      currentUserId,
      foodFingerprint,
      label,
    )) {
      batch.delete(portion);
    }
    commitBatchInBackground(
      batch,
      failureMessage: 'Failed to delete a portion.',
      logName: _repositoryLogName,
    );
  }

  /// The documents of the portions the user named [label] for the food. The
  /// page read these portions when it opened, so the cache holds them and a
  /// change also works offline.
  Future<List<DocumentReference<Map<String, dynamic>>>> _ownPortionsNamed(
    String userId,
    String foodFingerprint,
    String label,
  ) async {
    final saved = await readQueryLocalFirst(
      _ownPortionQuery(userId, foodFingerprint.trim()),
    );
    final name = label.trim().toLowerCase();
    return [
      for (final portion in saved.docs)
        if (isOwnServingPortionKey(portion.id) &&
            (portion.data()['label'] as String?)?.trim().toLowerCase() == name)
          _userDocument(
            userId: userId,
            collectionName: _prefsCollection,
            documentId: portion.id,
          ),
    ];
  }

  @override
  Future<List<ServingSizeSuggestion>> readOwnPortions({
    required String foodFingerprint,
  }) async {
    final cached = await _readOwnPortions(foodFingerprint, _fromCache);
    final fromServer = _readOwnPortions(foodFingerprint);
    if (cached.isNotEmpty) {
      unawaited(_refreshCache(fromServer));
      return cached;
    }
    // Without a connection the phone's own answer counts, also when it is
    // empty, such as after the last portion was deleted.
    return await fromServer
        .timeout(_firstReadPatience, onTimeout: () => cached)
        .onError<FirebaseException>(
          (_, _) => cached,
          test: (error) => error.code == 'unavailable',
        );
  }

  Future<List<ServingSizeSuggestion>> _readOwnPortions(
    String foodFingerprint, [
    GetOptions? options,
  ]) async {
    final currentUserId = _currentUserId?.trim();
    final fingerprint = foodFingerprint.trim();
    if (currentUserId == null || currentUserId.isEmpty || fingerprint.isEmpty) {
      return const <ServingSizeSuggestion>[];
    }

    final snapshot = await _ownPortionQuery(
      currentUserId,
      fingerprint,
    ).get(options);
    final portions = [
      for (final document in snapshot.docs)
        if (isOwnServingPortionKey(document.id))
          ownServingPortionFromData(document.data()),
    ];
    return portions..sort((a, b) => a.amount.compareTo(b.amount));
  }

  /// The portions the user named for the food. The same collection holds
  /// what was eaten last time, told apart by its item key.
  Query<Map<String, dynamic>> _ownPortionQuery(
    String userId,
    String foodFingerprint,
  ) => _firestore
      .collection('users')
      .doc(userId)
      .collection(_prefsCollection)
      .where('food_fingerprint', isEqualTo: foodFingerprint);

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
      _readOwnPortions(foodFingerprint),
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
          options: _fromCache,
        ),
        _readOwnPortions(foodFingerprint, _fromCache),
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
      return await document.get(_fromCache);
    } on FirebaseException {
      return null;
    }
  }

  /// Lets [read] from the server fill the cache for the next time; what was
  /// already read stays as it is.
  Future<void> _refreshCache(Future<Object?> read) async {
    try {
      await read;
    } on Object catch (error, stackTrace) {
      log(
        'Failed to refresh serving suggestions.',
        name: _repositoryLogName,
        error: error,
        stackTrace: stackTrace,
      );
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
          collectionName: _prefsCollection,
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

  Map<String, dynamic> _buildPreferenceData({
    required String itemKey,
    required String foodFingerprint,
    required double amount,
    required ConsumedUnit unit,
    required String updatedAtText,
    String? globalFoodItemId,
    String? label,
  }) {
    return <String, dynamic>{
      'item_key': itemKey,
      'global_food_item_id': globalFoodItemId?.trim(),
      'food_fingerprint': foodFingerprint.trim(),
      'amount': amount,
      'unit': unit.jsonValue,
      'label': label,
      'updated_at': updatedAtText,
    };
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
