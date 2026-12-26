import 'dart:math' show max, min;

import 'package:collection/collection.dart';
import 'package:yamt/features/inventory/application/ingredient_inventory_matcher.dart';
import 'package:yamt/features/inventory/application/ingredient_stock_match.dart';
import 'package:yamt/features/inventory/application/template_ingredient_unit_mapper.dart';
import 'package:yamt/features/inventory/domain/cook_line_food.dart';
import 'package:yamt/features/inventory/domain/ingredient_compound_head.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/kochmodus/application/cook_line_amount.dart';
import 'package:yamt/features/kochmodus/application/cook_pick_need.dart';
import 'package:yamt/features/kochmodus/application/cook_takes.dart';
import 'package:yamt/features/kochmodus/domain/cook_food_words.dart';
import 'package:yamt/features/kochmodus/domain/cook_line_weight.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_line_view.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_picker_row.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_view.dart';
import 'package:yamt/features/recipes/domain/cook_line_not_counted.dart';

/// The offers of the picker of the line [lineId]. A food fits the line when
/// its unit can supply it (`ingredientItemFits`), asked for grams and for ml,
/// which count 1:1 while cooking, so an item in the other of them fits too
/// (`cookNeedInBothMeasures`); names match in the language [localeCode]. Empty
/// when the line is gone.
///
/// The foods whose name resembles the food the line names (`cookLineFood`)
/// come first ("Passt vielleicht"); no other word of the line counts, such as
/// its amount, measure or how the food is cut. They count when they fit or are
/// kept in g or ml, which a weight can fill, also where that rule has no amount
/// to fit (spoons, an amount it cannot read, pieces on an item in grams), and
/// any of them on a line without a need, but never a weak match or a food only
/// inside a word (`cookFoodOnlyInsideWord`). So is every such item that is the
/// food the line names (`cookNameIsFood`). The brand counts only when the line
/// names its food in one or two words ("200 g Philadelphia"): in a longer line
/// it would meet the words for how the food is cut or used. After these stand
/// the foods the line names elsewhere, by their own name without brand: each
/// word of the food of that name (`cookLineFood`) is a word of the line
/// (`cookLineFoodPhrase`), such as "Zitronen" in "Saft einer Zitrone". Every
/// other item of the Vorrat is the rest ("Alles im Vorrat"). Only a suggestion:
/// the cook picks the food.
KochmodusPickerOffers kochmodusPickerOffers(
  KochmodusView view,
  String lineId, {
  required String localeCode,
}) {
  final line = view.lines.firstWhereOrNull((line) => line.id == lineId);
  if (line == null) return (matches: const [], rest: const []);
  final offers = kochmodusOffers(view, lineId);
  final byId = {for (final offer in offers) offer.item.id: offer};
  final conversion =
      cookSpoonWeight(line.need, line.line.conversion) ?? line.line.conversion;
  final items = [for (final offer in offers) offer.item];
  final amountConversion = conversion == null
      ? null
      : RecipeIngredientAmountConversion(
          amountPerPiece: conversion.amountPerPiece,
          unit: conversion.unit.toInventoryAmountUnit(),
        );
  bool canTake(InventoryItem item) =>
      line.need == null ||
      cookKeptByWeight(item) ||
      cookNeedInBothMeasures(line.need)
          .any((need) => ingredientItemFits(item, need, amountConversion));
  final food = cookLineFood(line.namedText);
  final phrase = cookLineFoodPhrase(line.namedText);
  final named = phrase.split(' ').length <= 2
      ? items
      : [for (final item in items) item.copyWith(brand: null)];
  final matches = {
    // A line of only an amount ("200 g") names no food to resemble.
    if (cookLineShownFood(line.namedText).isNotEmpty) ...[
      for (final match in scoreInventoryItemsForIngredient(
        ingredient: food,
        inventoryItems: named,
        localeCode: localeCode,
      ))
        if (!isWeakIngredientMatch(ingredient: food, item: match.item) &&
            !cookFoodOnlyInsideWord(food, _nameOf(match.item)) &&
            canTake(match.item))
          match.item.id,
      for (final item in named)
        if (cookNameIsFood(_nameOf(item), food) && canTake(item)) item.id,
      for (final item in items)
        if (_standsIn(phrase, item) && canTake(item)) item.id,
    ],
  };
  return (
    matches: [for (final id in matches) ?byId[id]],
    rest: [
      for (final offer in offers)
        if (!matches.contains(offer.item.id)) offer,
    ],
  );
}

