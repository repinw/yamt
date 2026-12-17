import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:riverpod/riverpod.dart' show ProviderListenableSelect;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/scanner/data/receipt_draft_directory.dart';
import 'package:yamt/features/scanner/domain/models/receipt_draft.dart';
import 'package:yamt/features/scanner/domain/models/scanned_receipt.dart';

part 'receipt_draft_repository.g.dart';

const _temporarySuffix = '.tmp';
const _trashSuffix = '.trash';

/// Provider for [ReceiptDraftRepository].
///
/// `main.dart` overrides it with a directory under the app documents, which
/// the system keeps. Tests override it with a directory of their own.
@Riverpod(keepAlive: true)
ReceiptDraftRepository receiptDraftRepository(Ref ref) {
  throw UnimplementedError(
    'Override receiptDraftRepositoryProvider with a draft directory.',
  );
}

/// The unfinished receipts of the signed-in account, again after every
/// change. Empty while nobody is signed in.
@Riverpod(retry: _noRetry)
Stream<List<ReceiptDraft>> receiptDrafts(Ref ref) {
  final uid = ref.watch(
    authStateChangesProvider.select((auth) => auth.value?.uid),
  );
  if (uid == null) return Stream.value(const <ReceiptDraft>[]);
  return ref.watch(receiptDraftRepositoryProvider).watch(uid);
}

/// Keeps unfinished receipts as files under [root], one directory per draft:
/// `<uid>/<takenAt in microseconds>_<draft id>/`.
///
/// The account comes from the directory name alone, so a draft whose files
/// cannot be read still lists, with its photos. The files of one draft are
/// described at [ReceiptDraftDirectory].
class ReceiptDraftRepository {
  /// Creates a repository that keeps every draft under [root].
  new({required this.root});

  /// The directory that holds the state of every draft.
  final Directory root;

  final _changes = StreamController<void>.broadcast();
  final _analysisRuns = <String, int>{};
  late final Future<void> _ready = _removeLeftovers();
  Future<void> _writes = Future<void>.value();

  /// Copies [sourcePaths] into a new draft of [uid].
  Future<ReceiptDraft> create({
    required String uid,
    required List<String> sourcePaths,
    required DateTime takenAt,
  }) async {
    await _ready;
    final id = const Uuid().v4();
    final directory = Directory(
      '${_userDirectory(uid).path}/${ReceiptDraftDirectory.nameOf(id, takenAt)}',
    );
    final temporary = Directory('${directory.path}$_temporarySuffix');
    try {
      await temporary.create(recursive: true);
      for (var index = 0; index < sourcePaths.length; index++) {
        await File(sourcePaths[index]).copy(
          '${temporary.path}/${ReceiptDraftDirectory.pageName(index, sourcePaths[index])}',
        );
      }
      await temporary.rename(directory.path);
    } on Object {
      await _delete(temporary);
      rethrow;
    }
    _changes.add(null);
    return await ReceiptDraftDirectory(directory).read();
  }

  /// The draft [draftId], or null when there is none.
  Future<ReceiptDraft?> load(String draftId) async {
    await _ready;
    final directory = await _find(draftId);
    if (directory == null) return null;
    return await ReceiptDraftDirectory(directory).read();
  }

  /// The drafts of [uid], again after every change.
  Stream<List<ReceiptDraft>> watch(String uid) {
    late final StreamController<List<ReceiptDraft>> controller;
    StreamSubscription<void>? changes;
    var emitted = Future<void>.value();
    void emit() {
      emitted = emitted.then((_) async {
        try {
          final drafts = await _list(uid);
          if (!controller.isClosed) controller.add(drafts);
        } on Object catch (error, stackTrace) {
          if (!controller.isClosed) controller.addError(error, stackTrace);
        }
      });
    }

    controller = StreamController<List<ReceiptDraft>>(
      onListen: () {
        changes = _changes.stream.listen((_) => emit());
        emit();
      },
      onCancel: () => changes?.cancel(),
    );
    return controller.stream;
  }

  /// Starts an analysis of [draftId] and returns its run number. Only the
  /// latest run can save its result, so a run that finishes after a newer
  /// one started cannot replace what the newer one gave the cook.
  int beginAnalysis(String draftId) =>
      _analysisRuns.update(draftId, (run) => run + 1, ifAbsent: () => 1);

  /// Stores the analysis result of [run], unless a newer run started.
  Future<void> saveAnalysis(String draftId, int run, ScannedReceipt receipt) =>
      _writeInDraft(draftId, (directory) async {
        if (_analysisRuns[draftId] != run) return;
        await _replaceFile(
          ReceiptDraftDirectory(directory).receiptFile,
          jsonEncode(receipt.toJson()),
        );
      });

  /// Stores the receipt as the cook reviewed it so far.
  Future<void> saveReview(String draftId, ScannedReceipt receipt) =>
      _writeInDraft(
        draftId,
        (directory) => _replaceFile(
          ReceiptDraftDirectory(directory).receiptFile,
          jsonEncode(receipt.toJson()),
        ),
      );

