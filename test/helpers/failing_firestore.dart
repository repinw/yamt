import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';

/// A fake Firestore whose reads and writes of documents fail while [failure]
/// is set: the rules before their deploy (`permission-denied`) or a lost
/// connection (`unavailable`). A watch or a query of a collection fails too,
/// when the collection holds a document.
class FailingFirestore extends FakeFirebaseFirestore {
  /// What every access of a document throws, until it is `null` again.
  FirebaseException? failure;

  /// Makes only the next access of a document throw it.
  FirebaseException? failNext;

  /// Runs once after the next transaction got through. When it throws, the
  /// commit is there but its answer got lost.
  void Function()? afterCommit;

  @override
  Future<T> runTransaction<T>(
    TransactionHandler<T> transactionHandler, {
    Duration timeout = const Duration(seconds: 30),
    int maxAttempts = 5,
  }) async {
    final result = await super.runTransaction(
      transactionHandler,
      timeout: timeout,
      maxAttempts: maxAttempts,
    );
    if (afterCommit case final callback?) {
      afterCommit = null;
      // The fake writes the document without being awaited.
      await Future<void>.delayed(Duration.zero);
      callback();
    }
    return result;
  }

  @override
  Future<void> maybeThrowSecurityException(String path, Object? method) async {
    if (failNext case final once?) {
      failNext = null;
      throw once;
    }
    if (failure case final failure?) throw failure;
  }
}

/// The error of rules that deny the access.
FirebaseException permissionDenied() =>
    FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied');

/// The error of a Firestore that cannot reach the server.
FirebaseException unavailable() =>
    FirebaseException(plugin: 'cloud_firestore', code: 'unavailable');
