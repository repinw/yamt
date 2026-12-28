// A Firestore that behaves like the one on a phone that lost its connection.
//
// It holds two fake databases: the [server], and the phone's own [cache] (its
// disk: it stays when a test closes the app and opens it again). The rules
// follow the Firestore SDK (Android 27.1.0, read from its sources):
//
// - Online, a read without a source goes to the server, and every document it
//   returns lands in the cache. A document that the server does not have is
//   known as missing from then on.
// - Offline ([OfflinePhoneMode.failing]), a read of one document without a
//   source answers from the cache when the cache holds the document
//   (`metadata.isFromCache` is true). A document that is known as missing or
//   was never read fails with `unavailable`.
// - A read of one document with `Source.cache` answers when the cache holds
//   it, answers "does not exist" when the phone knows it as missing, and fails
//   with `unavailable` when the phone never read it.
// - A query read offline never fails: with or without `Source.cache` it
//   answers with what the cache holds, possibly nothing, `isFromCache` true.
// - `Source.server` offline fails with `unavailable`, for a document and for
//   a query. Only `isFromCache == false` is a server answer.
// - A write reaches the cache at once. Its future completes online only; the
//   write waits in [queuedWrites] and goes out when [goOnline] is called.
// - A transaction needs the server: offline it fails with `unavailable`.
// - `snapshots()` of a document or a query answer from the cache offline and
//   with the server's data once the phone is online again; with
//   `includeMetadataChanges` the change of `isFromCache` alone comes through.
//
// [OfflinePhoneMode.hanging] is a phone that is connected to a network that
// does not answer. A read without a source then never answers, as long as
// [hangingGivesUpAfter] is null. The real SDK gives up after about ten
// seconds and then behaves as offline, for every later read too; set
// [hangingGivesUpAfter] to that time (with fake time in a widget test) to get
// it.
//
// Not built: a transaction's own writes do not reach the cache (a real
// phone's cache learns them at the next read or listener), `docChanges`, and
// everything that the repositories do not use.
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

/// How the phone is connected.
enum OfflinePhoneMode {
  /// The server answers.
  online,

  /// Without network: a read that needs the server fails at once
  /// ("unavailable").
  failing,

  /// Connected, but the server does not answer. See the library comment.
  hanging,
}

/// A write that the phone made offline and has not sent yet.
class QueuedWrite {
  /// A queued write to [path].
  new(this.path, {required this.isDelete});

  /// The document path.
  final String path;

  /// Whether it deletes the document (otherwise it sets it).
  final bool isDelete;

  @override
  String toString() => '${isDelete ? 'delete' : 'set'} $path';
}

class _WriteGroup {
  new(this.writes, this.send);

  final List<QueuedWrite> writes;
  final Future<void> Function() send;
  final Completer<void> done = Completer<void>();
}

/// Documents each cache knows as missing. The cache is a separate fake, so the
/// knowledge lives here, keyed by it.
final Expando<Set<String>> _missingByCache = Expando<Set<String>>();

FirebaseException _unavailable([String? message]) => FirebaseException(
  plugin: 'cloud_firestore',
  code: 'unavailable',
  message: message,
);

/// The fake database marks the answer to such a read as one of the cache.
const _cacheOnly = GetOptions(source: Source.cache);

class _Metadata extends Fake implements SnapshotMetadata {
  new({required this.hasPendingWrites, required this.isFromCache});

  @override
  final bool hasPendingWrites;

  @override
  final bool isFromCache;
}

class _QuerySnap extends Fake implements QuerySnapshot<Map<String, dynamic>> {
  new(this.phone, this.inner, {required this.fromCache});

  final OfflinePhoneFirestore phone;
  final QuerySnapshot<Map<String, dynamic>> inner;
  final bool fromCache;

  @override
  List<QueryDocumentSnapshot<Map<String, dynamic>>> get docs => inner.docs;

  @override
  int get size => docs.length;

  @override
  SnapshotMetadata get metadata => _Metadata(
    hasPendingWrites: docs.any(
      (doc) => phone._hasQueuedWrite(doc.reference.path),
    ),
    isFromCache: fromCache,
  );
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

