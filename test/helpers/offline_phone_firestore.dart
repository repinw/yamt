// A Firestore that behaves like the one on a phone that lost its connection.
//
// It holds two fake databases: the [server], and the phone's own [cache] (its
// disk: it stays when a test closes the app and opens it again). The rules
// follow the Firestore SDK:
//
// - Online, a read without a source goes to the server, and every document it
//   returns lands in the cache. A read with `Source.cache` answers from the
//   cache only; a document that the cache does not hold fails, a query
//   answers with what the cache holds.
// - Offline ([OfflinePhoneMode.failing]) a read without a source fails with
//   `unavailable`; offline ([OfflinePhoneMode.hanging]) it never answers.
// - A write reaches the cache at once. Its future completes online only; it
//   never completes offline, and the write is never sent.
// - A transaction needs the server: offline it fails.
//
// Only what the serving repository uses is built: collections, documents,
// `where`, `orderBy`, `limit`, `get`, `set`, batches and transactions.
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

/// How the phone is connected.
enum OfflinePhoneMode {
  /// The server answers.
  online,

  /// Without a source, a read fails at once ("unavailable").
  failing,

  /// Without a source, a read never answers.
  hanging,
}

/// The Firestore of a phone. See the library comment.
class OfflinePhoneFirestore extends Fake implements FirebaseFirestore {
  /// A phone with an empty cache, [mode] online.
  new({FakeFirebaseFirestore? server, FakeFirebaseFirestore? cache})
    : server = server ?? FakeFirebaseFirestore(),
      cache = cache ?? FakeFirebaseFirestore();

  /// The backend.
  final FakeFirebaseFirestore server;

  /// The phone's cache: what it has loaded or written.
  final FakeFirebaseFirestore cache;

  /// How the phone is connected now.
  OfflinePhoneMode mode = OfflinePhoneMode.online;

  final List<Future<void> Function()> _pendingWrites = [];

  /// The phone gets its connection back: writes that were made offline reach
  /// the server now, in order, and their futures complete.
  Future<void> goOnline() async {
    mode = OfflinePhoneMode.online;
    final pending = [..._pendingWrites];
    _pendingWrites.clear();
    for (final send in pending) {
      await send();
    }
  }

  /// When set, a read of one document from the cache fails with this code
  /// (such as `permission-denied`) in place of the cache's own answer.
  String? cacheDocumentErrorCode;

  /// How many reads without a source were started while not online.
  int serverReadsWhileOffline = 0;

  /// Whether the server answers.
  bool get isOnline => mode == OfflinePhoneMode.online;

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      _Collection(this, server.collection(path), cache.collection(path));

  @override
  WriteBatch batch() => _Batch(this);

  @override
  Future<T> runTransaction<T>(
    TransactionHandler<T> transactionHandler, {
    Duration timeout = const Duration(seconds: 30),
    int maxAttempts = 5,
  }) async {
    if (!isOnline) {
      throw FirebaseException(plugin: 'cloud_firestore', code: 'unavailable');
    }
    return await server.runTransaction(
      transactionHandler,
      timeout: timeout,
      maxAttempts: maxAttempts,
    );
  }

  /// Copies [documents] of the server into the cache, as a read does.
  Future<void> _cacheDocuments(
    Iterable<QueryDocumentSnapshot<Map<String, dynamic>>> documents,
  ) async {
    for (final document in documents) {
      await cache.doc(document.reference.path).set(document.data());
    }
  }

  /// What a read without a source does while the phone is not online.
  Future<Never> _offlineRead() {
    serverReadsWhileOffline += 1;
    if (mode == OfflinePhoneMode.hanging) {
      return Completer<Never>().future;
    }
    throw FirebaseException(plugin: 'cloud_firestore', code: 'unavailable');
  }
}

// ignore: subtype_of_sealed_class, a fake query of the offline phone.
class _Query extends Fake implements Query<Map<String, dynamic>> {
  new(this.phone, this.server, this.cache);

  final OfflinePhoneFirestore phone;
  final Query<Map<String, dynamic>> server;
  final Query<Map<String, dynamic>> cache;

  @override
  Query<Map<String, dynamic>> where(
    Object field, {
    Object? isEqualTo,
    Object? isNotEqualTo,
    Object? isLessThan,
    Object? isLessThanOrEqualTo,
    Object? isGreaterThan,
    Object? isGreaterThanOrEqualTo,
    Object? arrayContains,
    Iterable<Object?>? arrayContainsAny,
    Iterable<Object?>? whereIn,
    Iterable<Object?>? whereNotIn,
    bool? isNull,
  }) {
    Query<Map<String, dynamic>> apply(Query<Map<String, dynamic>> query) =>
        query.where(
          field,
          isEqualTo: isEqualTo,
          isNotEqualTo: isNotEqualTo,
          isLessThan: isLessThan,
          isLessThanOrEqualTo: isLessThanOrEqualTo,
          isGreaterThan: isGreaterThan,
          isGreaterThanOrEqualTo: isGreaterThanOrEqualTo,
          arrayContains: arrayContains,
          arrayContainsAny: arrayContainsAny,
          whereIn: whereIn,
          whereNotIn: whereNotIn,
          isNull: isNull,
        );
    return _Query(phone, apply(server), apply(cache));
  }

