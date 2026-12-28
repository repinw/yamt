import 'dart:async';
import 'dart:developer' show log;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/core/data/sealed_document.dart';

const _enabledField = 'enabled';

/// Watches an on/off setting that is stored encrypted at [reference] and is
/// on until it is turned off.
Stream<bool> watchSealedSwitch(
  DocumentReference<Map<String, dynamic>> reference, {
  required PayloadCipher cipher,
}) {
  // The server's word on a document the cache already knows as missing changes
  // only the metadata, so metadata changes must come through.
  return reference
      .snapshots(includeMetadataChanges: true)
      .where(
        (snapshot) => sealedSwitchIsKnown(
          exists: snapshot.exists,
          isFromCache: snapshot.metadata.isFromCache,
        ),
      )
      .asyncMap((snapshot) => openSealedSwitch(snapshot, cipher: cipher))
      .distinct();
}

/// Whether a snapshot says what the setting is. A missing document read from
/// the cache only says the device has not seen the setting yet; only the
/// server can say there is none.
bool sealedSwitchIsKnown({required bool exists, required bool isFromCache}) =>
    exists || !isFromCache;

/// Whether the setting in [snapshot] is on. No document means it was never
/// turned off.
Future<bool> openSealedSwitch(
  DocumentSnapshot<Map<String, dynamic>> snapshot, {
  required PayloadCipher cipher,
}) async {
  final raw = snapshot.data();
  if (raw == null) {
    return true;
  }
  final data = await openDocument(
    raw,
    path: snapshot.reference.path,
    cipher: cipher,
  );
  return data[_enabledField]! as bool;
}

/// Saves the setting at [reference].
///
/// Firestore applies the write to its local cache at once and sends it when a
/// connection is available, so this does not wait for the server. A later
/// rejection by the server is logged with [failureMessage].
Future<void> saveSealedSwitch(
  DocumentReference<Map<String, dynamic>> reference, {
  required bool enabled,
  required PayloadCipher cipher,
  required String failureMessage,
  required String logName,
}) async {
  final sealed = await sealDocument(
    <String, dynamic>{_enabledField: enabled},
    path: reference.path,
    cipher: cipher,
  );
  unawaited(
    reference.set(sealed).catchError((Object error, StackTrace stackTrace) {
      log(failureMessage, name: logName, error: error, stackTrace: stackTrace);
    }),
  );
}
