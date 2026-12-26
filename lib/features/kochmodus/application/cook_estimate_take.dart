import 'dart:math' show max, min;

import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_consumption.dart';
import 'package:yamt/features/kochmodus/application/cook_estimate.dart';
import 'package:yamt/features/kochmodus/application/cook_line_amount.dart';
import 'package:yamt/features/kochmodus/application/cook_line_parse.dart';
import 'package:yamt/features/kochmodus/application/cook_takes.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';

/// [run] with "Nicht wiegen" of the line [lineId]. A line with a food (among
/// [items]) keeps it, loses its weight and takes from it what it needs
/// (`cookTakesFor`, P28), also beyond its stock. Else it takes nothing, and
/// its estimate is still to come; so too where the food would take nothing of
/// an amount ("1 Handvoll Nüsse" of Walnüsse in grams, not weighed yet).
/// Several foods share the need by what the other runs ([otherReservations],
/// their "nicht gewogen" takes included) leave of them.
CookRun cookWithoutWeighing(
  CookRun run,
  String lineId,
  Map<String, InventoryItem> items,
  Map<String, int> otherReservations,
) {
  final takes = switch (run.lineOf(lineId)?.settlement) {
    LineAssigned(:final takes) => takes,
    _ => const <ItemTake>[],
  };
  final held = [for (final take in takes) ?items[take.itemId]];
  if (held.isEmpty || held.length < takes.length) {
    return run.withNotWeighed(lineId);
  }
  var unweighed = run.weigh(lineId, null);
  // What a weight made the line take goes with the weight.
  if (run.lineOf(lineId)!.weighed != null) {
    unweighed = unweighed.withTakes(lineId, [
      for (final take in takes) ItemTake(itemId: take.itemId, amount: 0),
    ]);
  }
  final marked = unweighed.withEstimateNotWeighed(lineId);
  final kept = marked.lineOf(lineId)!;
  const parser = TemplateIngredientParser();
  final taken = cookTakesFor(
    run: marked,
    line: kept,
    need: cookLineNeed(
      marked,
      kept,
      parseKochmodusLine(parser, marked, kept),
      firstItem: held.first,
    ),
    items: held,
    otherReservations: otherReservations,
  );
  final nothing =
      kept.amount != 0 &&
      taken.every((take) => take.amount == 0) &&
      !held.any((item) => item.neverStocked);
  return nothing ? run.withNotWeighed(lineId) : marked.withTakes(lineId, taken);
}

/// [items] with every item that an estimate of [run] ([cookTakeIsEstimate])
/// takes holding at least what all its lines take of it, for the meals: a meal
/// counts what is in the pot, while the Vorrat gives only what it holds
/// ([cookStockTaken]).
List<InventoryItem> cookItemsWithEstimates(
  CookRun run,
  List<InventoryItem> items,
) {
  final byId = {for (final item in items) item.id: item};
  final totals = run.reservations;
  for (final line in run.lines) {
    if (line.settlement case LineAssigned(:final takes)) {
      for (final take in takes) {
        final item = byId[take.itemId];
        final total = totals[take.itemId]!;
        if (item == null ||
            total <= item.availableAmount ||
            !cookTakeIsEstimate(run, line, item)) {
          continue;
        }
        byId[item.id] = item.usesAmountProgress
            ? item.copyWith(currentAmount: total)
            : item.copyWith(quantity: total);
      }
    }
  }
  return [for (final item in items) byId[item.id]!];
}

/// What the Vorrat [items] by id give of the [totals] all pots of [run] take,
/// by item id; an item that gives nothing is left out. An estimate
/// ([cookTakeIsEstimate], such as the pick a "nicht gewogen" line kept) may be
/// taken beyond what is there, so it gets at most what the item holds and the
/// [others] cookings (`cookFirmTakes`: their "nicht gewogen" takes give way)
/// leave of it. Every other take is given as it is.
Map<String, int> cookStockTaken(
  CookRun run,
  Map<String, InventoryItem> items,
  Map<String, int> totals,
  Map<String, int> others,
) {
  final exact = <String, int>{};
  for (final line in run.lines) {
    if (line.settlement case LineAssigned(:final takes)) {
      for (final take in takes) {
        final item = items[take.itemId];
        if (item != null && !cookTakeIsEstimate(run, line, item)) {
          exact[item.id] = (exact[item.id] ?? 0) + take.amount;
        }
      }
    }
  }
  int given(String id, int total) {
    final held = items[id]?.availableAmount;
    if (held == null) return total;
    final free = max(exact[id] ?? 0, held - (others[id] ?? 0));
    return min(min(total, held), free);
  }

  return {
    for (final MapEntry(:key, :value) in totals.entries)
      if (given(key, value) > 0) key: given(key, value),
  };
}