  OfflinePhoneMode _mode = OfflinePhoneMode.online;
  final StreamController<void> _modeChanges = StreamController<void>.broadcast(
    sync: true,
  );

  /// How the phone is connected now.
  OfflinePhoneMode get mode => _mode;

  set mode(OfflinePhoneMode value) {
    _mode = value;
    _gaveUp = false;
    _modeChanges.add(null);
  }

  /// Whether the phone found out that no server answers (hanging mode): from
  /// then on a read does not wait again, as the SDK's online state says
  /// offline until a connection works.
  bool _gaveUp = false;

  /// With [OfflinePhoneMode.hanging]: after this time a read without a source
  /// gives up and behaves as offline, as the real SDK does after about ten
  /// seconds. Null: it never answers.
  Duration? hangingGivesUpAfter;

  final List<_WriteGroup> _groups = [];

  /// The writes made while the phone was not online, in order, that the server
  /// has not got yet.
  List<QueuedWrite> get queuedWrites => [
    for (final group in _groups) ...group.writes,
  ];

  /// The phone gets its connection back: writes that were made offline reach
  /// the server now, in order, and their futures complete.
  Future<void> goOnline() async {
    final groups = [..._groups];
    _groups.clear();
    for (final group in groups) {
      await group.send();
    }
    mode = OfflinePhoneMode.online;
    for (final group in groups) {
      group.done.complete();
    }
  }

  /// When set, a read of one document from the cache fails with this code
  /// (such as `permission-denied`) in place of the cache's own answer.
  String? cacheDocumentErrorCode;

  /// How many reads that need the server (without a source or with
  /// `Source.server`) were started while not online.
  int serverReadsWhileOffline = 0;

  /// Whether the server answers.
  bool get isOnline => mode == OfflinePhoneMode.online;

  Set<String> get _knownMissing => _missingByCache[cache] ??= <String>{};

  bool _hasQueuedWrite(String path) =>
      _groups.any((group) => group.writes.any((write) => write.path == path));

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      _Collection(this, server.collection(path), cache.collection(path));

  @override
  DocumentReference<Map<String, dynamic>> doc(String path) =>
      _Document(this, server.doc(path), cache.doc(path));

  @override
  WriteBatch batch() => _Batch(this);

  @override
  Future<T> runTransaction<T>(
    TransactionHandler<T> transactionHandler, {
    Duration timeout = const Duration(seconds: 30),
    int maxAttempts = 5,
  }) async {
    if (!await _reachServer()) {
      throw _unavailable();
    }
    return await server.runTransaction(
      transactionHandler,
      timeout: timeout,
      maxAttempts: maxAttempts,
    );
  }

  /// Whether a read that needs the server gets its answer. A phone that is
  /// not online counts the read; a hanging one waits first.
  Future<bool> _reachServer() async {
    if (isOnline) return true;
    serverReadsWhileOffline += 1;
    if (mode == OfflinePhoneMode.hanging) {
      final giveUp = hangingGivesUpAfter;
      if (giveUp == null) {
        return await Completer<bool>().future;
      }
      if (!_gaveUp) {
        await Future<void>.delayed(giveUp);
        if (mode == OfflinePhoneMode.hanging) _gaveUp = true;
      }
    }
    return isOnline;
  }

  /// Copies what the server answered for one document into the cache.
  Future<void> _absorbDocument(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) async {
    final path = snapshot.reference.path;
    // A write that waits for the server wins over what the server says.
    if (_hasQueuedWrite(path)) return;
    final data = snapshot.data();
    if (data != null) {
      await cache.doc(path).set(data);
      _knownMissing.remove(path);
    } else {
      await cache.doc(path).delete();
      _knownMissing.add(path);
    }
  }

  /// Copies what the server answered for a query into the cache. A query
  /// without a limit also tells which cached documents are gone, unless this
  /// phone still holds writes the server has not seen.
  Future<void> _absorbQuery(
    QuerySnapshot<Map<String, dynamic>> snapshot,
    Query<Map<String, dynamic>> cacheQuery, {
    required bool limited,
  }) async {
    for (final document in snapshot.docs) {
      final path = document.reference.path;
      if (_hasQueuedWrite(path)) continue;
      await cache.doc(path).set(document.data());
      _knownMissing.remove(path);
    }
    if (!limited && _groups.isEmpty) {
      final onServer = {for (final doc in snapshot.docs) doc.id};
      for (final doc in (await cacheQuery.get()).docs) {
        if (!onServer.contains(doc.id)) {
          await doc.reference.delete();
          _knownMissing.add(doc.reference.path);
        }
      }
    }
  }

