import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/data/sealed_switch.dart';
import 'package:yamt/core/provider/firebase_firestore_provider.dart';
import 'package:yamt/features/auth/data/user_data_key_session.dart';

part 'item_icon_requests_repository.g.dart';

const _logName = 'ItemIconRequestsRepository';
const _usersCollection = 'users';
const _settingsCollection = 'inventory_settings';
const _iconRequestsDocumentId = 'item_icon_requests';

/// Item icon requests repository provider.
@riverpod
ItemIconRequestsRepository itemIconRequestsRepository(Ref ref) {
  return ItemIconRequestsRepository(
    firestore: ref.watch(firebaseFirestoreProvider),
    dataCipher: ref.watch(userDataCipherProvider),
  );
}

/// Stores whether the names of items without a picture may go to the icon
/// server.
///
/// The choice belongs to the user, not to the household, and lives encrypted
/// with the data key of the user in
/// `users/{uid}/inventory_settings/item_icon_requests`.
class ItemIconRequestsRepository {
  /// Creates the repository.
  const new({required this._firestore, required this._dataCipher});

  final FirebaseFirestore? _firestore;
  final UserDataCipher? _dataCipher;

  /// Watches whether names may be sent.
  ///
  /// Emits nothing while there is no data key (signed out, or the key is
  /// still loading), and nothing before the server has said that a user has
  /// no document; such a user never turned it off.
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

  /// Saves whether names may be sent, without waiting for the server.
  Future<void> saveEnabled({required bool enabled}) async {
    final firestore = _firestore;
    final dataCipher = _dataCipher;
    if (firestore == null || dataCipher == null) {
      throw StateError('Cannot save the icon requests while signed out.');
    }
    await saveSealedSwitch(
      _document(firestore, dataCipher.uid),
      enabled: enabled,
      cipher: dataCipher.cipher,
      failureMessage: 'The server rejected the icon request setting.',
      logName: _logName,
    );
  }

  DocumentReference<Map<String, dynamic>> _document(
    FirebaseFirestore firestore,
    String userId,
  ) => firestore
      .collection(_usersCollection)
      .doc(userId)
      .collection(_settingsCollection)
      .doc(_iconRequestsDocumentId);
}
