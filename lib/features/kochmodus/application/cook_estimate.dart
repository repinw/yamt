import 'dart:math' show max, min;

import 'package:collection/collection.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_consumption.dart';
import 'package:yamt/features/inventory/domain/recipe_estimate.dart';
import 'package:yamt/features/kochmodus/application/cook_line_amount.dart';
import 'package:yamt/features/kochmodus/application/cook_line_parse.dart';
import 'package:yamt/features/kochmodus/application/cook_pick_need.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';

/// Whether [line] of [run] takes [item] as an estimate: it stands for what is
/// in the pot, so the line takes of it what it needs, also beyond its stock.
/// So does any food a "nicht gewogen" line takes, such as the pick it kept
/// (P28), and a plain food or AI estimate put into the Vorrat for this line
/// (`InventoryItem.staysPrivate`) that was made only for this cooking
/// (`InventoryItem.neverStocked`, "Mit KI schätzen" in one tap) or is on a
/// line that is "nicht gewogen" or weighed.
bool cookTakeIsEstimate(CookRun run, CookRunLine line, InventoryItem item) {
  final notWeighed = run.isNotWeighed(line.id);
  return (notWeighed && _takenOf(line).containsKey(item.id)) ||
      (line.addedItemIds.contains(item.id) &&
          item.staysPrivate &&
          (notWeighed || item.neverStocked || line.weighed != null));
}

// What [line] takes, by item id.
Map<String, int> _takenOf(CookRunLine line) => {
  if (line.settlement case LineAssigned(:final takes))
    for (final take in takes) take.itemId: take.amount,
};

/// The takes of [line] of [run] from [items] that are all estimates
/// ([cookTakeIsEstimate]) and need no filling by stock: of one item what
/// [cookEstimateTake] says. Several picks a "nicht gewogen" line kept (P28)
/// keep their takes where those are the [need] together and only the last is
/// more than is [available]; else each gives what is [available] in their
/// order, and the last the rest, also beyond its stock. `null` for any other
/// line.
List<ItemTake>? cookEstimateTakes(
  CookRun run,
  CookRunLine line,
  TemplateIngredientRequirement? need,
  List<InventoryItem> items,
  int Function(InventoryItem item) available,
) {
  if (!items.every((item) => cookTakeIsEstimate(run, line, item))) return null;
  if (items.length == 1) return [cookEstimateTake(line, need, items.single)];
  if (!run.isNotWeighed(line.id)) return null;
  final taken = _takenOf(line);
  final needed = _alike(items)
      ? cookEstimateAmount(need, items.first, line.conversion)
      : null;
  // The split stays while it adds up and every food but the last, which takes
  // the rest, still has its part.
  final fits = items
      .take(items.length - 1)
      .every((item) => (taken[item.id] ?? 0) <= available(item));
  if (needed == null || (fits && taken.values.sum == needed)) {
    return [
      for (final item in items)
        ItemTake(itemId: item.id, amount: taken[item.id] ?? 0),
    ];
  }
  var left = needed;
  final takes = <ItemTake>[];
  for (final item in items) {
    final amount = item == items.last ? left : min(left, available(item));
    takes.add(ItemTake(itemId: item.id, amount: amount));
    left -= amount;
  }
  return takes;
}

// Whether [items] are kept in one measure, so that one amount fills them.
bool _alike(List<InventoryItem> items) => items.every(
  (item) =>
      cookSameMeasure(item.amountUnit, items.first.amountUnit) &&
      cookAmountScale(item) == cookAmountScale(items.first),
);

/// What the page suggests for [line] of [run] when its text names no amount
/// ("≈ 3 g"): the recipe's rough weight [weight] of the whole line, scaled from
/// the run's base portions to its portions, at least 1. `null` without such a
/// weight, on a line the cook added, and on one the cook gave an amount.
TemplateIngredientRequirement? cookSuggestedNeed(
  CookRun run,
  CookRunLine line,
  RecipeLineWeight? weight,
) {
  if (weight == null ||
      line.origin != CookLineOrigin.recipe ||
      line.amount != null) {
    return null;
  }
  final scaled = weight.amount * run.portions / max(1, run.basePortions);
  return TemplateIngredientRequirement(
    amount: max(1, scaled.round()),
    unit: switch (weight.unit) {
      RecipeLineWeightUnit.gram => TemplateIngredientUnit.gram,
      RecipeLineWeightUnit.milliliter => TemplateIngredientUnit.milliliter,
    },
    name: line.text,
  );
}

