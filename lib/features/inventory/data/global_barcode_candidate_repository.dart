import 'dart:developer' show log;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/provider/firebase_firestore_provider.dart';
import 'package:yamt/core/utils/barcode_utils.dart';
import 'package:yamt/core/utils/json_parsing_utils.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/inventory/data/global_catalog_created_by_field.dart';
import 'package:yamt/features/inventory/domain/global_barcode_candidate.dart';
import 'package:yamt/features/inventory/domain/global_food_item.dart';

part 'global_barcode_candidate_repository.g.dart';

const String _repositoryLogName = 'GlobalBarcodeCandidateRepository';
const String _usersCollection = 'users';
const String _candidatesCollection = 'global_barcode_candidates';
const String _votesCollection = 'global_barcode_candidate_votes';

/// The global barcode candidate repository provider.
@riverpod
GlobalBarcodeCandidateRepository globalBarcodeCandidateRepository(Ref ref) {
  final firestore = ref.watch(firebaseFirestoreProvider);
  final currentUserId = ref.watch(authStateChangesProvider).asData?.value?.uid;
  return GlobalBarcodeCandidateRepository(
    firestore: firestore,
    currentUserId: currentUserId,
  );
}

/// Reads and records which global food items users picked for a barcode.
class GlobalBarcodeCandidateRepository {
  /// Creates an instance. Without [_firestore] nothing is found or saved.
  const new({
    required this._firestore,
    required this._currentUserId,
    this._indexedReaderOverride,
  });

  final FirebaseFirestore? _firestore;
  final String? _currentUserId;
  final Future<List<GlobalBarcodeCandidate>> Function(
    String normalizedBarcode,
    int limit,
  )?
  _indexedReaderOverride;

  /// Read candidates.
  ///
  /// Throws when the candidates cannot be read, for example a Firestore
  /// `unavailable` error without a connection.
  Future<List<GlobalBarcodeCandidate>> readCandidates({
    required String barcode,
    int limit = 5,
  }) async {
    final firestore = _firestore;
    final normalizedBarcode = normalizeBarcode(barcode);
    if (firestore == null || normalizedBarcode.isEmpty) {
      return const <GlobalBarcodeCandidate>[];
    }

    final safeLimit = limit < 1 ? 1 : limit;
    try {
      final indexedReader = _indexedReaderOverride;
      if (indexedReader != null) {
        return await indexedReader(normalizedBarcode, safeLimit);
      }
      return await _readCandidatesWithIndex(
        firestore,
        normalizedBarcode: normalizedBarcode,
        limit: safeLimit,
      );
    } on FirebaseException catch (error, stackTrace) {
      // Without a connection the fallback query fails the same way.
      if (error.code == 'unavailable' || error.code == 'deadline-exceeded') {
        rethrow;
      }
      log(
        'Barcode candidate index missing, falling back to client-side sort.',
        name: _repositoryLogName,
        error: error,
        stackTrace: stackTrace,
      );
      return await _readCandidatesWithFallback(
        firestore,
        normalizedBarcode: normalizedBarcode,
        limit: safeLimit,
      );
    }
  }

  Future<List<GlobalBarcodeCandidate>> _readCandidatesWithIndex(
    FirebaseFirestore firestore, {
    required String normalizedBarcode,
    required int limit,
  }) async {
    final snapshot = await _candidateCollection(firestore)
        .where('barcode', isEqualTo: normalizedBarcode)
        .orderBy('unique_user_count', descending: true)
        .orderBy('selection_count', descending: true)
        .orderBy('completeness_score', descending: true)
        .orderBy('updated_at', descending: true)
        .limit(limit)
        .get();
    return _decodeCandidates(snapshot.docs);
  }

  Future<List<GlobalBarcodeCandidate>> _readCandidatesWithFallback(
    FirebaseFirestore firestore, {
    required String normalizedBarcode,
    required int limit,
  }) async {
    final snapshot = await _candidateCollection(firestore)
        .where('barcode', isEqualTo: normalizedBarcode)
        .limit(limit * 10)
        .get();
    final candidates = _decodeCandidates(snapshot.docs);
    return candidates.take(limit).toList(growable: false);
  }