  /// Applies a write to the cache now; online it goes to the server too,
  /// otherwise it waits in the queue and the future ends when it is sent.
  Future<void> _write(
    List<(String, Map<String, dynamic>?, SetOptions?)> operations,
  ) async {
    Future<void> send() async {
      for (final (path, data, options) in operations) {
        if (data == null) {
          await server.doc(path).delete();
        } else {
          await server.doc(path).set(data, options);
        }
      }
    }

    final group = isOnline
        ? null
        : _WriteGroup([
            for (final (path, data, _) in operations)
              QueuedWrite(path, isDelete: data == null),
          ], send);
    // The write counts as waiting before it reaches the cache, so that an
    // answer of the server that is on its way cannot undo it.
    if (group != null) _groups.add(group);
    for (final (path, data, options) in operations) {
      if (data == null) {
        await cache.doc(path).delete();
        _knownMissing.add(path);
      } else {
        await cache.doc(path).set(data, options);
        _knownMissing.remove(path);
      }
    }
    if (group == null) {
      return await send();
    }
    return await group.done.future;
  }

  /// A stream of snapshots of one query or document: from the cache while
  /// the phone is not online, from the server once it is.
  Stream<S> _watch<S>({
    required Stream<S> Function() fromServer,
    required Stream<S> Function() fromCache,
    required String Function(S) content,
    required bool includeMetadataChanges,
  }) {
    late final StreamController<S> controller;
    StreamSubscription<S>? source;
    StreamSubscription<void>? modeWatch;
    Timer? giveUp;
    bool? servedOnline;
    String? last;

    void emit(S snapshot) {
      final now = content(snapshot);
      if (!includeMetadataChanges && now == last) return;
      last = now;
      controller.add(snapshot);
    }

    void listenTo(Stream<S> stream) {
      source = stream.listen(emit, onError: controller.addError);
    }

    void attach() {
      unawaited(source?.cancel());
      giveUp?.cancel();
      servedOnline = isOnline;
      if (isOnline) {
        listenTo(fromServer());
      } else if (mode == OfflinePhoneMode.hanging) {
        final wait = hangingGivesUpAfter;
        if (_gaveUp) {
          listenTo(fromCache());
        } else if (wait != null) {
          giveUp = Timer(wait, () {
            _gaveUp = true;
            listenTo(fromCache());
          });
        }
      } else {
        listenTo(fromCache());
      }
    }

    controller = StreamController<S>(
      onListen: () {
        attach();
        modeWatch = _modeChanges.stream.listen((_) {
          if (isOnline != servedOnline) attach();
        });
      },
      onCancel: () async {
        giveUp?.cancel();
        await modeWatch?.cancel();
        await source?.cancel();
      },
    );
    return controller.stream;
  }
}

// ignore: subtype_of_sealed_class, a fake query of the offline phone.
class _Query extends Fake implements Query<Map<String, dynamic>> {
  new(this.phone, this.server, this.cache, {this.limited = false});

  final OfflinePhoneFirestore phone;
  final Query<Map<String, dynamic>> server;
  final Query<Map<String, dynamic>> cache;

