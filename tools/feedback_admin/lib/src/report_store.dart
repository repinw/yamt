import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:feedback_admin/src/report.dart';

/// Reads all Meldungen and writes our side of them.
class ReportStore {
  /// Creates the store; `pictureUrl` turns a Storage path into an address.
  const new({required this._firestore, required this.pictureUrl});

  final FirebaseFirestore _firestore;

  /// Turns the Storage path of a picture into an address.
  final Future<String> Function(String path) pictureUrl;

  /// All Meldungen, newest first.
  Stream<List<Report>> watch() => _firestore
      .collection('feedback')
      .orderBy('created_at', descending: true)
      .snapshots(includeMetadataChanges: true)
      .map(
        (snapshot) => [
          for (final doc in snapshot.docs)
            Report.fromStored(
              doc.id,
              doc.data(),
              isPending: doc.metadata.hasPendingWrites,
            ),
        ],
      );

  /// Marks a new Meldung as read; any other keeps its state (W4).
  ///
  /// The transaction asks the server, and does not wait in the browser without
  /// a connection: a late "read" must not replace a "Behoben".
  Future<void> markRead(Report report) async {
    if (report.status != ReportStatus.fresh) return;
    await _firestore.runTransaction((transaction) async {
      final stored = await transaction.get(_doc(report));
      if (stored.data()?['status'] != ReportStatus.fresh.stored) return;
      transaction.update(_doc(report), {'status': ReportStatus.read.stored});
    });
  }

  /// Sets [report] back to read, without a version. That is no news; only an
  /// answer stays one.
  Future<void> reopen(Report report) => _doc(report).update({
    'status': ReportStatus.read.stored,
    'fixed_version': FieldValue.delete(),
    if (report.answer.isEmpty) 'news_at': FieldValue.delete(),
  });

  /// Marks [report] as fixed in [version]; the user sees a point for it.
  Future<void> markFixed(Report report, String version) {
    final trimmed = version.trim();
    if (trimmed.isEmpty) throw ArgumentError('A fix needs its version.');
    return _doc(report).update({
      'status': ReportStatus.fixed.stored,
      'fixed_version': trimmed,
      'news_at': FieldValue.serverTimestamp(),
    });
  }

  /// Stores our [answer]; the user sees a point for it. An empty one takes the
  /// answer back, which is no news.
  Future<void> saveAnswer(Report report, String answer) {
    final trimmed = answer.trim();
    return _doc(report).update({
      if (trimmed.isEmpty) ...{
        'answer': FieldValue.delete(),
        // A fix stays news.
        if (report.status != ReportStatus.fixed) 'news_at': FieldValue.delete(),
      } else ...{
        'answer': trimmed,
        'news_at': FieldValue.serverTimestamp(),
      },
    });
  }

  DocumentReference<Map<String, dynamic>> _doc(Report report) =>
      _firestore.doc('feedback/${report.id}');
}
