import 'package:collection/collection.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/features/cookbook_new/application/cooking_line_values.dart';
import 'package:yamt/features/inventory/domain/cook_line_food.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/recipe_estimate.dart';
import 'package:yamt/features/inventory/domain/recipe_line_icon.dart';
import 'package:yamt/features/kochmodus/application/cook_estimate.dart';
import 'package:yamt/features/kochmodus/application/cook_finish_check.dart';
import 'package:yamt/features/kochmodus/application/cook_line_amount.dart';
import 'package:yamt/features/kochmodus/application/cook_line_parse.dart';
import 'package:yamt/features/kochmodus/application/cook_pick_need.dart';
import 'package:yamt/features/kochmodus/application/cook_takes.dart';
import 'package:yamt/features/kochmodus/domain/cook_line_weight.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_line_view.dart';
import 'package:yamt/features/recipes/application/ingredient_exact_quantity.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';
import 'package:yamt/features/recipes/domain/cook_line_measure.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';

/// [line] of [run] as the page shows it, with the Vorrat [items] by id, why
/// "In Vorrat" waits ([blocks]), the pot [potId] it goes into, and what the
/// household's other runs take ([otherReservations]). [recipeIcons] are the
/// drawn icons the recipe stores (`PreparedMeal.recipeLineIcons`).
/// [recipeWeight] is the recipe's rough weight of the line
/// (`PreparedMeal.recipeLineWeights`), which a line without any other weight
/// shows as its estimate ([KochmodusLineView.recipeEstimate]).
/// [recipeConversion] is the piece weight the recipe itself holds for the line
/// (`PreparedMeal.recipeIngredientAmountConversions`), [values] what it brings
/// into the cooking.
KochmodusLineView kochmodusLineView(
  CookRun run,
  CookRunLine line,
  TemplateIngredientParser parser,
  Map<String, InventoryItem> items,
  List<CookFinishBlock> blocks,
  String? potId,
  Map<String, int> otherReservations, {
  Map<String, ItemIcon> recipeIcons = const {},
  RecipeLineWeight? recipeWeight,
  RecipeIngredientAmountConversion? recipeConversion,
  CookingLineValues? values,
}) {
  final parsed = parseKochmodusLine(parser, run, line);
  final swap = run.swapOf(line.id);
  final namedText = cookRunLineText(run, line);
  // The need under the name of the line's swap, for what the page shows.
  TemplateIngredientRequirement? asSwapped(
    TemplateIngredientRequirement? need,
  ) => need == null || swap == null ? need : cookNeedWithFood(need, swap);
  final lineTakes = switch (line.settlement) {
    LineAssigned(:final takes) => takes,
    _ => const <ItemTake>[],
  };
  final takes = <KochmodusTake>[
    for (final take in lineTakes)
      (itemId: take.itemId, item: items[take.itemId], amount: take.amount),
  ];
  final takenItems = takes.map((take) => take.item).nonNulls;
  final named = cookNamedItems(lineTakes, items);
  final first = named?.first;
  final need = cookLineNeed(run, line, parsed, firstItem: first);
  final shown = cookNeedShownFor(need, first, line.conversion);
  final weighed = cookWeighedTake(line, takenItems);
  final stockLeft = cookLineStockLeft(run, line, items, otherReservations);
  final takesNothing = blocks.any(
    (block) => block is CookLineWithoutTake && block.lineId == line.id,
  );
  // A guessed weight (a spoon, or pieces from a food kept in grams) that
  // takes nothing ([cookLineTakesNothing]) while its food has some for it was
  // assigned before such lines took their guess. The page follows its stored
  // takes: it waits for a weight until the cook acts, as [shortBy] and
  // [kochmodusGuessedTakeOnly] read it.
  final waitsForWeight =
      takesNothing &&
      cookTakeGuessed(line, need, first) &&
      (stockLeft?.amount ?? 0) > 0;
  ({int amount, InventoryAmountUnit? unit})? supplies(InventoryItem item) =>
      waitsForWeight ? null : cookTakeFor(need, item, line.conversion);
  final firstSupplies = first == null ? null : supplies(first);
  final fromItem = first == null
      ? null
      : weighed != null
      ? (amount: weighed, unit: first.amountUnit)
      : firstSupplies;
  final canFollowWeight = cookLineCanFollowWeight(line, items);
  final rough = cookNeedIsRough(line, parsed);
  final weighsInstead =
      canFollowWeight &&
      first != null &&
      (weighed != null || firstSupplies == null);
  final available = cookLineAvailable(
    run,
    line,
    need,
    takenItems,
    otherReservations,
  );
  final entryMissing = blocks.any(
    (block) => block is CookEntryMissing && block.lineId == line.id,
  );
  final hasPart = shown?.exactQuantity != null && cookNeedHasPart(parsed);
  final guessed = cookTakeGuessed(line, need, first);
  final estimate =
      takenItems.length == 1 &&
      cookTakeIsEstimate(run, line, takenItems.single);
  final notWeighed = run.isNotWeighed(line.id);
  // An estimated food is never exact and never asked to be weighed.
  final weight = switch (cookLineWeightOf(line, items)) {
    CookWeightExact(:final grams) || CookWeightEstimated(:final grams)
        when notWeighed =>
      CookWeightEstimated(grams),
    final other => other,
  };
  final counts =
      line.settlement is LineAssigned &&
      !notWeighed &&
      !weighsInstead &&
      !rough &&
      !(hasPart && !guessed) &&
      !entryMissing;
  return KochmodusLineView(
    line: line,
    notCounted: notWeighed,
    // A rough weight adds nothing to a text with its own measure.
    text: cookRunLineLabel(
      run,
      line,
      rough && cookTextStartsWithMeasure(line.text) ? null : shown,
    ),
    namedText: namedText,
    swappedFrom: swap != null && run.kind == CookRunKind.recipe
        ? cookLineFoodName(line.text)
        : null,
    parsed: parsed,
    need: asSwapped(need),
    replaced:
        line.amount != null &&
        parsed != null &&
        (need?.amount != parsed.amount || need?.unit != parsed.unit),
    roughNeed: rough,
    shown: asSwapped(shown),
    amountUnit: need?.unit ?? cookOwnAmountUnit(first),
    takes: takes,
    needFromItem: fromItem,
    taken: first == null || fromItem == null
        ? 0
        : takes
              .where(
                (take) =>
                    weighed != null ? take.item != null : _addsUp(take, first),
              )
              .fold(0, (sum, take) => sum + take.amount),
    onlyAvailable: [
      for (final block in blocks)
        if (block
            case CookStockShort(:final lineId, :final itemId, :final available)
            when lineId == line.id)
          if (items[itemId] case final item?)
            (item: item, available: available),
    ].firstOrNull,
    availableForLine: available,
    stockLeft: stockLeft,
    entryMissing: entryMissing,
    nutritionMissing: blocks.any(
      (block) => block is CookNutritionMissing && block.lineId == line.id,
    ),
    takesNothing: takesNothing,
    canFollowWeight: canFollowWeight,
    weighsInstead: weighsInstead,
    weight: weight,
    suggestedNeed:
        (weight is CookWeightMissing || weight is CookWeightNotCounted) &&
            !entryMissing
        ? cookSuggestedNeed(run, line, recipeWeight)
        : null,
    pieceWeightEstimated:
        recipeConversion == null && recipeWeight?.isFromUser == false,
    potId: potId,
    pictureItem: first,
    itemCount: named?.count ?? 0,
    restOnList: run.lineOf(cookRestLineId(line.id))?.settlement is LineShopping,
    uncounted: need == null
        ? null
        : [
            for (final take in lineTakes)
              if (take.amount <= 0 && line.addedItemIds.contains(take.itemId))
                if (items[take.itemId] case final item?
                    when supplies(item) == null)
                  item,
          ].firstOrNull,
    shortBy: switch ((need?.amount, available)) {
      (final needed?, final there?)
          when counts &&
              !estimate &&
              there < needed &&
              !(guessed && stockLeft?.amount != 0) =>
        needed - there,
      _ => null,
    },
    recipeHasPart: hasPart,
    icon: recipeIcons[recipeLineIconKey(namedText)],
    values: values == null
        ? null
        : (
            facts: values.facts,
            // What a guessed weight brings is only a guess too.
            estimated:
                values.estimated ||
                (weight is CookWeightEstimated && weight.toWeigh),
          ),
  );
}