  /// Whether the query has a limit: its answer then says nothing about the
  /// documents it leaves out.
  final bool limited;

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
    return _Query(phone, apply(server), apply(cache), limited: limited);
  }

  @override
  Query<Map<String, dynamic>> orderBy(
    Object field, {
    bool descending = false,
  }) => _Query(
    phone,
    server.orderBy(field, descending: descending),
    cache.orderBy(field, descending: descending),
    limited: limited,
  );

  @override
  Query<Map<String, dynamic>> limit(int limit) =>
      _Query(phone, server.limit(limit), cache.limit(limit), limited: true);

  Future<QuerySnapshot<Map<String, dynamic>>> _answerFromServer() async {
    final snapshot = await server.get();
    await phone._absorbQuery(snapshot, cache, limited: limited);
    return _QuerySnap(phone, snapshot, fromCache: false);
  }

  Future<QuerySnapshot<Map<String, dynamic>>> _answerFromCache() async =>
      _QuerySnap(phone, await cache.get(), fromCache: true);

  @override
  Future<QuerySnapshot<Map<String, dynamic>>> get([GetOptions? options]) async {
    final source = options?.source ?? Source.serverAndCache;
    if (source == Source.cache) {
      return await _answerFromCache();
    }
    if (await phone._reachServer()) {
      return await _answerFromServer();
    }
    if (source == Source.server) {
      throw _unavailable();
    }
    return await _answerFromCache();
  }

  @override
  Stream<QuerySnapshot<Map<String, dynamic>>> snapshots({
    bool includeMetadataChanges = false,
    ListenSource source = ListenSource.defaultSource,
  }) => phone._watch(
    fromServer: () => server.snapshots().asyncMap((snapshot) async {
      await phone._absorbQuery(snapshot, cache, limited: limited);
      return _QuerySnap(phone, snapshot, fromCache: false);
    }),
    fromCache: () => cache.snapshots().map(
      (snapshot) => _QuerySnap(phone, snapshot, fromCache: true),
    ),
    content: (snapshot) =>
        [for (final doc in snapshot.docs) '${doc.reference.path} ${doc.data()}']
            .join('\n'),
    includeMetadataChanges: includeMetadataChanges,
  );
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
  FirebaseFirestore get firestore => phone;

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

  Future<DocumentSnapshot<Map<String, dynamic>>> _fromCache({
    required bool strict,
  }) async {
    final failure = phone.cacheDocumentErrorCode;
    if (failure != null) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: failure,
        message: 'Failed to get document from cache.',
      );
    }
    final cached = await cache.get(_cacheOnly);
    if (!cached.exists && strict && !phone._knownMissing.contains(path)) {
      throw _unavailable('Failed to get document from cache.');
    }
    return cached;
  }

  Future<DocumentSnapshot<Map<String, dynamic>>> _fromServer() async {
    final snapshot = await server.get();
    await phone._absorbDocument(snapshot);
    return snapshot;
  }

  @override
  Future<DocumentSnapshot<Map<String, dynamic>>> get([
    GetOptions? options,
  ]) async {
    final source = options?.source ?? Source.serverAndCache;
    if (source == Source.cache) {
      return await _fromCache(strict: true);
    }
    if (await phone._reachServer()) {
      return await _fromServer();
    }
    if (source == Source.server) {
      throw _unavailable();
    }
    // Without the server the cache answers only for a document it holds.
    final cached = await cache.get();
    if (!cached.exists) {
      throw _unavailable();
    }
    return await _fromCache(strict: false);
  }

  @override
  Stream<DocumentSnapshot<Map<String, dynamic>>> snapshots({
    bool includeMetadataChanges = false,
    ListenSource source = ListenSource.defaultSource,
  }) => phone._watch(
    fromServer: () => server.snapshots().asyncMap((snapshot) async {
      await phone._absorbDocument(snapshot);
      return snapshot;
    }),
    fromCache: () => cache.snapshots().asyncMap((_) => cache.get(_cacheOnly)),
    content: (snapshot) => '${snapshot.exists} ${snapshot.data()}',
    includeMetadataChanges: includeMetadataChanges,
  );

  @override
  Future<void> set(Map<String, dynamic> data, [SetOptions? options]) =>
      phone._write([(path, data, options)]);

  @override
  Future<void> delete() => phone._write([(path, null, null)]);
}

class _Batch extends Fake implements WriteBatch {
  new(this.phone);

  final OfflinePhoneFirestore phone;
  final List<(String, Map<String, dynamic>?, SetOptions?)> _writes = [];

  @override
  void set<T>(DocumentReference<T> document, T data, [SetOptions? options]) {
    _writes.add((document.path, data! as Map<String, dynamic>, options));
  }

  @override
  void delete(DocumentReference<Object?> document) {
    _writes.add((document.path, null, null));
  }

  @override
  Future<void> commit() => phone._write(_writes);
}
