import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/data/sealed_switch.dart';
import 'package:yamt/core/provider/firebase_firestore_provider.dart';
import 'package:yamt/features/auth/data/user_data_key_session.dart';

part 'rest_to_stock_question_repository.g.dart';

const _logName = 'RestToStockQuestionRepository';
const _usersCollection = 'users';
const _settingsCollection = 'inventory_settings';
const _documentId = 'rest_question';
const _serverWait = Duration(seconds: 2);

/// Rest-to-stock question repository provider.
@riverpod
RestToStockQuestionRepository restToStockQuestionRepository(Ref ref) {
  return RestToStockQuestionRepository(
    firestore: ref.watch(firebaseFirestoreProvider),
    dataCipher: ref.watch(userDataCipherProvider),
  );
}

/// Stores whether the app asks the rest question after eating less than
/// a package.
///
/// The choice belongs to the user, not to the household, and lives encrypted
/// with the data key of the user in
/// `users/{uid}/inventory_settings/rest_question`, so it follows the user to
/// every device.
class RestToStockQuestionRepository {
  /// Creates the repository.
  const new({required this._firestore, required this._dataCipher});

  final FirebaseFirestore? _firestore;
  final UserDataCipher? _dataCipher;

  /// Watches whether the question shows.
  ///
  /// Emits nothing while there is no data key (signed out, or the key is
  /// still loading). A user who never turned the question off has no
  /// document; that is on.
  Stream<bool> watchEnabled() {
    final firestore = _firestore;
    final dataCipher = _dataCipher;
    if (firestore == null || dataCipher == null) {
      return const Stream<bool>.empty();
    }
    return watchSealedSwitch(
      _document(firestore, dataCipher.uid),
      cipher: dataCipher.cipher,
    );
  }

  /// Loads whether the question shows, as the account holds it now.
  ///
  /// Reads with the default source: the server when it can be reached, so an
  /// "off" or "on" from another device counts, and the local cache when the
  /// device is offline. A server that does not answer within
  /// [_serverWait] is not waited for; the cache answers then, because a read
  /// must not keep an eat flow waiting. Throws when neither answers; a user
  /// who never turned the question off has no document, which is on.
  Future<bool> loadEnabled() async {
    final firestore = _firestore;
    final dataCipher = _dataCipher;
    if (firestore == null || dataCipher == null) {
      return true;
    }
    final document = _document(firestore, dataCipher.uid);
    DocumentSnapshot<Map<String, dynamic>> snapshot;
    try {
      snapshot = await document.get(const GetOptions()).timeout(_serverWait);
    } on TimeoutException {
      snapshot = await document.get(const GetOptions(source: Source.cache));
    }
    return await openSealedSwitch(snapshot, cipher: dataCipher.cipher);
  }

  /// Saves whether the question shows.
  ///
  /// Firestore applies the write to its local cache at once and sends it
  /// when a connection is available, so this does not wait for the server.
  /// A later rejection by the server is logged.
  Future<void> saveEnabled({required bool enabled}) async {
    final firestore = _firestore;
    final dataCipher = _dataCipher;
    if (firestore == null || dataCipher == null) {
      throw StateError('Cannot save the rest question while signed out.');
    }
    await saveSealedSwitch(
      _document(firestore, dataCipher.uid),
      enabled: enabled,
      cipher: dataCipher.cipher,
      failureMessage: 'The server rejected the rest question setting.',
      logName: _logName,
    );
  }

  DocumentReference<Map<String, dynamic>> _document(
    FirebaseFirestore firestore,
    String userId,
  ) {
    return firestore
        .collection(_usersCollection)
        .doc(userId)
        .collection(_settingsCollection)
        .doc(_documentId);
  }
}
