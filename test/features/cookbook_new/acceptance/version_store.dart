// The household's encrypted Firestore of the Fassung tests and the databases
// that fail in the ways a phone and a server do. Only code that exists.
import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/features/household/application/household_data_scope.dart';

/// The household's encrypted Firestore, and the scope a repository gets.
class VersionStore {
  new _(this.firestore, this.cipher);

  static Future<VersionStore> open([
    FakeFirebaseFirestore? firestore,
    PayloadCipher? cipher,
  ]) async => VersionStore._(
    firestore ?? FakeFirebaseFirestore(),
    cipher ?? PayloadCipher(await PayloadCipher.newDataKey()),
  );

  final FakeFirebaseFirestore firestore;
  final PayloadCipher cipher;

  HouseholdDataScope get scope =>
      (householdId: 'h1', firestore: firestore, cipher: cipher);

  CollectionReference<Map<String, dynamic>> get collection => firestore
      .collection('households')
      .doc('h1')
      .collection('recipe_versions');

  /// Everything the household's Firestore holds except the versions, as the
  /// old app 3.11.1 sees it.
  Map<String, dynamic> everythingButVersions() {
    final all = jsonDecode(firestore.dump()) as Map<String, dynamic>;
    final households = (all['households'] as Map<String, dynamic>?) ?? {};
    for (final household in households.values) {
      (household as Map<String, dynamic>).remove('recipe_versions');
    }
    return all;
  }

  /// The raw documents of the versions, by id: what another app sees.
  Future<Map<String, Map<String, dynamic>>> raw() async => {
    for (final doc in (await collection.get()).docs) doc.id: doc.data(),
  };
}

/// A database whose commits do not complete and whose cache takes the write
/// at once: a phone without a connection.
class OfflineFirestore extends FakeFirebaseFirestore {
  @override
  WriteBatch batch() => _OfflineBatch(super.batch());
}

class _OfflineBatch implements WriteBatch {
  new(this._inner);

  final WriteBatch _inner;

  @override
  Future<void> commit() {
    unawaited(_inner.commit());
    return Completer<void>().future;
  }

  @override
  void delete(DocumentReference<Object?> document) => _inner.delete(document);

  @override
  void set<T>(DocumentReference<T> document, T data, [SetOptions? options]) =>
      _inner.set(document, data, options);

  @override
  void update<T>(DocumentReference<T> document, T data) =>
      _inner.update(document, data);
}

/// A database whose server rejects every commit.
class RejectingFirestore extends FakeFirebaseFirestore {
  @override
  WriteBatch batch() => _RejectedBatch();
}

class _RejectedBatch implements WriteBatch {
  @override
  Future<void> commit() async => throw FirebaseException(
    plugin: 'cloud_firestore',
    code: 'permission-denied',
  );

  @override
  void delete(DocumentReference<Object?> document) {}

  @override
  void set<T>(DocumentReference<T> document, T data, [SetOptions? options]) {}

  @override
  void update<T>(DocumentReference<T> document, T data) {}
}

/// A database whose batches wait in [waiting] once [holds] is on: a posted
/// commit that a following read overtakes.
class HoldingFirestore extends FakeFirebaseFirestore {
  bool holds = false;

  final waiting = <({WriteBatch batch, Completer<void> done})>[];

  /// Applies every waiting batch, oldest first, and only then completes its
  /// commit: a completed commit means it landed.
  Future<void> landAll() async {
    while (waiting.isNotEmpty) {
      final commit = waiting.removeAt(0);
      await commit.batch.commit();
      commit.done.complete();
    }
    await Future<void>.delayed(Duration.zero);
  }

  @override
  WriteBatch batch() =>
      holds ? _HeldBatch(super.batch(), waiting) : super.batch();
}

class _HeldBatch implements WriteBatch {
  new(this._inner, this._waiting);

  final WriteBatch _inner;
  final List<({WriteBatch batch, Completer<void> done})> _waiting;

  @override
  Future<void> commit() {
    final done = Completer<void>();
    _waiting.add((batch: _inner, done: done));
    return done.future;
  }

  @override
  void delete(DocumentReference<Object?> document) => _inner.delete(document);

  @override
  void set<T>(DocumentReference<T> document, T data, [SetOptions? options]) =>
      _inner.set(document, data, options);

  @override
  void update<T>(DocumentReference<T> document, T data) =>
      _inner.update(document, data);
}
