import 'dart:developer' show log;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/provider/firebase_firestore_provider.dart';
import 'package:yamt/core/utils/barcode_utils.dart';
import 'package:yamt/core/utils/store_name_normalizer.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/inventory/data/global_catalog_created_by_field.dart';
import 'package:yamt/features/inventory/data/global_food_item_update_data.dart';
import 'package:yamt/features/inventory/data/read_documents_by_id.dart';
import 'package:yamt/features/inventory/domain/global_food_item.dart';
import 'package:yamt/features/inventory/domain/global_food_item_patch.dart';

part 'global_food_item_repository.g.dart';

const String _repositoryLogName = 'GlobalFoodItemRepository';
const String _globalFoodItemsCollection = 'global_food_items';

/// Global food item repository.
@riverpod
GlobalFoodItemRepository globalFoodItemRepository(Ref ref) {
  final firestore = ref.watch(firebaseFirestoreProvider);
  final currentUserId = ref.watch(authStateChangesProvider).asData?.value?.uid;
  return GlobalFoodItemRepository(
    firestore: firestore,
    currentUserId: currentUserId,
  );
}

/// Persists canonical global food items.
class GlobalFoodItemRepository {
  /// Creates an instance. Without [_firestore] nothing is found or saved.
  new({required this._firestore, required this._currentUserId});

  final FirebaseFirestore? _firestore;

  /// The author of new items.
  final String? _currentUserId;
  Future<void> _writeBarrier = Future<void>.value();

