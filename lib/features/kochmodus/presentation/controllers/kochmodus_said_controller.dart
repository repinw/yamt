import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/kochmodus/application/cook_refill.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_actions.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_controller.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';

part 'kochmodus_said_controller.g.dart';

/// What this page can take back while cooking the [KochmodusTarget]: what the
/// lines said or typed did, the last one last, for "nein", and the lines
/// "Weglassen" took out, for "Doch dazugeben". The page's `KochmodusController`
/// listens to it, so it lasts as long as the page and stays while the cook
/// switches tabs or between guide and list. Its actions change the run through
/// that controller, which the caller hands in (it cannot read the controller
/// that listens to it).
@riverpod
class KochmodusSaidController extends _$KochmodusSaidController {
  // The lines "Weglassen" took out, as they were until then, by id.
  final _leftOut = <String, KochmodusRemoved>{};

  @override
  List<KochmodusSaid> build(KochmodusTarget target) => const [];

  /// "Weglassen": the line [lineId] stays in the run of [cooking], left out of
  /// this cooking; one that is gone or left out already stays as it is.
  /// Returns whether it worked.
  Future<bool> leaveOut(KochmodusController cooking, String lineId) =>
      cooking.change((run) {
        final line = run.lineOf(lineId);
        if (line == null || line.settlement is LineIgnored) return run;
        _leftOut[lineId] = (line: line, index: run.lines.indexOf(line));
        return run.settle(lineId, const LineIgnored());
      });

  /// The left-out [line] as it was before [leaveOut], for
  /// `KochmodusActions.undoRemove`; `null` when it was left out elsewhere, or
  /// has changed since.
  KochmodusRemoved? leftOut(CookRunLine line) {
    final removed = _leftOut[line.id];
    final unchanged =
        removed != null &&
        removed.line.copyWith(settlement: const LineIgnored()) == line;
    return unchanged ? removed : null;
  }

  /// Takes the line [said] into the run of [cooking]
  /// (`KochmodusActions.takeSaid`) with the Vorrat [items] by id and names in
  /// the language [localeCode], and keeps what it did; [stepLineIds] are the
  /// lines of the current step. `null` when it failed.
  Future<KochmodusSaid?> take(
    KochmodusController cooking,
    String said, {
    required Map<String, InventoryItem> items,
    required String localeCode,
    Set<String> stepLineIds = const {},
  }) async {
    final taken = await cooking.takeSaid(
      said,
      items: items,
      localeCode: localeCode,
      stepLineIds: stepLineIds,
    );
    if (taken != null && ref.mounted) state = [...state, taken];
    return taken;
  }

  /// "nein" in the run of [cooking]: takes back the last said line that is
  /// still as saying it left it: the new line goes, the assigned line is
  /// weighed and takes as before.
  /// A said line that changed since, as when the cook chose another food,
  /// weighed or removed it, is dropped and never undone; "nein" goes on to
  /// the one before. With none, nothing happens. Returns whether it worked.
  Future<bool> undoLast(KochmodusController cooking) async {
    final said = state;
    if (said.isEmpty) return true;
    var rest = said;
    final done = await cooking.change((run) {
      rest = said;
      while (rest.isNotEmpty) {
        final last = rest.last;
        rest = rest.sublist(0, rest.length - 1);
        if (run.lineOf(last.lineId) == last.after) {
          return _undone(run, last, cooking.refillTakes);
        }
      }
      return run;
    });
    // Said while "nein" was being stored stays.
    if (done && ref.mounted) state = [...rest, ...state.skip(said.length)];
    return done;
  }
}

// [run] without what [said] did: its new line gone, or its assigned line
// weighed, counted and taking as before ([refill]).
CookRun _undone(CookRun run, KochmodusSaid said, CookRefill refill) {
  final before = said.before;
  if (before == null) return run.removeLine(said.lineId);
  final settled = run
      .weigh(before.id, before.weighed)
      .settle(before.id, before.settlement);
  return cookRefillLine(
    _withAmountOf(
      // Settling alone would turn "zählt nicht mit" into "weggelassen".
      said.notWeighed ? settled.withNotWeighed(before.id) : settled,
      before,
      said.after,
    ),
    before.id,
    refill,
  );
}

// [run] with the amount [before] had on its line, when [after] changed it.
CookRun _withAmountOf(CookRun run, CookRunLine before, CookRunLine after) =>
    before.amount == after.amount &&
        before.amountPortions == after.amountPortions &&
        before.amountUnit == after.amountUnit
    ? run
    : run.withAmountOf(before);
