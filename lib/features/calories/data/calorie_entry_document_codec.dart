import 'dart:developer' show log;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:yamt/core/data/encrypted_payload.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/core/data/sealed_collection.dart';
import 'package:yamt/core/domain/known_item_icons.dart';
import 'package:yamt/features/calories/data/calorie_product_image_url.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';

const _codecLogName = 'CalorieEntryDocumentCodec';

/// Field that stays readable next to the payload, for range queries.
const calorieEntryLoggedAtField = 'logged_at';

/// Encodes [entry] as the encrypted document at [reference].
Future<Map<String, dynamic>> encodeCalorieEntryDocument(
  CalorieEntry entry, {
  required DocumentReference<Map<String, dynamic>> reference,
  required PayloadCipher cipher,
}) async {
  return <String, dynamic>{
    calorieEntryLoggedAtField: entry.loggedAt,
    encryptedPayloadField: await cipher.encryptJson(
      entry.toJson(),
      aad: reference.path,
    ),
  };
}

/// Decrypts a Firestore document snapshot into a [CalorieEntry].
Future<CalorieEntry> decodeCalorieEntryDocument(
  DocumentSnapshot<Map<String, dynamic>> doc, {
  required PayloadCipher cipher,
}) async {
  final payload = doc.data()?[encryptedPayloadField];
  if (payload is! String) {
    throw FormatException('Calorie entry ${doc.id} has no payload.');
  }
  return CalorieEntry.fromJson(
    await cipher.decryptJson(payload, aad: doc.reference.path),
  );
}

/// Decrypts [document], or logs it as malformed and returns `null`.
Future<CalorieEntry?> decodeCalorieEntryDocumentOrNull(
  DocumentSnapshot<Map<String, dynamic>> document, {
  required PayloadCipher cipher,
  void Function(String docId, Object error, StackTrace stackTrace)? onMalformed,
}) async {
  try {
    return await decodeCalorieEntryDocument(document, cipher: cipher);
  } on Object catch (error, stackTrace) {
    if (onMalformed != null) {
      onMalformed(document.id, error, stackTrace);
    } else {
      log(
        'Skipping malformed calorie entry ${document.id}',
        name: _codecLogName,
        error: error,
        stackTrace: stackTrace,
      );
    }
    return null;
  }
}

/// Decrypts a Firestore query snapshot into a list of [CalorieEntry],
/// skipping and logging any malformed documents.
Future<List<CalorieEntry>> decodeCalorieEntrySnapshot(
  QuerySnapshot<Map<String, dynamic>> snapshot, {
  required PayloadCipher cipher,
  void Function(String docId, Object error, StackTrace stackTrace)? onMalformed,
}) async {
  final entries = await Future.wait(
    snapshot.docs.map(
      (document) => decodeCalorieEntryDocumentOrNull(
        document,
        cipher: cipher,
        onMalformed: onMalformed,
      ),
    ),
  );
  return entries.nonNulls.toList();
}

/// Gives the entry [entryId] of [entries] the drawn icon [icon] in a
/// transaction, while it takes it (see [storedWithIcon]); nothing else of it
/// changes. Returns whether the entry is there, as the attempt that committed
/// saw it. Throws when the transaction fails, as it does offline.
Future<bool> updateCalorieEntryIcon(
  CollectionReference<Map<String, dynamic>> entries,
  String entryId,
  ItemIconToStore icon, {
  required PayloadCipher cipher,
}) {
  final collection = SealedCollection(entries, cipher: cipher);
  return entries.firestore.runTransaction((transaction) async {
    final document = entries.doc(entryId);
    final stored = await collection.open(await transaction.get(document));
    if (stored == null) return false;
    if (storedWithIcon(stored, icon) case final next?) {
      // Not a set, which would drop the plaintext date.
      transaction.update(document, await collection.seal(entryId, next));
    }
    return true;
  });
}

/// [entry] as it is stored: it belongs to [userId], carries a normalized
/// image URL, and is updated at [updatedAt].
CalorieEntry calorieEntryAsStored(
  CalorieEntry entry, {
  required String userId,
  required DateTime updatedAt,
}) => entry.copyWith(
  imageUrl: normalizeCalorieProductImageUrl(entry.imageUrl),
  userId: userId,
  updatedAt: updatedAt,
);

/// Adds the write of [entry] to [batch] as the encrypted [document] and
/// returns the stored entry.
///
/// The stored entry belongs to [userId], carries a normalized image URL, and
/// is updated at [updatedAt].
Future<CalorieEntry> stageCalorieEntry(
  WriteBatch batch,
  DocumentReference<Map<String, dynamic>> document,
  CalorieEntry entry, {
  required String userId,
  required PayloadCipher cipher,
  required DateTime updatedAt,
}) async {
  final stored = calorieEntryAsStored(
    entry,
    userId: userId,
    updatedAt: updatedAt,
  );
  batch.set(
    document,
    await encodeCalorieEntryDocument(
      stored,
      reference: document,
      cipher: cipher,
    ),
  );
  return stored;
}
