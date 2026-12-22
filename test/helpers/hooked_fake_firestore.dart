import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';

/// The fake Firestore with hooks at its two ways to write many documents: a
/// transaction and a batch commit. A test places a write of "another member"
/// between what the app has read and what it writes, hangs a write, counts
/// writes, or takes the phone offline.
///
/// A direct `set` or `delete` of one document is no hooked write.
class HookedFakeFirestore extends FakeFirebaseFirestore {
  /// Runs once, before the next hooked write starts, then goes. The write of
  /// another member may use this Firestore: it is not hooked again.
  Future<void> Function()? beforeNextWrite;

  /// The next hooked write waits for this to complete, then goes on.
  Completer<void>? hangNextWrite;

  /// Makes the next transaction run its handler twice, as Firestore does when
  /// a document it read changed: the first attempt reads and is thrown away,
  /// then this runs (another member writes), then the handler runs again.
  Future<void> Function()? betweenTransactionAttempts;

  /// Offline, as on a phone without a server: a transaction throws a
  /// [FirebaseException] (it needs the server), and a batch commit is
  /// queued: it is counted in [queuedWrites], never completes and is never
  /// applied. An app that does that would overwrite others later.
  bool offline = false;

  /// How many hooked writes started (transactions and batch commits).
  int writeOps = 0;

  /// Where each hooked write came from: the first lines of the stack inside
  /// the app (`package:yamt/lib`), for a failure message.
  final List<String> writeSites = [];

  /// How many batch commits were queued while [offline].
  int queuedWrites = 0;

  /// Sets [writeOps] and [queuedWrites] back to zero, for a test that seeds
  /// its data first.
  void resetCounts() {
    writeOps = 0;
    queuedWrites = 0;
    writeSites.clear();
  }

  Future<void> _before() async {
    writeOps += 1;
    writeSites.add(
      [
        for (final line in StackTrace.current.toString().split('\n'))
          if (line.contains('package:yamt/')) line.trim(),
      ].take(3).join(' <- '),
    );
    final hang = hangNextWrite;
    if (hang != null) {
      hangNextWrite = null;
      await hang.future;
    }
    final other = beforeNextWrite;
    if (other != null) {
      beforeNextWrite = null;
      await other();
    }
  }

  @override
  Future<T> runTransaction<T>(
    TransactionHandler<T> transactionHandler, {
    Duration timeout = const Duration(seconds: 30),
    int maxAttempts = 5,
  }) async {
    await _before();
    if (offline) {
      throw FirebaseException(plugin: 'cloud_firestore', code: 'unavailable');
    }
    final between = betweenTransactionAttempts;
    if (between != null) {
      betweenTransactionAttempts = null;
      try {
        await super.runTransaction<void>((transaction) async {
          await transactionHandler(transaction);
          throw const _FirstAttemptEnds();
        }, maxAttempts: 1);
      } on _FirstAttemptEnds {
        // Thrown away, as a conflict does.
      }
      await between();
    }
    return await super.runTransaction(
      transactionHandler,
      timeout: timeout,
      maxAttempts: maxAttempts,
    );
  }

  @override
  WriteBatch batch() => _HookedBatch(this, super.batch());
}

class _HookedBatch implements WriteBatch {
  const new(this._firestore, this._inner);

  final HookedFakeFirestore _firestore;
  final WriteBatch _inner;

  @override
  Future<void> commit() async {
    await _firestore._before();
    if (_firestore.offline) {
      _firestore.queuedWrites += 1;
      return await Completer<void>().future;
    }
    return await _inner.commit();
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

class _FirstAttemptEnds implements Exception {
  const new();
}