  /// Records that a save wrote the Vorrat items of the lines [lineIds].
  Future<void> markItemsSaved(String draftId, Set<String> lineIds) =>
      _addLines(draftId, (draft) => draft.savedLinesFile, lineIds);

  /// Records that a save wrote the aliases of the lines [lineIds].
  Future<void> markAliasesSaved(String draftId, Set<String> lineIds) =>
      _addLines(draftId, (draft) => draft.aliasLinesFile, lineIds);

  /// Records that a save shared the products [productOfLine], by line ID. A
  /// line that is recorded again keeps the newest product.
  Future<void> markProductsShared(
    String draftId,
    Map<String, String> productOfLine,
  ) => _writeInDraft(draftId, (directory) async {
    final draft = ReceiptDraftDirectory(directory);
    final shared = await draft.readSharedProducts();
    await _replaceFile(
      draft.sharedProductsFile,
      jsonEncode({...shared, ...productOfLine}),
    );
  });

  /// Deletes the draft and its files.
  Future<void> discard(String draftId) {
    _analysisRuns.remove(draftId);
    return _writeInDraft(draftId, (directory) async {
      // A kill during the delete must not leave a draft that lists again.
      final trash = '${directory.path}$_trashSuffix';
      await directory.rename(trash);
      await Directory(trash).delete(recursive: true);
    });
  }

  /// Ends the draft and keeps its files.
  Future<void> finish(String draftId) {
    _analysisRuns.remove(draftId);
    return _writeInDraft(
      draftId,
      (directory) => ReceiptDraftDirectory(directory).finishedFile.create(),
    );
  }

  Future<void> _addLines(
    String draftId,
    File Function(ReceiptDraftDirectory draft) fileOf,
    Set<String> lineIds,
  ) => _writeInDraft(draftId, (directory) async {
    final draft = ReceiptDraftDirectory(directory);
    final file = fileOf(draft);
    final lines = await draft.readLines(file);
    await _replaceFile(file, jsonEncode({...lines, ...lineIds}.toList()));
  });

  Directory _userDirectory(String uid) =>
      Directory('${root.path}/${Uri.encodeComponent(uid)}');

  Future<List<ReceiptDraft>> _list(String uid) async {
    await _ready;
    final directories = await _draftDirectories(_userDirectory(uid));
    final drafts = [
      for (final directory in directories)
        await ReceiptDraftDirectory(directory).read(),
    ];
    return drafts..sort((a, b) => a.takenAt.compareTo(b.takenAt));
  }

  /// The directories of the unfinished drafts in [parent].
  Future<List<Directory>> _draftDirectories(Directory parent) async {
    final directories = <Directory>[];
    await for (final entry in ReceiptDraftDirectory.entriesOf(parent)) {
      if (entry is Directory &&
          ReceiptDraftDirectory.isDraftName(entry.path.split('/').last) &&
          !await ReceiptDraftDirectory(entry).isFinished()) {
        directories.add(entry);
      }
    }
    return directories;
  }

  Future<Directory?> _find(String draftId) async {
    await for (final user in ReceiptDraftDirectory.entriesOf(root)) {
      if (user is! Directory) continue;
      for (final directory in await _draftDirectories(user)) {
        if (directory.path.endsWith('_$draftId')) return directory;
      }
    }
    return null;
  }

  /// Removes what a kill left half done: drafts still being copied, and
  /// drafts that were being deleted.
  Future<void> _removeLeftovers() async {
    await for (final user in ReceiptDraftDirectory.entriesOf(root)) {
      if (user is! Directory) continue;
      await for (final entry in ReceiptDraftDirectory.entriesOf(user)) {
        final name = entry.path.split('/').last;
        if (entry is Directory &&
            (name.endsWith(_temporarySuffix) || name.endsWith(_trashSuffix))) {
          await _delete(entry);
        }
      }
    }
  }

  Future<void> _delete(Directory directory) async {
    try {
      await directory.delete(recursive: true);
    } on PathNotFoundException {
      // Already gone.
    }
  }

  /// Runs [change] on the directory of [draftId] after the earlier writes, and
  /// tells the watchers. Does nothing when the draft is gone.
  Future<void> _writeInDraft(
    String draftId,
    Future<void> Function(Directory directory) change,
  ) {
    final done = _writes.then((_) async {
      await _ready;
      final directory = await _find(draftId);
      if (directory == null) return;
      await change(directory);
      _changes.add(null);
    });
    _writes = done.then((_) {}, onError: (Object _) {});
    return done;
  }

  Future<void> _replaceFile(File file, String content) async {
    final temporary = File('${file.path}$_temporarySuffix');
    await temporary.writeAsString(content, flush: true);
    await temporary.rename(file.path);
  }
}

// A list that fails shows its error line at once, not after the retries.
Duration? _noRetry(int retryCount, Object error) => null;
