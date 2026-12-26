import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/kochmodus/application/cook_refill.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_actions.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';

/// The rest of a line on the shopping list: its own `line`, at `index` of the
/// run.
typedef KochmodusRest = ({CookRunLine line, int index});

/// A line this page took out: `removed`, as it was until then, and what taking
/// it out left of it, the line `left`, whether it is "Nicht wiegen"
/// (`notWeighed`) and its swap (`swappedTo`).
typedef KochmodusTakenOut = ({
  KochmodusRemoved removed,
  CookRunLine left,
  bool notWeighed,
  String? swappedTo,
});

/// A line "Nicht wiegen" took out, for "Doch wiegen": the `line` as it was
/// until then, its swap (`swappedTo`), the `rest` it had on the shopping list,
/// what was `takenOut` of it before, `after`, the line as "Nicht wiegen"
/// left it and as its estimate makes it, and the run's `portions` then.
typedef KochmodusUnweighed = ({
  CookRunLine line,
  String? swappedTo,
  KochmodusRest? rest,
  KochmodusTakenOut? takenOut,
  List<CookRunLine> after,
  int portions,
});

/// Whether [run] still has the line [id] as "Nicht wiegen" left it ([it]) or
/// its estimate made it, or as "Weglassen" on the page took it out of that
/// ([leftOut]). With other portions since, the line and its rest of then no
/// longer fit.
bool kochmodusStillUnweighed(
  CookRun run,
  String id,
  KochmodusUnweighed it,
  KochmodusRemoved? leftOut,
) {
  if (run.portions != it.portions) return false;
  if (run.isNotWeighed(id) &&
      run.swapOf(id) == it.swappedTo &&
      it.after.contains(run.lineOf(id))) {
    return true;
  }
  return leftOut != null &&
      leftOut.notWeighed &&
      it.after.contains(leftOut.line);
}

/// [run] with the line of [it] exactly as it was before "Nicht wiegen" ("Doch
/// wiegen"), with what it took of each item then, its swap and its rest. The
/// items [dropped], which its estimate put into the Vorrat, move to
/// `CookRun.droppedItemIds`, so finish and discard still delete one that the
/// removal right after does not reach.
CookRun kochmodusWeighedAgain(
  CookRun run,
  KochmodusUnweighed it, {
  required Set<String> dropped,
}) {
  var restored = run.restoreLine(
    it.line,
    index: run.lines.indexWhere((each) => each.id == it.line.id),
    notWeighed: false,
    swappedTo: it.swappedTo,
  );
  if (it.rest case final rest?) {
    restored = restored.restoreLine(
      rest.line,
      index: rest.index,
      notWeighed: false,
      swappedTo: null,
    );
  }
  return restored.copyWith(
    droppedItemIds: [...restored.droppedItemIds, ...dropped],
  );
}

/// Whether [line], which is "nicht gewogen", takes food the cook chose, all of
/// it still among [items]: not the app's estimate, a food put into the Vorrat
/// for this line that never was stock (`InventoryItem.neverStocked`).
bool kochmodusTakesChosenFood(
  CookRunLine line,
  Map<String, InventoryItem> items,
) => switch (line.settlement) {
  LineAssigned(:final takes) =>
    takes.isNotEmpty &&
        takes.every((take) {
          final item = items[take.itemId];
          return item != null &&
              !(item.neverStocked && line.addedItemIds.contains(item.id));
        }),
  LineOpen() || LineShopping() || LineIgnored() => false,
};

/// [run] with the "nicht gewogen" line [lineId] counting again with the food
/// it takes: no longer "nicht gewogen", its takes filled anew ([refill]) for
/// the amount and portions of now.
CookRun kochmodusCountedAgain(CookRun run, String lineId, CookRefill refill) {
  final items = switch (run.lineOf(lineId)?.settlement) {
    LineAssigned(:final takes) => [for (final take in takes) take.itemId],
    _ => const <String>[],
  };
  // Taken from nothing first: where the line's amount says nothing to the
  // food, a refill would keep what "nicht gewogen" took.
  return refill(
    run.settle(
      lineId,
      LineAssigned([for (final id in items) ItemTake(itemId: id, amount: 0)]),
    ),
    lineId,
    items,
  );
}

/// [run] without what [said] did ("nein"): its new line gone, or its assigned
/// line weighed, counted and taking as before ([refill]).
CookRun kochmodusUndone(CookRun run, KochmodusSaid said, CookRefill refill) {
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