/// Whether the one food [line] takes bears a name the line says already
/// ("Zucchini" on "375 g Zucchini", "Knoblauch" on "5 Zehen Knoblauch",
/// `cookLineFood`), case and spacing aside, so a second line with that name
/// adds nothing.
bool kochmodusNamesItsFood(KochmodusLineView line) {
  final name = line.pictureItem?.name;
  if (name == null || line.itemCount != 1) return false;
  final plain = _plainName(name);
  return plain == _plainName(line.need?.name ?? line.namedText) ||
      plain == _plainName(cookLineFood(line.namedText));
}

/// What a line with a guessed weight (`cookTakeGuessed`: a guessed spoon, or
/// pieces from a food kept in grams) whose stored take is above what is left
/// can take instead, for "Nur 8 g nehmen": its item and what that still has
/// ([KochmodusLineView.onlyAvailable]), as when another cooking took stock
/// since. `null` for any other line, while the line follows a weight, and with
/// nothing left, where the line is short ([KochmodusLineView.shortBy]).
({InventoryItem item, int available})? kochmodusGuessedTakeOnly(
  KochmodusLineView line,
) => switch (line.onlyAvailable) {
  final only?
      when only.available > 0 &&
          !line.weighsInstead &&
          cookTakeGuessed(line.line, line.need, only.item) =>
    only,
  _ => null,
};

// [name] without case and spacing.
String _plainName(String name) =>
    name.toLowerCase().replaceAll(RegExp(r'\s+'), '');

// Whether what [take] holds adds up with what the item [first] holds: the same
// measure, where grams and ml count 1:1, in the same scale.
bool _addsUp(KochmodusTake take, InventoryItem first) {
  final item = take.item;
  return item != null &&
      cookSameMeasure(item.amountUnit, first.amountUnit) &&
      cookAmountScale(item) == cookAmountScale(first);
}