  @override
  Query<Map<String, dynamic>> orderBy(
    Object field, {
    bool descending = false,
  }) => _Query(
    phone,
    server.orderBy(field, descending: descending),
    cache.orderBy(field, descending: descending),
  );

  @override
  Query<Map<String, dynamic>> limit(int limit) =>
      _Query(phone, server.limit(limit), cache.limit(limit));

  @override
  Future<QuerySnapshot<Map<String, dynamic>>> get([GetOptions? options]) async {
    if (options?.source == Source.cache) {
      return await cache.get();
    }
    if (!phone.isOnline) {
      return await phone._offlineRead();
    }
    final snapshot = await server.get();
    await phone._cacheDocuments(snapshot.docs);
    // A server answer for a query also tells the cache which documents of the
    // query are gone (deleted elsewhere), unless this phone still holds
    // writes the server has not seen.
    if (phone._pendingWrites.isEmpty) {
      final onServer = {for (final doc in snapshot.docs) doc.id};
      for (final doc in (await cache.get()).docs) {
        if (!onServer.contains(doc.id)) await doc.reference.delete();
      }
    }
    return snapshot;
  }
}

// ignore: subtype_of_sealed_class, a fake collection of the offline phone.
class _Collection extends _Query
    implements CollectionReference<Map<String, dynamic>> {
  new(
    super.phone,
    CollectionReference<Map<String, dynamic>> super.server,
    CollectionReference<Map<String, dynamic>> super.cache,
  );

  CollectionReference<Map<String, dynamic>> get _server =>
      server as CollectionReference<Map<String, dynamic>>;
  CollectionReference<Map<String, dynamic>> get _cache =>
      cache as CollectionReference<Map<String, dynamic>>;

  @override
  String get id => _server.id;

  @override
  String get path => _server.path;

  @override
  DocumentReference<Map<String, dynamic>> doc([String? path]) {
    final serverDoc = _server.doc(path);
    return _Document(phone, serverDoc, _cache.doc(serverDoc.id));
  }
}

// ignore: subtype_of_sealed_class, a fake document of the offline phone.
class _Document extends Fake
    implements DocumentReference<Map<String, dynamic>> {
  new(this.phone, this.server, this.cache);

  final OfflinePhoneFirestore phone;
  final DocumentReference<Map<String, dynamic>> server;
  final DocumentReference<Map<String, dynamic>> cache;

  @override
  String get id => server.id;

  @override
  String get path => server.path;

  @override
  CollectionReference<Map<String, dynamic>> collection(String collectionPath) =>
      _Collection(
        phone,
        server.collection(collectionPath),
        cache.collection(collectionPath),
      );

  @override
  Future<DocumentSnapshot<Map<String, dynamic>>> get([
    GetOptions? options,
  ]) async {
    if (options?.source == Source.cache) {
      final failure = phone.cacheDocumentErrorCode;
      if (failure != null) {
        throw FirebaseException(
          plugin: 'cloud_firestore',
          code: failure,
          message: 'Failed to get document from cache.',
        );
      }
      final cached = await cache.get();
      if (!cached.exists) {
        throw FirebaseException(
          plugin: 'cloud_firestore',
          code: 'unavailable',
          message: 'Failed to get document from cache.',
        );
      }
      return cached;
    }
    if (!phone.isOnline) {
      return await phone._offlineRead();
    }
    final snapshot = await server.get();
    final data = snapshot.data();
    if (data != null) {
      await cache.set(data);
    }
    return snapshot;
  }

  @override
  Future<void> set(Map<String, dynamic> data, [SetOptions? options]) async {
    await cache.set(data, options);
    if (!phone.isOnline) {
      return await Completer<void>().future;
    }
    await server.set(data, options);
  }
}

class _Batch extends Fake implements WriteBatch {
  new(this.phone);

  final OfflinePhoneFirestore phone;
  final List<(_Document, Map<String, dynamic>?, SetOptions?)> _writes = [];

  @override
  void set<T>(DocumentReference<T> document, T data, [SetOptions? options]) {
    _writes.add((
      document as _Document,
      data! as Map<String, dynamic>,
      options,
    ));
  }

  @override
  void delete(DocumentReference<Object?> document) {
    _writes.add((document as _Document, null, null));
  }

  @override
  Future<void> commit() async {
    // The phone's own writes are visible at once.
    for (final (document, data, options) in _writes) {
      if (data == null) {
        await document.cache.delete();
      } else {
        await document.cache.set(data, options);
      }
    }
    Future<void> send() async {
      for (final (document, data, options) in _writes) {
        if (data == null) {
          await document.server.delete();
        } else {
          await document.server.set(data, options);
        }
      }
    }

    if (!phone.isOnline) {
      // Never completes offline; it is sent when the phone is online again.
      final sent = Completer<void>();
      phone._pendingWrites.add(() async {
        await send();
        sent.complete();
      });
      return await sent.future;
    }
    await send();
  }
}