// The text a food's name is matched in: its name and brand.
String _nameOf(InventoryItem item) => '${item.name} ${item.brand ?? ''}';

// Whether the food of the name of [item] stands in [phrase]: each of its words,
// which a hyphen parts too ("Bio-Zitronen"), is a word of the phrase. Not the
// end of one: "Backform" is not named by "Form".
bool _standsIn(String phrase, InventoryItem item) {
  final words = cookFoodWords(phrase);
  final own = cookFoodWords(cookLineFood(item.name).replaceAll('-', ' '));
  return own.isNotEmpty &&
      own.every((food) => words.any((word) => cookNameIsFood(word, food)));
}

/// The Vorrat items that have nothing left for the line [lineId]: other runs
/// or the run's other lines hold all their stock (`KochmodusOffer.held`);
/// none for a line without a need. The food search does not take them, so a
/// new pack of their product goes in instead.
Set<String> kochmodusHeldItemIds(KochmodusView view, String lineId) => {
  for (final offer in kochmodusOffers(view, lineId))
    if (offer.held) offer.item.id,
};

/// The Vorrat items the picker of the line [lineId] offers: every item
/// that is not used up, and the items the line takes, in the Vorrat's
/// order; never one that never was stock (`InventoryItem.neverStocked`),
/// whoever holds it (P14). Empty when the line is gone.
List<KochmodusOffer> kochmodusOffers(KochmodusView view, String lineId) {
  final line = view.lines.firstWhereOrNull((line) => line.id == lineId);
  if (line == null) return const [];
  final takenHere = {for (final take in line.takes) take.itemId};
  return [
    for (final item in view.items.values)
      if (!item.neverStocked &&
          (!item.isFullyConsumed || takenHere.contains(item.id)))
        _offer(view, line, item),
  ];
}

KochmodusOffer _offer(
  KochmodusView view,
  KochmodusLineView line,
  InventoryItem item,
) {
  // Counted as the pick will be. A weight is a fact: its take ignores the
  // other runs (`cookTakesFor`).
  final run = view.pickedRun(line);
  final weighed = cookWeighedTake(line.line, [item]);
  final others = weighed == null
      ? view.otherReservations
      : const <String, int>{};
  final reserved = cookReservedFor(run, line.line, item, others);
  final available = cookAvailableFor(run, line.line, item, others);
  final take = cookTakeFor(line.need, item, line.line.conversion)?.amount;
  // A guessed weight (`cookTakeGuessed`) lacks nothing while some is left:
  // a guessed spoon takes what is there, at most its spoons' weight,
  final guessed =
      cookSpoonGuessed(line.need, line.line.conversion) && available > 0;
  // and a line whose weight is asked while cooking, such as "1 Zwiebel" on a
  // food kept in g (`KochmodusView.toWeigh`), takes at most what is there.
  final later =
      available > 0 &&
      !cookLineNotCounted(line.line.text) &&
      cookKeptByWeight(item) &&
      cookLineAmountKind(line.line) == CookLineAmountKind.other;
  final needed =
      weighed ??
      (later
          ? min(take ?? available, available)
          : guessed && take != null
          ? min(take, available)
          : take);
  return (
    item: item,
    available: available,
    reserved: reserved,
    needed: needed,
    missing: needed == null ? 0 : max(0, needed - available),
    held: line.need != null && available <= 0,
  );
}
