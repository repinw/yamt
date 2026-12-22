import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:collection/collection.dart';
import 'package:yamt/core/data/encrypted_payload.dart';
import 'package:yamt/core/data/firestore_atomic_replace_service.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/core/data/sealed_document.dart';

/// A document of a [SealedCollection] after decryption.
typedef OpenedDocument = ({String id, Map<String, dynamic> data});

/// A Firestore collection whose documents are stored encrypted.
///
/// Every document holds an encrypted payload plus the [plaintextFields] that
/// queries need. See [sealDocument].
class SealedCollection {
  /// Creates the collection.
  const new(
    this.reference, {
    required this.cipher,
    this.plaintextFields = const <String>[],
  });

  /// The Firestore collection.
  final CollectionReference<Map<String, dynamic>> reference;

  /// The cipher of the documents.
  final PayloadCipher cipher;

  /// The fields that stay readable for queries.
  final List<String> plaintextFields;

  /// Encrypts [data] for the document [id].
  Future<Map<String, dynamic>> seal(String id, Map<String, dynamic> data) {
    return sealDocument(
      data,
      path: reference.doc(id).path,
      cipher: cipher,
      plaintextFields: plaintextFields,
    );
  }

  /// Encrypts every document of [documentsById].
  Future<Map<String, Map<String, dynamic>>> sealAll(
    Map<String, Map<String, dynamic>> documentsById,
  ) async {
    final sealed = await Future.wait(
      documentsById.entries.map((entry) => seal(entry.key, entry.value)),
    );
    return <String, Map<String, dynamic>>{
      for (final (index, id) in documentsById.keys.indexed) id: sealed[index],
    };
  }

  /// Decrypts [snapshot], or returns `null` for a missing document.
  Future<Map<String, dynamic>?> open(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) async {
    final data = snapshot.data();
    if (data == null) {
      return null;
    }
    return await openDocument(
      data,
      path: snapshot.reference.path,
      cipher: cipher,
    );
  }

  /// Decrypts every document of [snapshot].
  ///
  /// Throws if one document does not open. Leaving it out would make a later
  /// replace-all treat it as stale and delete it.
  Future<List<OpenedDocument>> openAll(
    QuerySnapshot<Map<String, dynamic>> snapshot,
  ) {
    return Future.wait(
      snapshot.docs.map((document) async {
        final data = await openDocument(
          document.data(),
          path: document.reference.path,
          cipher: cipher,
        );
        return (id: document.id, data: data);
      }),
    );
  }

  /// Changes the documents [ids] in one transaction, or in several beyond
  /// the limit of one: [change] gets the content of each as the server holds
  /// it and returns the content to write, or null to leave the document. One
  /// that is gone stays gone, and no other one is written. Returns the ids
  /// written.
  ///
  /// It waits for the server: keep it out of the queue of the local saves.
  /// Throws when a transaction fails, as it does offline; nothing is queued
  /// then.
  Future<Set<String>> updateEach(
    Iterable<String> ids,
    Map<String, dynamic>? Function(String id, Map<String, dynamic> current)
    change,
  ) async {
    final written = <String>{};
    for (final chunk in ids.slices(defaultMaxFirestoreTransactionWrites)) {
      final done = await reference.firestore.runTransaction((
        transaction,
      ) async {
        // A transaction reads everything before it writes.
        final next = <String, Map<String, dynamic>>{};
        for (final id in chunk) {
          final current = await open(await transaction.get(reference.doc(id)));
          final changed = current == null ? null : change(id, current);
          if (changed != null) next[id] = await seal(id, changed);
        }
        for (final MapEntry(key: id, value: data) in next.entries) {
          // Not a set, which would bring back a document deleted meanwhile.
          transaction.update(reference.doc(id), data);
        }
        return next.keys.toList();
      });
      written.addAll(done);
    }
    return written;
  }

  /// Throws a [StateError] if a stored document is not sealed.
  ///
  /// A replace-all deletes every document it does not know. Callers run this
  /// first, so a plaintext document that the app could not read is never
  /// deleted as stale.
  Future<void> ensureAllSealed() async {
    final snapshot = await reference.get();
    for (final document in snapshot.docs) {
      if (document.data()[encryptedPayloadField] is! String) {
        throw StateError('${document.reference.path} is not encrypted.');
      }
    }
  }
}
