import 'dart:async';

import 'package:yamt/features/scanner/data/receipt_ai_repository.dart';
import 'package:yamt/features/scanner/domain/models/scanned_receipt.dart';

/// One call of [ScriptedReceiptAi.parseReceipt] that waits until the test
/// ends it.
class PendingParse {
  /// Creates a pending call for [paths].
  new(this.paths) {
    // A call nobody listens to any more (a discarded analysis) must not
    // surface its error as an unhandled one.
    _done.future.ignore();
  }

  /// The files the analysis was asked to read.
  final List<String> paths;

  final Completer<ScannedReceipt> _done = Completer<ScannedReceipt>();

  Future<ScannedReceipt> get future => _done.future;

  /// Whether the test has ended this call.
  bool get isDone => _done.isCompleted;

  /// Ends the call with [receipt].
  void succeed(ScannedReceipt receipt) =>
      _done.complete(receipt.copyWith(sourceFilePaths: paths));

  /// Ends the call with an error (no network, AI error).
  void fail() => _done.completeError(Exception('Parsing failed'));
}

/// A receipt AI whose every call waits until the test ends it, so that
/// several analyses can run at the same time and end in any order.
class ScriptedReceiptAi implements ReceiptAiRepository {
  /// Every call so far, in the order the app made them.
  final List<PendingParse> calls = <PendingParse>[];

  /// The calls the test has not ended yet.
  List<PendingParse> get running =>
      calls.where((c) => !c.isDone).toList(growable: false);

  /// The call that reads [path] (the first of the paths).
  PendingParse of(String path) =>
      calls.lastWhere((c) => c.paths.contains(path));

  @override
  Future<ScannedReceipt> parseReceipt(List<String> filePaths) {
    final call = PendingParse(List<String>.unmodifiable(filePaths));
    calls.add(call);
    return call.future;
  }
}
