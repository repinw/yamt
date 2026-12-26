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

/// [run] with "Nicht wiegen" of the line [lineId]. A line that takes only
/// estimates it put into the Vorrat (`InventoryItem.staysPrivate`, among
/// [items]) keeps them, loses its weight and takes from them what it needs
/// (`cookTakesFor`). Else it takes nothing, and its estimate is still to
/// come; so too where a food the cook picked would take nothing of an amount
/// ("1 Handvoll Nüsse" of Walnüsse in grams, not weighed yet).
CookRun cookWithoutWeighing(
  CookRun run,
  String lineId,
  Map<String, InventoryItem> items,
) {
  final line = run.lineOf(lineId);
  final takes = switch (line?.settlement) {
    LineAssigned(:final takes) => takes,
    _ => const <ItemTake>[],
  };
  final estimates = [
    for (final take in takes)
      if (items[take.itemId] case final item?
          when line!.addedItemIds.contains(item.id) && item.staysPrivate)
        item,
  ];
  if (estimates.isEmpty || estimates.length < takes.length) {
    return run.withNotWeighed(lineId);
  }
  final marked = run.weigh(lineId, null).withEstimateNotWeighed(lineId);
  final kept = marked.lineOf(lineId)!;
  const parser = TemplateIngredientParser();
  final taken = cookTakesFor(
    run: marked,
    line: kept,
    need: cookLineNeed(
      marked,
      kept,
      parseKochmodusLine(parser, marked, kept),
      firstItem: estimates.first,
    ),
    items: estimates,
    otherReservations: const {},
  );
  final nothing =
      kept.amount != 0 &&
      taken.every((take) => take.amount == 0) &&
      !estimates.any((item) => item.neverStocked);
  return nothing ? run.withNotWeighed(lineId) : marked.withTakes(lineId, taken);
}

/// [items] with every estimate of [run] ([cookTakeIsEstimate]) holding at
/// least what its line takes of it, for the meals: a meal counts what is in
/// the pot, while the Vorrat gives only what it holds.
List<InventoryItem> cookItemsWithEstimates(
  CookRun run,
  List<InventoryItem> items,
) {
  final byId = {for (final item in items) item.id: item};
  for (final line in run.lines) {
    if (line.settlement case LineAssigned(:final takes)) {
      for (final take in takes) {
        final item = byId[take.itemId];
        if (item == null ||
            take.amount <= item.availableAmount ||
            !cookTakeIsEstimate(run, line, item)) {
          continue;
        }
        byId[item.id] = item.usesAmountProgress
            ? item.copyWith(currentAmount: take.amount)
            : item.copyWith(quantity: take.amount);
      }
    }
  }
  return [for (final item in items) byId[item.id]!];
}
