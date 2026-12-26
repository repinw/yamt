import 'package:collection/collection.dart';
import 'package:riverpod/riverpod.dart' show ProviderListenableSelect;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/utils/log_failure.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/kochmodus/application/cook_estimate_take.dart';
import 'package:yamt/features/kochmodus/application/cook_refill.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_actions.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_controller.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/recipes/application/cook_run_providers.dart';
import 'package:yamt/features/recipes/data/cook_run_repository.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/cook_run_rest.dart';

part 'kochmodus_said_controller.g.dart';

/// A line this page took out: `removed`, as it was until then, and what taking
/// it out left of it, the line `left`, whether it is "Nicht wiegen"
/// (`notWeighed`) and its swap (`swappedTo`).
typedef _TakenOut = ({
  KochmodusRemoved removed,
  CookRunLine left,
  bool notWeighed,
  String? swappedTo,
});

/// What this page can take back while cooking the [KochmodusTarget]: what the
/// lines said or typed did, the last one last, for "nein", and the lines that
/// "Weglassen" or "Nicht wiegen" took out, as they were, until they change
/// again. The page's `KochmodusController` listens to it, so it lasts as long
/// as the page and stays while the cook switches tabs or between guide and
/// list. Its actions change the run through that controller, which the caller
/// hands in (it cannot read the controller that listens to it).
@riverpod
class KochmodusSaidController extends _$KochmodusSaidController {
  // The lines taken out, by id.
  final _takenOut = <String, _TakenOut>{};

  @override
  List<KochmodusSaid> build(KochmodusTarget target) {
    // Any later change of a line, from this page or elsewhere, voids what the
    // page remembers of it: an earlier item never comes back by itself.
    ref.listen(
      cookRunsProvider.select(
        (runs) =>
            runs.value?.firstWhereOrNull((run) => run.id == target.cookRunId),
      ),
      (_, run) {
        if (run == null) return;
        _takenOut.removeWhere(
          (id, taken) =>
              run.lineOf(id) != taken.left ||
              run.isNotWeighed(id) != taken.notWeighed ||
              run.swapOf(id) != taken.swappedTo,
        );
      },
    );
    return const [];
  }

  /// "Weglassen" of the line [lineId] in the run of [cooking], or with
  /// [notWeighed] "Nicht wiegen" (`cookWithoutWeighing`): the line stays. It
  /// is remembered as it was before, also as "nicht gewogen" before
  /// "Weglassen". A line that is gone, or left out already, stays as it is for
  /// "Weglassen". Returns whether it worked.
  Future<bool> leaveOut(
    KochmodusController cooking,
    String lineId, {
    bool notWeighed = false,
  }) {
    final view = cooking.viewWithoutRest(lineId);
    return cooking.change((stored) {
      // Neither way leaves anything of the line to buy.
      final run = stored.withoutRest(lineId);
      final line = run.lineOf(lineId);
      if (line == null) return run;
      final counts = line.settlement is! LineIgnored;
      final wasNotWeighed = run.isNotWeighed(lineId);
      final left = notWeighed
          ? cookWithoutWeighing(
              run,
              lineId,
              view?.items ?? const {},
              view?.allReservations ?? const {},
            )
          : counts || wasNotWeighed
          ? run.settle(lineId, const LineIgnored())
          : run;
      // "Nicht wiegen" on a left-out line keeps what is remembered of it.
      final removed = counts || (wasNotWeighed && !notWeighed)
          ? (
              line: line,
              index: run.lines.indexOf(line),
              notWeighed: wasNotWeighed,
              swappedTo: run.swapOf(lineId),
            )
          : before(line);
      if (removed != null) {
        _takenOut[lineId] = (
          removed: removed,
          left: left.lineOf(lineId)!,
          notWeighed: left.isNotWeighed(lineId),
          swappedTo: left.swapOf(lineId),
        );
      }
      return left;
    });
  }

  /// [line], taken out by [leaveOut], as it was until then, for
  /// `KochmodusActions.undoRemove`; `null` when it was taken out elsewhere, or
  /// has changed since.
  KochmodusRemoved? before(CookRunLine line) {
    final taken = _takenOut[line.id];
    return taken?.left == line ? taken?.removed : null;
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
    // Nothing to take back while the food is still asked for ([keepWeighed]).
    if (taken != null && taken.askGrams == null && ref.mounted) {
      state = [...state, taken];
    }
    return taken;
  }

  /// Keeps for "nein" what grams said for the line [before] did, which was
  /// [notWeighed] or left out, as stored by now. Returns whether
  /// anything was stored.
  Future<bool> keepWeighed(
    CookRunLine before, {
    required bool notWeighed,
  }) async {
    if (!ref.mounted) return false;
    final CookRun? run;
    try {
      run = await ref.read(cookRunRepositoryProvider).load(target.cookRunId);
    } on Object catch (error, stackTrace) {
      logFailure('Failed to load.', '$runtimeType', error, stackTrace);
      return false;
    }
    final after = run?.lineOf(before.id);
    if (!ref.mounted || after == null || after == before) return false;
    state = [
      ...state,
      (
        lineId: before.id,
        before: before,
        after: after,
        notWeighed: notWeighed,
        swappedTo: run!.swapOf(before.id),
        askGrams: null,
      ),
    ];
    return true;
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
        if (run.lineOf(last.lineId) == last.after &&
            run.swapOf(last.lineId) == last.swappedTo) {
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
      // Settling alone would drop "nicht gewogen".
      switch (before.settlement) {
        _ when !said.notWeighed => settled,
        LineAssigned() => settled.withEstimateNotWeighed(before.id),
        _ => settled.withNotWeighed(before.id),
      },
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
