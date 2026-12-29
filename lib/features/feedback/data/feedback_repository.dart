import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:collection/collection.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod/riverpod.dart' show ProviderListenableSelect;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/data/firestore_json_normalizer.dart';
import 'package:yamt/core/provider/firebase_firestore_provider.dart';
import 'package:yamt/core/provider/firebase_storage_provider.dart';
import 'package:yamt/core/utils/log_failure.dart';
import 'package:yamt/core/utils/photo_jpeg.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/feedback/domain/feedback_report.dart';

part 'feedback_repository.g.dart';

const _feedbackCollection = 'feedback';
const _logName = 'FeedbackRepository';

/// Enough to read a page or a package.
const _maxPicturePixels = 2000000;

/// `storage.rules` takes only smaller pictures.
const int _maxPictureBytes = 2 * 1024 * 1024;

/// Sends the user's feedback and reads what became of it.
///
/// Unlike the diary it is stored as plain text and plain pictures, because we
/// read and answer it.
class FeedbackRepository {
  /// Creates the repository for the account [_uid], or for nobody.
  const new({
    required this._firestore,
    required this._storage,
    required this._uid,
    this._uploadTimeout = const Duration(seconds: 45),
  });

  static const _serverTimeout = Duration(seconds: 15);

  final FirebaseFirestore? _firestore;
  final FirebaseStorage? _storage;
  final String? _uid;

  /// How long one picture may take. The SDK itself tries for ten minutes.
  final Duration _uploadTimeout;

  /// A new id for a report. All tries to send one report use the same id, so
  /// it arrives once.
  String newReportId() => _require().reports.doc().id;

  /// The user's own reports, newest first. Empty while signed out.
  Stream<List<FeedbackReport>> watchReports() {
    final uid = _uid;
    final firestore = _firestore;
    if (uid == null || firestore == null) {
      return Stream.value(const <FeedbackReport>[]);
    }
    // Sorted here: an order in the query would need its own index.
    return firestore
        .collection(_feedbackCollection)
        .where('uid', isEqualTo: uid)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) => FeedbackReport.fromJson(
                  normalizeFirestoreJson(withDocumentId(doc.id, doc.data())),
                ),
              )
              .sortedBy((report) => report.createdAt)
              .reversed
              .toList(growable: false),
        );
  }

  /// Sends the report [id]. The pictures go first and the document last, so a
  /// report never shows without its pictures. Returns false when the server
  /// already has the report from an earlier try, which stays as it was. Throws
  /// when it did not arrive.
  Future<bool> sendReport({
    required String id,
    required String text,
    required List<Uint8List> pictures,
    required FeedbackContext context,
  }) async {
    final (:reports, :storage, :uid) = _require();
    final report = reports.doc(id);
    final folder = storage.ref('$_feedbackCollection/$uid/$id');
    // New names for every try: Storage refuses a second upload to one address,
    // and a picture may have been blacked out in between.
    final names = [for (final _ in pictures) '${reports.doc().id}.jpg'];
    try {
      // Together, so three pictures take no longer than one may.
      await Future.wait([
        for (final (index, picture) in pictures.indexed)
          _upload(storage.ref('${folder.fullPath}/${names[index]}'), picture),
      ]);
      // A transaction needs the server, so an offline phone fails instead of
      // queueing the report behind the user's back.
      final isNew = await reports.firestore.runTransaction((transaction) async {
        if ((await transaction.get(report)).exists) return false;
        transaction.set(report, <String, dynamic>{
          'uid': uid,
          'text': text.trim(),
          'pictures': names,
          'app_version': context.appVersion,
          'platform': context.platform,
          'page': context.page,
          'language': context.language,
          'created_at': FieldValue.serverTimestamp(),
          'status': 'new',
        });
        return true;
      }, timeout: _serverTimeout);
      await _deleteUnsentPictures(await _askServer(report), folder);
      return isNew;
    } on Object {
      // Maybe only the answer got lost, so the server decides.
      final stored = await _askServer(report);
      await _deleteUnsentPictures(stored, folder);
      final data = stored?.data();
      if (data == null) rethrow;
      return data['text'] == text.trim() &&
          const ListEquality<Object?>().equals(data['pictures'] as List, names);
    }
  }

  Future<void> _upload(Reference file, Uint8List picture) async {
    final jpeg = await compute(_feedbackJpeg, picture);
    final task = file.putData(
      jpeg,
      SettableMetadata(contentType: 'image/jpeg'),
    );
    // An async wrapper, because an UploadTask is no plain Future.
    await (() async => await task)().timeout(
      _uploadTimeout,
      onTimeout: () {
        unawaited(task.cancel());
        throw TimeoutException('A feedback picture took too long.');
      },
    );
  }

  /// What the server has of [report], or null while it cannot be asked.
  Future<DocumentSnapshot<Map<String, dynamic>>?> _askServer(
    DocumentReference<Map<String, dynamic>> report,
  ) async {
    try {
      return await report
          .get(const GetOptions(source: Source.server))
          .timeout(_serverTimeout);
    } on Object catch (error, stackTrace) {
      logFailure(
        'Asking for a sent feedback report failed.',
        _logName,
        error,
        stackTrace,
      );
      return null;
    }
  }

  /// Deletes the files in [folder] that [stored] does not name: those of
  /// tries that failed. While the server cannot be asked they stay, since the
  /// report may have arrived; the next try or the end of the account removes
  /// them.
  Future<void> _deleteUnsentPictures(
    DocumentSnapshot<Map<String, dynamic>>? stored,
    Reference folder,
  ) async {
    if (stored == null) return;
    try {
      final kept = (stored.data()?['pictures'] as List?) ?? const [];
      final files = await folder.listAll().timeout(_serverTimeout);
      for (final file in files.items) {
        if (!kept.contains(file.fullPath.split('/').last)) {
          await file.delete().timeout(_serverTimeout);
        }
      }
    } on Object catch (error, stackTrace) {
      logFailure(
        'Cleaning up feedback pictures failed.',
        _logName,
        error,
        stackTrace,
      );
    }
  }

  ({
    CollectionReference<Map<String, dynamic>> reports,
    FirebaseStorage storage,
    String uid,
  })
  _require() {
    final firestore = _firestore;
    final storage = _storage;
    final uid = _uid;
    if (firestore == null || storage == null || uid == null) {
      throw StateError('Feedback needs a signed-in user.');
    }
    return (
      reports: firestore.collection(_feedbackCollection),
      storage: storage,
      uid: uid,
    );
  }
}

Uint8List _feedbackJpeg(Uint8List picture) {
  // Only pictures full of noise need a second round.
  for (var pixels = _maxPicturePixels; ; pixels ~/= 2) {
    final jpeg = cleanPhotoJpeg(picture, maxPixels: pixels);
    if (jpeg.length < _maxPictureBytes) return jpeg;
  }
}

/// Provides the [FeedbackRepository] of the signed-in account.
@riverpod
FeedbackRepository feedbackRepository(Ref ref) {
  return FeedbackRepository(
    firestore: ref.watch(firebaseFirestoreProvider),
    storage: ref.watch(firebaseStorageProvider),
    uid: ref.watch(authStateChangesProvider.select((user) => user.value?.uid)),
  );
}