  /// Record selection.
  Future<void> recordSelection({
    required String barcode,
    required GlobalFoodItem globalFoodItem,
    required DateTime selectedAt,
  }) async {
    final firestore = _firestore;
    final currentUserId = _currentUserId?.trim();
    final normalizedBarcode = normalizeBarcode(barcode);
    final globalFoodItemId = globalFoodItem.id.trim();
    if (firestore == null ||
        currentUserId == null ||
        currentUserId.isEmpty ||
        normalizedBarcode.isEmpty ||
        globalFoodItemId.isEmpty) {
      return;
    }

    final candidateId = buildGlobalBarcodeCandidateId(
      barcode: normalizedBarcode,
      globalFoodItemId: globalFoodItemId,
    );
    final selectedAtText = selectedAt.toIso8601String();
    final candidateRef = _candidateCollection(firestore).doc(candidateId);
    final voteRef = _userVoteDocument(
      firestore,
      userId: currentUserId,
      documentId: candidateId,
    );

    await firestore.runTransaction((transaction) async {
      final candidateSnapshot = await transaction.get(candidateRef);
      final voteSnapshot = await transaction.get(voteRef);
      final currentData = candidateSnapshot.data() ?? const <String, dynamic>{};
      final currentSelectionCount = readJsonPositiveInt(
        currentData['selection_count'],
      );
      final currentUniqueUserCount = readJsonPositiveInt(
        currentData['unique_user_count'],
      );
      final nextSelectionCount = (currentSelectionCount ?? 0) + 1;
      final nextUniqueUserCount =
          (currentUniqueUserCount ?? 0) + (voteSnapshot.exists ? 0 : 1);
      final createdAt =
          readJsonDateTime(currentData['created_at']) ?? selectedAt;
      final patchItem = globalFoodItem.copyWith(
        id: globalFoodItemId,
        barcode: normalizedBarcode,
      );
      final currentItemJson = readJsonMap(currentData['global_food_item']);
      final candidateItem = currentItemJson != null
          ? GlobalFoodItem.fromJson(currentItemJson)
                .copyWith(id: globalFoodItemId)
          : patchItem;
      final candidate = GlobalBarcodeCandidate(
        id: candidateId,
        barcode: normalizedBarcode,
        globalFoodItemId: globalFoodItemId,
        selectionCount: nextSelectionCount,
        uniqueUserCount: nextUniqueUserCount,
        completenessScore:
            readJsonNonNegativeInt(currentData['completeness_score']) ??
            computeGlobalBarcodeCandidateCompletenessScore(candidateItem),
        globalFoodItem: candidateItem,
        createdAt: createdAt,
        updatedAt: selectedAt,
      );

      if (candidateSnapshot.exists) {
        transaction.update(candidateRef, <String, dynamic>{
          'selection_count': nextSelectionCount,
          'unique_user_count': nextUniqueUserCount,
          'updated_at': selectedAtText,
        });
      } else {
        transaction.set(candidateRef, <String, dynamic>{
          ...candidate.toJson(),
          globalCatalogCreatedByField: currentUserId,
        });
      }
      transaction.set(voteRef, <String, dynamic>{
        'barcode': normalizedBarcode,
        'global_food_item_id': globalFoodItemId,
        'candidate_id': candidateId,
        'created_at': voteSnapshot.data()?['created_at'] ?? selectedAtText,
        'updated_at': selectedAtText,
      });
    });
  }

  CollectionReference<Map<String, dynamic>> _candidateCollection(
    FirebaseFirestore firestore,
  ) {
    return firestore.collection(_candidatesCollection);
  }

  DocumentReference<Map<String, dynamic>> _userVoteDocument(
    FirebaseFirestore firestore, {
    required String userId,
    required String documentId,
  }) {
    return firestore
        .collection(_usersCollection)
        .doc(userId)
        .collection(_votesCollection)
        .doc(documentId);
  }

  List<GlobalBarcodeCandidate> _decodeCandidates(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> documents,
  ) {
    final candidates = <GlobalBarcodeCandidate>[];
    for (var index = 0; index < documents.length; index++) {
      final json = Map<String, dynamic>.from(documents[index].data());
      if ((json['id'] as String?)?.trim().isEmpty ?? true) {
        json['id'] = documents[index].id;
      }
      try {
        candidates.add(GlobalBarcodeCandidate.fromJson(json));
      } on Object catch (error, stackTrace) {
        log(
          'Skipping corrupted barcode candidate at index $index.',
          name: _repositoryLogName,
          error: error,
          stackTrace: stackTrace,
        );
      }
    }
    candidates.sort(compareGlobalBarcodeCandidates);
    return candidates;
  }
}