  /// Search candidates.
  Future<List<GlobalFoodItem>> searchCandidates({
    String? normalizedName,
    String? normalizedStoreName,
    String? barcode,
    String? foodFingerprint,
    List<String> searchTokens = const <String>[],
    int limit = 20,
  }) async {
    final normalizedBarcode = normalizeBarcode(barcode ?? '');
    final hasQuery =
        (normalizedName?.trim().isNotEmpty ?? false) ||
        (normalizedStoreName?.trim().isNotEmpty ?? false) ||
        normalizedBarcode.isNotEmpty ||
        (foodFingerprint?.trim().isNotEmpty ?? false) ||
        searchTokens.any((token) => token.trim().isNotEmpty);
    final firestore = _firestore;
    if (!hasQuery || firestore == null) {
      return const <GlobalFoodItem>[];
    }

    try {
      final documents = await _queryCandidates(
        firestore.collection(_globalFoodItemsCollection),
        normalizedName: _trimmedOrNull(normalizedName),
        normalizedStoreName: _trimmedOrNull(normalizedStoreName),
        barcode: _trimmedOrNull(normalizedBarcode),
        foodFingerprint: _trimmedOrNull(foodFingerprint),
        searchTokens: _queryTokens(searchTokens),
        limit: limit < 1 ? 1 : limit,
      );
      return _decodeDocuments(documents);
    } on Object catch (error, stackTrace) {
      log(
        'Failed to search global food items.',
        name: _repositoryLogName,
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Append all.
  Future<bool> appendAll(List<GlobalFoodItem> items) {
    if (items.isEmpty) {
      return Future<bool>.value(true);
    }
    return _runExclusiveWrite(() async {
      final documentsById = <String, Map<String, dynamic>>{
        for (final item in items) item.id: _normalizeItem(item).toJson(),
      };
      final firestore = _firestore;
      if (firestore == null) {
        return false;
      }
      try {
        await _upsertDocuments(firestore, documentsById);
        return true;
      } on Object catch (error, stackTrace) {
        log(
          'Failed to upsert global food items.',
          name: _repositoryLogName,
          error: error,
          stackTrace: stackTrace,
        );
        return false;
      }
    });
  }

  Future<Map<String, Map<String, dynamic>>> _queryCandidates(
    CollectionReference<Map<String, dynamic>> collection, {
    required String? normalizedName,
    required String? normalizedStoreName,
    required String? barcode,
    required String? foodFingerprint,
    required List<String> searchTokens,
    required int limit,
  }) {
    final queries = <Future<QuerySnapshot<Map<String, dynamic>>>>[
      if (normalizedName != null)
        collection
            .where('normalized_name', isEqualTo: normalizedName)
            .limit(limit)
            .get(),
      if (normalizedStoreName != null)
        collection
            .where('normalized_store_name', isEqualTo: normalizedStoreName)
            .limit(limit)
            .get(),
      if (barcode != null)
        collection.where('barcode', isEqualTo: barcode).limit(limit).get(),
      if (foodFingerprint != null)
        collection
            .where('food_fingerprint', isEqualTo: foodFingerprint)
            .limit(limit)
            .get(),
      if (searchTokens.isNotEmpty)
        collection
            .where('search_tokens', arrayContainsAny: searchTokens)
            .limit(limit)
            .get(),
    ];
    return readDocumentsById(queries);
  }

  Future<void> _upsertDocuments(
    FirebaseFirestore firestore,
    Map<String, Map<String, dynamic>> documentsById,
  ) async {
    final collection = firestore.collection(_globalFoodItemsCollection);
    for (final entry in documentsById.entries) {
      await firestore.runTransaction((transaction) async {
        final reference = collection.doc(entry.key);
        final nextDocument = compactGlobalFoodItemMap(entry.value);
        final snapshot = await transaction.get(reference);
        if (!snapshot.exists) {
          transaction.set(reference, <String, dynamic>{
            ...nextDocument,
            ...globalCatalogCreatedBy(_currentUserId),
          });
          return;
        }

        final currentData = snapshot.data() ?? const <String, dynamic>{};
        final currentItem = GlobalFoodItem.fromJson(currentData);
        final patchItem = GlobalFoodItem.fromJson(nextDocument);
        final mergedItem = mergeGlobalFoodItemPatch(
          currentItem: currentItem,
          patchItem: patchItem,
          updatedAt:
              DateTime.tryParse(nextDocument['updated_at'] as String? ?? '') ??
              patchItem.updatedAt,
        );
        transaction.update(
          reference,
          buildGlobalFoodItemUpdateData(
            currentData: currentData,
            mergedData: compactGlobalFoodItemMap(mergedItem.toJson()),
          ),
        );
      });
    }
  }

  List<GlobalFoodItem> _decodeDocuments(
    Map<String, Map<String, dynamic>> dataById,
  ) {
    final items = <GlobalFoodItem>[];
    var index = 0;
    for (final entry in dataById.entries) {
      final json = Map<String, dynamic>.from(entry.value);
      if ((json['id'] as String?)?.trim().isEmpty ?? true) {
        json['id'] = entry.key;
      }
      try {
        items.add(_normalizeItem(GlobalFoodItem.fromJson(json)));
      } on Object catch (error, stackTrace) {
        log(
          'Skipping corrupted global food item at index $index.',
          name: _repositoryLogName,
          error: error,
          stackTrace: stackTrace,
        );
      }
      index++;
    }
    return items;
  }

  GlobalFoodItem _normalizeItem(GlobalFoodItem item) {
    final name = item.name.trim();
    final brand = _trimmedOrNull(item.brand);
    final category = _trimmedOrNull(item.category);
    final storeName = _trimmedOrNull(normalizeStoreName(item.storeName));
    final normalizedName = normalizeGlobalFoodText(name);
    final normalizedBrand = normalizeGlobalFoodText(brand ?? '');
    final normalizedStoreName = normalizeGlobalFoodText(storeName ?? '');
    return item.copyWith(
      name: name,
      brand: brand,
      category: category,
      storeName: storeName,
      foodFingerprint: item.resolvedFoodFingerprint,
      normalizedName: normalizedName,
      normalizedBrand: normalizedBrand.isEmpty ? null : normalizedBrand,
      normalizedStoreName: normalizedStoreName.isEmpty
          ? null
          : normalizedStoreName,
      searchTokens: buildGlobalFoodSearchTokens(
        name: name,
        brand: brand,
        category: category,
      ),
      barcode: item.normalizedBarcode,
    );
  }

  String? _trimmedOrNull(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return null;
    }
    return trimmed;
  }

  List<String> _queryTokens(List<String> tokens) {
    final normalized = <String>{};
    for (final token in tokens) {
      final trimmed = _trimmedOrNull(token);
      if (trimmed == null ||
          trimmed.length < 2 ||
          RegExp(r'^\d+$').hasMatch(trimmed)) {
        continue;
      }
      normalized.add(trimmed);
      if (normalized.length == 10) {
        break;
      }
    }
    return normalized.toList(growable: false);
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
