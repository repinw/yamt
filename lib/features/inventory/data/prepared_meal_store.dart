import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:yamt/core/data/firestore_offline_writes.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/core/data/sealed_collection.dart';
import 'package:yamt/features/inventory/data/sealed_household_document_writes.dart';

const String _storeLogName = 'FirestorePreparedMealStore';
const String _householdsCollection = 'households';
const String _preparedMealsCollection = 'prepared_meals';

/// Defines prepared meal document.
class PreparedMealDocument {
  /// The prepared meal document.
  const new({required this.id, required this.data});

  /// The id.
  final String id;

  /// The data.
  final Map<String, dynamic> data;
}

/// Defines prepared meal store.
abstract interface class PreparedMealStore {
  /// Read all.
  Future<List<PreparedMealDocument>> readAll({required String householdId});

  /// Reads all from the local cache, and from the server only when the
  /// cache read fails.
  Future<List<PreparedMealDocument>> readAllLocal({
    required String householdId,
  });

  /// Watch all.
  Stream<List<PreparedMealDocument>> watchAll({required String householdId});

  /// Writes the meal [id] with [data], sealed, without waiting for the
  /// server. Other meals stay untouched.
  Future<bool> save({
    required String householdId,
    required String id,
    required Map<String, dynamic> data,
  });

  /// Deletes the meal [id] without waiting for the server.
  Future<bool> delete({required String householdId, required String id});
}

/// Changes one stored meal in a transaction.
abstract interface class PreparedMealUpdateStore {
  /// Changes the meal [id] in a transaction: [change] gets its data from the
  /// server and returns what to write, or `null` to write nothing. Returns
  /// whether the meal was written; one that is gone stays gone. Throws when
  /// the transaction fails, as it does offline.
  Future<bool> update({
    required String householdId,
    required String id,
    required Map<String, dynamic>? Function(Map<String, dynamic> current)
    change,
  });
}

/// Stores prepared meals encrypted with the household key [_cipher].
class FirestorePreparedMealStore
    with SealedHouseholdDocumentWrites
    implements PreparedMealStore, PreparedMealUpdateStore {
  /// The firestore prepared meal store.
  const new({required this._firestore, required this._cipher});

  final FirebaseFirestore _firestore;
  final PayloadCipher _cipher;

  @override
  Future<List<PreparedMealDocument>> readAll({
    required String householdId,
  }) async {
    final collection = householdCollection(householdId);
    return _mapDocuments(
      await collection.openAll(await collection.reference.get()),
    );
  }

  @override
  Future<List<PreparedMealDocument>> readAllLocal({
    required String householdId,
  }) async {
    final collection = householdCollection(householdId);
    return _mapDocuments(
      await collection.openAll(await readQueryLocalFirst(collection.reference)),
    );
  }

  @override
  Stream<List<PreparedMealDocument>> watchAll({required String householdId}) {
    final collection = householdCollection(householdId);
    return collection.reference.snapshots().asyncMap(
      (snapshot) async => _mapDocuments(await collection.openAll(snapshot)),
    );
  }

  @override
  String get writeLogName => _storeLogName;

  @override
  SealedCollection householdCollection(String householdId) {
    return SealedCollection(
      _firestore
          .collection(_householdsCollection)
          .doc(householdId)
          .collection(_preparedMealsCollection),
      cipher: _cipher,
    );
  }

  List<PreparedMealDocument> _mapDocuments(List<OpenedDocument> documents) {
    return documents
        .map(
          (document) =>
              PreparedMealDocument(id: document.id, data: document.data),
        )
        .toList(growable: false);
  }
}
