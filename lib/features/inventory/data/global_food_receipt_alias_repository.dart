import 'dart:developer' show log;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/provider/firebase_firestore_provider.dart';
import 'package:yamt/core/utils/store_name_normalizer.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/inventory/data/global_catalog_created_by_field.dart';
import 'package:yamt/features/inventory/data/global_food_receipt_alias_firestore_values.dart';
import 'package:yamt/features/inventory/data/global_food_receipt_alias_vote_writer.dart';
import 'package:yamt/features/inventory/data/read_documents_by_id.dart';
import 'package:yamt/features/inventory/domain/global_food_receipt_alias.dart';

part 'global_food_receipt_alias_repository.g.dart';

const String _repositoryLogName = 'GlobalFoodReceiptAliasRepository';

/// The global food receipt alias repository provider.
@Riverpod(keepAlive: true)
GlobalFoodReceiptAliasRepository globalFoodReceiptAliasRepository(Ref ref) {
  final firestore = ref.watch(firebaseFirestoreProvider);
  final currentUserId = ref.watch(authStateChangesProvider).asData?.value?.uid;
  return GlobalFoodReceiptAliasRepository(
    firestore: firestore,
    currentUserId: currentUserId,
  );
}

/// Persists store-specific OCR aliases that point to shared global items.
class GlobalFoodReceiptAliasRepository {
  /// Creates an instance. Without [_firestore] nothing is found or saved.
  new({required this._firestore, required this._currentUserId});

  final FirebaseFirestore? _firestore;

  /// The signed-in user, if any.
  final String? _currentUserId;
  Future<void> _writeBarrier = Future<void>.value();

  /// Search candidates.
  Future<List<GlobalFoodReceiptAlias>> searchCandidates({
    required String normalizedStoreName,
    required String normalizedReceiptName,
    int limit = 5,
  }) async {
    final firestore = _firestore;
    if (firestore == null ||
        normalizedStoreName.trim().isEmpty ||
        normalizedReceiptName.trim().isEmpty) {
      return const <GlobalFoodReceiptAlias>[];
    }

    try {
      final receiptSearchTokens = buildGlobalFoodReceiptAliasSearchTokens(
        normalizedReceiptName,
      );
      final lookupKey = buildGlobalFoodReceiptAliasLookupKey(
        normalizedStoreName: normalizedStoreName,
        normalizedReceiptName: normalizedReceiptName,
      );
      final documentsFuture = _queryCandidates(
        firestore,
        normalizedStoreName: normalizedStoreName,
        lookupKey: lookupKey,
        compactReceiptName: compactGlobalFoodReceiptAliasText(
          normalizedReceiptName,
        ),
        receiptSearchTokens: receiptSearchTokens,
        limit: limit,
      );
      final ownAliasIds = await _readOwnAliasIds(
        firestore,
        lookupKey: lookupKey,
      );
      return _decodeDocuments(await documentsFuture, ownAliasIds);
    } on Object catch (error, stackTrace) {
      log(
        'Failed to search global food receipt aliases.',
        name: _repositoryLogName,
        error: error,
        stackTrace: stackTrace,
      );
      return const <GlobalFoodReceiptAlias>[];
    }
  }

  /// Append all.
  Future<bool> appendAll(List<GlobalFoodReceiptAlias> aliases) {
    if (aliases.isEmpty) {
      return Future<bool>.value(true);
    }

    return _runExclusiveWrite(() async {
      final documentsById = <String, Map<String, dynamic>>{
        for (final alias in aliases) alias.id: _normalizeAlias(alias).toJson(),
      };
      final firestore = _firestore;
      if (firestore == null) {
        return false;
      }
      try {
        await saveReceiptAliasVotes(
          firestore,
          currentUserId: _currentUserId,
          documentsById: documentsById,
        );
        return true;
      } on Object catch (error, stackTrace) {
        log(
          'Failed to upsert global food receipt aliases.',
          name: _repositoryLogName,
          error: error,
          stackTrace: stackTrace,
        );
        return false;
      }
    });
  }

  Future<Map<String, Map<String, dynamic>>> _queryCandidates(
    FirebaseFirestore firestore, {
    required String normalizedStoreName,
    required String lookupKey,
    required String compactReceiptName,
    required List<String> receiptSearchTokens,
    required int limit,
  }) {
    final safeStoreName = normalizedStoreName.trim();
    final safeLookupKey = lookupKey.trim();
    final safeCompactReceiptName = compactReceiptName.trim();
    final safeReceiptSearchTokens = normalizeReceiptAliasQueryTokens(
      receiptSearchTokens,
    );
    if (safeStoreName.isEmpty ||
        (safeLookupKey.isEmpty &&
            safeCompactReceiptName.isEmpty &&
            safeReceiptSearchTokens.isEmpty)) {
      return Future.value(const <String, Map<String, dynamic>>{});
    }

    final safeLimit = limit < 1 ? 1 : limit;
    final collection = receiptAliasCollection(firestore);
    final queries = <Future<QuerySnapshot<Map<String, dynamic>>>>[
      if (safeLookupKey.isNotEmpty)
        collection
            .where('lookup_key', isEqualTo: safeLookupKey)
            .limit(safeLimit)
            .get(),
      if (safeCompactReceiptName.isNotEmpty)
        collection
            .where('normalized_store_name', isEqualTo: safeStoreName)
            .where('compact_receipt_name', isEqualTo: safeCompactReceiptName)
            .limit(safeLimit)
            .get(),
      if (safeReceiptSearchTokens.isNotEmpty)
        collection
            .where('normalized_store_name', isEqualTo: safeStoreName)
            .where(
              'receipt_search_tokens',
              arrayContainsAny: safeReceiptSearchTokens,
            )
            .limit(safeLimit)
            .get(),
    ];
    return readDocumentsById(queries);
  }

