import 'dart:async';
import 'dart:developer' show log;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:yamt/core/data/firestore_offline_writes.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/data/own_serving_portion_document.dart';
import 'package:yamt/features/inventory/domain/'
    'global_food_serving_suggestion.dart';

/// How a read asks only the phone's own cache.
const servingCacheOnly = GetOptions(source: Source.cache);

/// How long the first read of a food that this phone never loaded waits for
/// the server, before it counts as a food never eaten (K123).
const servingFirstReadPatience = Duration(milliseconds: 500);

/// Lets [read] from the server fill the cache for the next time; what was
/// already read stays as it is.
Future<void> refreshServingCache(Future<Object?> read) async {
  try {
    await read;
  } on Object catch (error, stackTrace) {
    log(
      'Failed to refresh serving suggestions.',
      name: _logName,
      error: error,
      stackTrace: stackTrace,
    );
  }
}

const String _logName = 'FirestoreGlobalFoodServingSuggestionRepository';

/// The portions the user named for their foods. They share the collection of
/// what the user ate last time, told apart by their item key.
class FirestoreOwnServingPortions {
  /// Creates the store of the signed-in user's portions.
  const new({required this._firestore, required this._currentUserId});

  final FirebaseFirestore _firestore;
  final String? _currentUserId;

  /// Saves the portion [label] of [amount] of the food, in place of one of
  /// the same name.
  Future<void> save({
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
      _preference(currentUserId, itemKey),
      buildServingPreferenceData(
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
      logName: _logName,
    );
  }

  /// Deletes the portions the user named [label] for the food.
  Future<void> delete({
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
      logName: _logName,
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
          _preference(userId, portion.id),
    ];
  }

  /// The portions of the food, from the cache when it holds some.
  Future<List<ServingSizeSuggestion>> read({
    required String foodFingerprint,
  }) async {
    final cached = await readFrom(foodFingerprint, servingCacheOnly);
    final fromServer = readFrom(foodFingerprint);
    if (cached.isNotEmpty) {
      unawaited(refreshServingCache(fromServer));
      return cached;
    }
    // Without a connection the phone's own answer counts, also when it is
    // empty, such as after the last portion was deleted.
    return await fromServer
        .timeout(servingFirstReadPatience, onTimeout: () => cached)
        .onError<FirebaseException>(
          (_, _) => cached,
          test: (error) => error.code == 'unavailable',
        );
  }

  /// The portions of the food as [options] read them, smallest first.
  Future<List<ServingSizeSuggestion>> readFrom(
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
  ) =>
      _preferences(userId)
          .where('food_fingerprint', isEqualTo: foodFingerprint);

  CollectionReference<Map<String, dynamic>> _preferences(String userId) =>
      _firestore
          .collection('users')
          .doc(userId)
          .collection(servingPrefsCollection);

  DocumentReference<Map<String, dynamic>> _preference(
    String userId,
    String itemKey,
  ) => _preferences(userId).doc(itemKey);
}
