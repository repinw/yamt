import 'dart:async';
import 'dart:io';

import 'package:yamt/features/scanner/data/receipt_draft_repository.dart';
import 'package:yamt/features/scanner/domain/models/receipt_draft.dart';
import 'package:yamt/features/scanner/domain/models/scanned_receipt.dart';

/// In-memory stand-in for [ReceiptDraftRepository] with real asynchronous
/// streams, for widget tests (real file access never completes in their
/// fake-async zone). Copies nothing; keeps the paths it is given, and like
/// the real repository it lists only the drafts of one uid.
class InMemoryDraftStore implements ReceiptDraftRepository {
  final Map<String, ReceiptDraft> _drafts = <String, ReceiptDraft>{};
  final Map<String, String> _owners = <String, String>{};
  final Map<String, int> _runs = <String, int>{};
  final _changes = StreamController<void>.broadcast();
  var _counter = 0;

  /// While set, `create` waits for it.
  Completer<void>? holdCreate;

  /// While true, `watch` ends with an error instead of a list.
  bool failList = false;

  /// While true, `load` throws.
  bool failLoad = false;

  /// While true, `saveAnalysis` throws.
  bool failSaveAnalysis = false;

  /// Every call of `discard`, by draft id.
  final List<String> discarded = <String>[];

  /// Every call of `finish`, by draft id.
  final List<String> finished = <String>[];

  @override
  Directory get root => Directory('/in-memory-drafts');

  /// Synchronous view of the drafts of [uid].
  List<ReceiptDraft> current(String uid) => [
    for (final draft in _drafts.values)
      if (_owners[draft.id] == uid) draft,
  ];

  /// Puts a ready-made draft of [uid] into the store.
  void seed(ReceiptDraft draft, {String uid = 'u1'}) {
    _drafts[draft.id] = draft;
    _owners[draft.id] = uid;
    _changes.add(null);
  }

  @override
  Future<ReceiptDraft> create({
    required String uid,
    required List<String> sourcePaths,
    required DateTime takenAt,
  }) async {
    await holdCreate?.future;
    final draft = ReceiptDraft(
      id: 'draft-${++_counter}',
      takenAt: takenAt,
      filePaths: List<String>.of(sourcePaths),
    );
    seed(draft, uid: uid);
    return draft;
  }

  @override
  Future<ReceiptDraft?> load(String draftId) async {
    if (failLoad) throw Exception('draft cannot be loaded');
    return _drafts[draftId];
  }

  @override
  Stream<List<ReceiptDraft>> watch(String uid) async* {
    if (failList) throw Exception('drafts cannot be listed');
    yield current(uid);
    await for (final _ in _changes.stream) {
      yield current(uid);
    }
  }

  void _replace(String id, ReceiptDraft Function(ReceiptDraft draft) change) {
    final old = _drafts[id];
    if (old == null) return;
    _drafts[id] = change(old);
    _changes.add(null);
  }

  ReceiptDraft _copy(
    ReceiptDraft d, {
    ScannedReceipt? receipt,
    Set<String>? saved,
    Set<String>? aliased,
    Map<String, String>? shared,
  }) => ReceiptDraft(
    id: d.id,
    takenAt: d.takenAt,
    filePaths: d.filePaths,
    receipt: receipt ?? d.receipt,
    savedLineIds: saved ?? d.savedLineIds,
    aliasLineIds: aliased ?? d.aliasLineIds,
    sharedProducts: shared ?? d.sharedProducts,
    unreadable: d.unreadable,
  );

  @override
  int beginAnalysis(String draftId) =>
      _runs.update(draftId, (run) => run + 1, ifAbsent: () => 1);

  @override
  Future<void> saveAnalysis(
    String draftId,
    int run,
    ScannedReceipt receipt,
  ) async {
    if (failSaveAnalysis) throw Exception('analysis cannot be kept');
    if (_runs[draftId] != run) return;
    _replace(draftId, (d) => _copy(d, receipt: receipt));
  }

  @override
  Future<void> saveReview(String draftId, ScannedReceipt receipt) async =>
      _replace(draftId, (d) => _copy(d, receipt: receipt));

  @override
  Future<void> markItemsSaved(String draftId, Set<String> lineIds) async =>
      _replace(
        draftId,
        (d) => _copy(d, saved: {...d.savedLineIds, ...lineIds}),
      );

  @override
  Future<void> markAliasesSaved(String draftId, Set<String> lineIds) async =>
      _replace(
        draftId,
        (d) => _copy(d, aliased: {...d.aliasLineIds, ...lineIds}),
      );

  @override
  Future<void> markProductsShared(
    String draftId,
    Map<String, String> productOfLine,
  ) async => _replace(
    draftId,
    (d) => _copy(d, shared: {...d.sharedProducts, ...productOfLine}),
  );

  @override
  Future<void> discard(String draftId) async {
    discarded.add(draftId);
    _drop(draftId);
  }

  @override
  Future<void> finish(String draftId) async {
    finished.add(draftId);
    _drop(draftId);
  }

  void _drop(String draftId) {
    _drafts.remove(draftId);
    _owners.remove(draftId);
    _runs.remove(draftId);
    _changes.add(null);
  }
}