  /// Ids of the aliases with [lookupKey] that the current user saved before.
  Future<Set<String>> _readOwnAliasIds(
    FirebaseFirestore firestore, {
    required String lookupKey,
  }) async {
    final userId = _currentUserId?.trim();
    final safeLookupKey = lookupKey.trim();
    if (userId == null || userId.isEmpty || safeLookupKey.isEmpty) {
      return const <String>{};
    }
    try {
      final snapshot = await receiptAliasVoteCollection(
        firestore,
        userId,
      ).where('lookup_key', isEqualTo: safeLookupKey).get();
      return snapshot.docs.map((document) => document.id).toSet();
    } on Object catch (error, stackTrace) {
      log(
        'Failed to read own receipt alias votes.',
        name: _repositoryLogName,
        error: error,
        stackTrace: stackTrace,
      );
      return const <String>{};
    }
  }

  List<GlobalFoodReceiptAlias> _decodeDocuments(
    Map<String, Map<String, dynamic>> dataById,
    Set<String> ownAliasIds,
  ) {
    final currentUserId = _currentUserId;
    final aliases = <GlobalFoodReceiptAlias>[];
    var index = 0;
    for (final entry in dataById.entries) {
      final json = Map<String, dynamic>.from(entry.value);
      if ((json['id'] as String?)?.trim().isEmpty ?? true) {
        json['id'] = entry.key;
      }
      // Aliases from before the votes know their author only.
      final isOwnChoice =
          ownAliasIds.contains(entry.key) ||
          (currentUserId != null &&
              json[globalCatalogCreatedByField] == currentUserId);
      try {
        aliases.add(
          _normalizeAlias(GlobalFoodReceiptAlias.fromJson(json))
              .copyWith(isOwnChoice: isOwnChoice),
        );
      } on Object catch (error, stackTrace) {
        log(
          'Skipping corrupted global food receipt alias at index $index.',
          name: _repositoryLogName,
          error: error,
          stackTrace: stackTrace,
        );
      }
      index++;
    }

    aliases.sort((left, right) {
      final byUsers = right.uniqueUserCount.compareTo(left.uniqueUserCount);
      if (byUsers != 0) {
        return byUsers;
      }
      final byCount = right.selectionCount.compareTo(left.selectionCount);
      if (byCount != 0) {
        return byCount;
      }
      return right.updatedAt.compareTo(left.updatedAt);
    });
    return aliases;
  }

  GlobalFoodReceiptAlias _normalizeAlias(GlobalFoodReceiptAlias alias) {
    final storeName = normalizeStoreName(alias.storeName) ?? alias.storeName;
    final normalizedStoreName =
        normalizeGlobalFoodReceiptAliasStoreName(storeName) ??
        alias.normalizedStoreName;
    final receiptName = alias.receiptName.trim();
    final normalizedReceiptName =
        normalizeGlobalFoodReceiptObservedName(receiptName) ??
        alias.normalizedReceiptName;
    final globalFoodItem = alias.globalFoodItem.copyWith(
      id: alias.globalFoodItemId.trim(),
    );
    return alias.copyWith(
      id: buildGlobalFoodReceiptAliasId(
        normalizedStoreName: normalizedStoreName,
        normalizedReceiptName: normalizedReceiptName,
        globalFoodItemId: alias.globalFoodItemId,
      ),
      storeName: storeName,
      normalizedStoreName: normalizedStoreName,
      receiptName: receiptName,
      normalizedReceiptName: normalizedReceiptName,
      compactReceiptName: compactGlobalFoodReceiptAliasText(
        normalizedReceiptName,
      ),
      receiptSearchTokens: buildGlobalFoodReceiptAliasSearchTokens(receiptName),
      lookupKey: buildGlobalFoodReceiptAliasLookupKey(
        normalizedStoreName: normalizedStoreName,
        normalizedReceiptName: normalizedReceiptName,
      ),
      selectionCount: alias.selectionCount < 1 ? 1 : alias.selectionCount,
      globalFoodItem: globalFoodItem,
    );
  }

  Future<T> _runExclusiveWrite<T>(Future<T> Function() operation) {
    final queuedOperation = _writeBarrier.then((_) => operation());
    _writeBarrier = queuedOperation.then<void>(
      (_) {},
      onError: (Object error, StackTrace stackTrace) {},
    );
    return queuedOperation;
  }
}
