import 'package:riverpod/riverpod.dart' show ProviderListenableSelect;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/scanner/domain/models/scanned_receipt.dart';

part 'receipt_analysis_controller.g.dart';

/// How the analysis of a draft ended and is not yet answered by the cook:
/// `receipt` is the result, or null when the analysis failed.
typedef ReceiptAnalysisEnd = ({String draftId, ScannedReceipt? receipt});

/// What the analyses of this app run are doing right now.
typedef ReceiptAnalysisState = ({
  Set<String> running,
  List<ReceiptAnalysisEnd> ended,
});

/// The receipt analyses of this app run, by draft id: which ones run, and
/// which ones ended and wait for the cook's answer in the bar. Nothing is
/// stored; after an app restart nothing runs and no bar waits. The same
/// holds after the signed-in account changes: the state starts empty, so an
/// analysis of the previous account shows no bar when it ends.
@Riverpod(keepAlive: true)
class ReceiptAnalysisController extends _$ReceiptAnalysisController {
  var _lastRun = 0;
  var _runs = <String, int>{};

  @override
  ReceiptAnalysisState build() {
    // Only the account matters; a new build starts without any analysis.
    ref.watch(authStateChangesProvider.select((auth) => auth.value?.uid));
    _runs = <String, int>{};
    return (running: const {}, ended: const []);
  }

  /// The analysis of [draftId] runs. An unanswered end of an earlier
  /// analysis of it goes away. Returns the token of this run: only it can
  /// [end] the run, so a slower, older run of the same draft cannot.
  int start(String draftId) {
    final run = ++_lastRun;
    _runs[draftId] = run;
    state = (running: {...state.running, draftId}, ended: _without(draftId));
    return run;
  }

  /// The analysis [run] of [draftId] ended with [receipt], or with null when
  /// it failed. Returns false, and changes nothing, when [run] is not the
  /// current run of the draft any more: the cook discarded the draft, the
  /// account changed, or a newer analysis started.
  bool end(String draftId, int run, ScannedReceipt? receipt) {
    if (_runs[draftId] != run) return false;
    _runs.remove(draftId);
    state = (
      running: {...state.running}..remove(draftId),
      ended: [..._without(draftId), (draftId: draftId, receipt: receipt)],
    );
    return true;
  }

  /// The cook answered or acted on [draftId], or the draft is gone: it no
  /// longer runs and no bar waits for it.
  void forget(String draftId) {
    _runs.remove(draftId);
    state = (
      running: {...state.running}..remove(draftId),
      ended: _without(draftId),
    );
  }

  List<ReceiptAnalysisEnd> _without(String draftId) => [
    for (final end in state.ended)
      if (end.draftId != draftId) end,
  ];
}
