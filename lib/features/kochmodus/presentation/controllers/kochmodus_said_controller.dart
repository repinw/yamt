import 'package:collection/collection.dart';
import 'package:riverpod/riverpod.dart' show ProviderListenableSelect;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/utils/log_failure.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/kochmodus/application/cook_estimate_take.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_actions.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_controller.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_run_undo.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/recipes/application/cook_run_providers.dart';
import 'package:yamt/features/recipes/data/cook_run_repository.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/cook_run_rest.dart';

part 'kochmodus_said_controller.g.dart';

/// What this page can take back while cooking the [KochmodusTarget]: what the
/// lines said or typed did, the last one last, for "nein", and the lines that
/// "Weglassen" or "Nicht wiegen" took out, as they were, until they change
/// again. The page's `KochmodusController` listens to it, so it lasts as long
/// as the page and stays while the cook switches tabs or between guide and
/// list. Its actions change the run through that controller, which the caller
/// hands in (it cannot read the controller that listens to it).
@riverpod
class KochmodusSaidController extends _$KochmodusSaidController {
  // The lines taken out, by id, for "Doch dazugeben" and for "Doch wiegen".
  final _takenOut = <String, KochmodusTakenOut>{};
  final _unweighed = <String, KochmodusUnweighed>{};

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
        _unweighed.removeWhere(
          (id, it) =>
              !kochmodusStillUnweighed(run, id, it, _takenOut[id]?.removed),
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
    final earlier = _takenOut[lineId];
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
      if (notWeighed && !wasNotWeighed) {
        final rest = stored.lines.indexWhere(
          (each) => each.id == cookRestLineId(lineId),
        );
        _unweighed[lineId] = (
          line: stored.lineOf(lineId)!,
          swappedTo: stored.swapOf(lineId),
          rest: rest < 0 || stored.lines[rest].settlement is! LineShopping
              ? null
              : (line: stored.lines[rest], index: rest),
          takenOut: earlier,
          after: [left.lineOf(lineId)!],
          portions: stored.portions,
        );
      }
      return left;
    });
  }

  /// The estimate of the line [lineId] lands as [line] ("Nicht wiegen"), which
  /// is no other change of it for "Doch wiegen".
  void estimateLands(String lineId, CookRunLine line) =>
      _unweighed[lineId]?.after.add(line);

  /// Whether "Doch wiegen" of the line [lineId] of [cooking] needs no question:
  /// this page knows the line as it was before "Nicht wiegen" and it was not
  /// open then, or, where the page does not know it, the line takes food the
  /// cook chose (`kochmodusTakesChosenFood`).
  bool canWeighAgain(KochmodusController cooking, String lineId) {
    if (_unweighed[lineId] case final it?) {
      return it.line.settlement is! LineOpen;
    }
    final view = cooking.viewWithoutRest(lineId);
    final line = view?.run.lineOf(lineId);
    return line != null && kochmodusTakesChosenFood(line, view!.items);
  }

  /// "Doch wiegen" of the line [lineId] in the run of [cooking]: the line is as
  /// it was before "Nicht wiegen", with its rest on the shopping list; where
  /// the page does not know that, it counts again with the food the cook chose
  /// (`kochmodusCountedAgain`). Returns the items its estimate put into the
  /// Vorrat since, which the caller takes out again; `null` when it failed.
  Future<Set<String>?> weighAgain(
    KochmodusController cooking,
    String lineId,
  ) async {
    final it = _unweighed[lineId];
    final items = cooking.viewWithoutRest(lineId)?.items ?? const {};
    var estimates = <String>{};
    final done = await cooking.change((stored) {
      final leftOut = _takenOut[lineId]?.removed;
      if (it == null || !kochmodusStillUnweighed(stored, lineId, it, leftOut)) {
        final line = stored.lineOf(lineId);
        return line != null &&
                stored.isNotWeighed(lineId) &&
                kochmodusTakesChosenFood(line, items)
            ? kochmodusCountedAgain(stored, lineId, cooking.refillTakes)
            : stored;
      }
      estimates = {...stored.lineOf(lineId)!.addedItemIds}
        ..removeAll(it.line.addedItemIds);
      final run = kochmodusWeighedAgain(stored, it, dropped: estimates);
      if (it.takenOut case final earlier?) _takenOut[lineId] = earlier;
      return run;
    });
    return done ? estimates : null;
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
          return kochmodusUndone(run, last, cooking.refillTakes);
        }
      }
      return run;
    });
    // Said while "nein" was being stored stays.
    if (done && ref.mounted) state = [...rest, ...state.skip(said.length)];
    return done;
  }
}