/// What [line] of [run] needs of [items]: its own [need], or, where a "nicht
/// gewogen" line has none and takes its one item as an estimate, what the page
/// suggests ([cookSuggestedNeed] of [weight]), so that estimate follows the
/// portions like any other.
TemplateIngredientRequirement? cookNeedOfEstimate(
  CookRun run,
  CookRunLine line,
  TemplateIngredientRequirement? need,
  List<InventoryItem> items,
  RecipeLineWeight? weight,
) {
  if (need != null ||
      !run.isNotWeighed(line.id) ||
      items.length != 1 ||
      !cookTakeIsEstimate(run, line, items.single)) {
    return need;
  }
  return cookSuggestedNeed(run, line, weight);
}

/// [after] with the estimates ([cookTakeIsEstimate], among [items]) that the
/// line [id] takes grown since [before] as its need grew, and without a need
/// as the portions did. The refill that follows takes what the food can say of
/// the need anyway; this is what stays where it cannot ("2 Tassen Reis" from a
/// food kept in grams, "Salz und Pfeffer").
CookRun cookGrownEstimate(
  CookRun before,
  CookRun after,
  String id,
  Iterable<InventoryItem> items,
) {
  final line = after.lineOf(id)!;
  final settlement = line.settlement;
  if (settlement is! LineAssigned) return after;
  final growth = switch ((_needOf(before, id), _needOf(after, id))) {
    (null, null) => after.portions / before.portions,
    (final was?, final now?) when was.amount > 0 && was.unit == now.unit =>
      _countOf(now) / _countOf(was),
    _ => null,
  };
  if (growth == null) return after;
  final byId = {for (final item in items) item.id: item};
  // Several picks a "nicht gewogen" line kept are not scaled where the refill
  // can fill them anew, the first up to what it holds (`cookEstimateTakes`).
  final picks = [for (final take in settlement.takes) ?byId[take.itemId]];
  if (picks.length > 1 &&
      after.isNotWeighed(id) &&
      _alike(picks) &&
      cookEstimateAmount(_needOf(after, id), picks.first, line.conversion) !=
          null) {
    return after;
  }
  return after.withTakes(id, [
    for (final take in settlement.takes)
      if (byId[take.itemId] case final item?
          when cookTakeIsEstimate(after, line, item))
        ItemTake(
          itemId: take.itemId,
          // Never below 1 by rounding, as `assignEstimate` before it lands.
          amount: max(
            take.amount > 0 && growth > 0 ? 1 : 0,
            (take.amount * growth).round(),
          ),
        )
      else
        take,
  ]);
}

TemplateIngredientRequirement? _needOf(CookRun run, String id) {
  final line = run.lineOf(id)!;
  const parser = TemplateIngredientParser();
  return cookLineNeed(run, line, parseKochmodusLine(parser, run, line));
}

double _countOf(TemplateIngredientRequirement need) =>
    need.exactQuantity ?? need.amount.toDouble();

/// What [line] takes of its estimate [food] for [need]: that amount, so 0 for
/// an amount of 0. Where nothing can say [need] ("etwas Öl"), what it takes of
/// it already stays. A 0 of a food made only for this line
/// (`InventoryItem.neverStocked`) is nothing to stay: all of the food is what
/// was asked for.
ItemTake cookEstimateTake(
  CookRunLine line,
  TemplateIngredientRequirement? need,
  InventoryItem food,
) {
  final taken = switch (line.settlement) {
    LineAssigned(:final takes) =>
      takes.firstWhereOrNull((take) => take.itemId == food.id)?.amount,
    _ => null,
  };
  return ItemTake(
    itemId: food.id,
    amount:
        cookEstimateAmount(need, food, line.conversion) ??
        (taken == null || (taken == 0 && food.neverStocked)
            ? food.availableAmount
            : taken),
  );
}

/// What [need] says of the estimate [food], `null` when it says nothing. An
/// estimate made only for this line, asked for in pieces ([cookPickNeed]), has
/// one piece for each of the line's measure ("1 Handvoll Nüsse"). A food in
/// pieces that the cook entered or confirmed says nothing: one walnut is no
/// handful.
int? cookEstimateAmount(
  TemplateIngredientRequirement? need,
  InventoryItem food,
  CookLineConversion? conversion,
) {
  if (need == null) return null;
  if (need.amount == 0) return 0;
  if (cookTakeFor(need, food, conversion) case (:final amount, unit: _)) {
    return amount > 0 ? amount : null;
  }
  if (!food.neverStocked ||
      food.amountUnit != InventoryAmountUnit.piece ||
      cookPickNeed(need, conversion).need?.unit !=
          TemplateIngredientUnit.piece) {
    return null;
  }
  final count = need.exactQuantity ?? need.amount.toDouble();
  return max(1, (count * cookAmountScale(food)).round());
}
