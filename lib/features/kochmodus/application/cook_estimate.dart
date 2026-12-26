import 'dart:math' show max;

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

/// Whether [line] of [run] takes [item] as an estimate: a plain food or AI
/// estimate put into the Vorrat for this line (`InventoryItem.staysPrivate`),
/// made only for this cooking (`InventoryItem.neverStocked`, "Mit KI
/// schätzen" in one tap), or else on a line that is "nicht gewogen" or
/// weighed. It stands for what is in the pot, so the line takes of it what it
/// needs, also beyond its stock.
bool cookTakeIsEstimate(CookRun run, CookRunLine line, InventoryItem item) =>
    line.addedItemIds.contains(item.id) &&
    item.staysPrivate &&
    (item.neverStocked || line.weighed != null || run.isNotWeighed(line.id));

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
