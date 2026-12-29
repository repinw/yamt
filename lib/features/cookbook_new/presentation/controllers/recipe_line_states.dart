import 'dart:math' show max;

import 'package:collection/collection.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_ingredient_row.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/application/template_ingredient_unit_mapper.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/recipes/application/cook_run_providers.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_holds.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';

part 'recipe_line_states.g.dart';

/// What the cook run takes for one line when the cook changed its amount:
/// `amount` for the run's portions, in `unit` on a line whose text names
/// none.
typedef RecipeLineOwnAmount = ({int amount, TemplateIngredientUnit? unit});

/// Where one ingredient line of a recipe stands in its cook run.
sealed class RecipeLineState {
  const new(this.text, {this.own, this.swappedTo});

  /// The ingredient as the cook run took it from the recipe, also for a
  /// swapped line.
  final String text;

  /// The food that took the place of the line's own ("Austauschen"), `null`
  /// without one.
  final String? swappedTo;

  /// What the run takes when the cook changed the amount ("Nur 300 ml");
  /// `null` for the recipe's amount.
  final RecipeLineOwnAmount? own;
}

/// The line takes Vorrat food the cook chose, which has [stock] left for
/// this cooking ("bereit"); with [rest], what it lacks waits on the shopping
/// list ("300 ml da · 200 ml im Einkauf").
final class RecipeLineAssigned extends RecipeLineState {
  /// Creates the state of the line [text] with what the Vorrat food holds.
  const new(
    super.text,
    this.stock, {
    super.own,
    super.swappedTo,
    this.rest,
    this.item,
  });

  /// How much the Vorrat food has left for this cooking, such as 750 g, or
  /// `null` while its items are not loaded or gone.
  final ({int amount, InventoryAmountUnit unit})? stock;

  /// What the cook run's line for the rest ([cookRestLineId]) puts on the
  /// shopping list, such as 200 ml; `null` when nothing waits there.
  final ({int amount, InventoryAmountUnit unit})? rest;

  /// The first Vorrat item the line takes, which its picture shows; `null`
  /// when it is gone.
  final InventoryItem? item;
}

/// The line waits on the shopping list ("im Einkauf").
final class RecipeLineShopping extends RecipeLineState {
  /// Creates the state of the line [text].
  const new(super.text, {super.own, super.swappedTo});
}

/// The line has no answer yet ("offen").
final class RecipeLineOpen extends RecipeLineState {
  /// Creates the state of the line [text].
  const new(super.text, {super.own, super.swappedTo});
}

/// The line takes nothing the cook picked: he left it out ("weggelassen"),
/// or, with [notCounted], it is "nicht gewogen", which he still adds.
final class RecipeLineIgnored extends RecipeLineState {
  /// Creates the state of the line [text].
  const new(
    super.text, {
    super.own,
    super.swappedTo,
    this.notCounted = false,
    this.guessed,
  });

  /// Whether the line is "nicht gewogen" (`CookRun.notWeighed`).
  final bool notCounted;

  /// The estimated amount a "nicht gewogen" line counts, such as 6 g; `null`
  /// before its estimate comes.
  final ({int amount, InventoryAmountUnit unit})? guessed;
}

/// The state of each recipe line of the cook run of the recipe [recipeId] by
/// the id of the run's line, or `null` without a cook run. Lines the cook run
/// added itself do not count.
@riverpod
Map<String, RecipeLineState>? recipeLineStates(Ref ref, String recipeId) {
  final run = ref.watch(recipeCookRunProvider(recipeId)).value;
  if (run == null) {
    return null;
  }
  final (items, reserved) = _stockOf(ref);
  return {
    for (final line in run.lines)
      // A cook run names the recipe's lines "line-<index>".
      if (line.origin == CookLineOrigin.recipe && line.id.startsWith('line-'))
        line.id: _lineState(line, run, items, reserved),
  };
}

/// The state of each line the cooking of the recipe [recipeId] added itself,
/// by its id and in its order; a line's rest on the shopping list is not one
/// of them. Empty
/// without a cook run.
@riverpod
Map<String, RecipeLineState> recipeAddedLineStates(Ref ref, String recipeId) {
  final run = ref.watch(recipeCookRunProvider(recipeId)).value;
  if (run == null) {
    return const {};
  }
  final (items, reserved) = _stockOf(ref);
  final rests = {for (final line in run.lines) cookRestLineId(line.id)};
  return {
    for (final line in run.lines)
      if (line.origin != CookLineOrigin.recipe && !rests.contains(line.id))
        line.id: _lineState(line, run, items, reserved),
  };
}

// The Vorrat items by id, and what all cook runs together hold of them, without
// their "nicht gewogen" takes: those give way to every line that shows its
// stock here.
(Map<String, InventoryItem>, Map<String, int>) _stockOf(Ref ref) {
  final items = {
    for (final item
        in ref.watch(inventoryItemsProvider).value ?? const <InventoryItem>[])
      item.id: item,
  };
  final runs = ref.watch(cookRunsProvider).value ?? const <CookRun>[];
  final taken = reservationsOf(runs);
  final firm = cookFirmTakes(runs);
  final all =
      ref.watch(cookRunReservationsProvider).value ?? const <String, int>{};
  return (
    items,
    {
      for (final MapEntry(:key, :value) in all.entries)
        key: value - (taken[key] ?? 0) + (firm[key] ?? 0),
    },
  );
}

// The line's stock is what is left for this cooking, as "Was hast du da?"
// counts it: the items' stock less what all cook runs together take of them
// ([reserved]), except the line's own takes.
RecipeLineState _lineState(
  CookRunLine line,
  CookRun run,
  Map<String, InventoryItem> items,
  Map<String, int> reserved,
) {
  final portions = run.portions;
  final swappedTo = run.swapOf(line.id);
  return switch (line.settlement) {
    // Also with its estimated food, which the cook did not take.
    _ when run.isNotWeighed(line.id) => RecipeLineIgnored(
      line.text,
      own: _ownAmount(line, portions),
      swappedTo: swappedTo,
      notCounted: true,
      guessed: _guessed(line, items),
    ),
    // A take of 0 only keeps its item with the line while another one takes.
    LineAssigned(:final takes) => _assigned(
      line,
      portions,
      takes,
      items,
      reserved,
      swappedTo: swappedTo,
      // What the line's rest line puts on the shopping list.
      rest: switch (run.lineOf(cookRestLineId(line.id))) {
        CookRunLine(settlement: LineShopping(), :final text) =>
          const TemplateIngredientParser().parseRequirement(
            ingredient: text,
            selectedPortions: 1,
            basePortions: 1,
          ),
        _ => null,
      },
    ),
    LineShopping() => RecipeLineShopping(
      line.text,
      own: _ownAmount(line, portions),
      swappedTo: swappedTo,
    ),
    LineIgnored() => RecipeLineIgnored(
      line.text,
      own: _ownAmount(line, portions),
      swappedTo: swappedTo,
    ),
    LineOpen() => RecipeLineOpen(
      line.text,
      own: _ownAmount(line, portions),
      swappedTo: swappedTo,
    ),
  };
}

// What the estimated food of a "nicht gewogen" [line] weighs.
({int amount, InventoryAmountUnit unit})? _guessed(
  CookRunLine line,
  Map<String, InventoryItem> items,
) {
  final takes = switch (line.settlement) {
    LineAssigned(:final takes) => takes.where((take) => take.amount > 0),
    _ => const <ItemTake>[],
  };
  final unit = items[takes.firstOrNull?.itemId]?.amountUnit;
  return unit == null
      ? null
      : (amount: takes.map((take) => take.amount).sum, unit: unit);
}

RecipeLineAssigned _assigned(
  CookRunLine line,
  int portions,
  List<ItemTake> takes,
  Map<String, InventoryItem> items,
  Map<String, int> reserved, {
  required String? swappedTo,
  required TemplateIngredientRequirement? rest,
}) {
  final stockItems = [
    for (final take in takes)
      if (take.amount > 0 || takes.every((other) => other.amount <= 0))
        ?items[take.itemId],
  ];
  return RecipeLineAssigned(
    line.text,
    RecipeIngredientRow(text: line.text, stockItems: stockItems).stockLeft({
      for (final take in takes)
        // Until the reservations are read, only the line's own take is known.
        take.itemId: max(
          0,
          (reserved[take.itemId] ?? take.amount) - take.amount,
        ),
    }),
    own: _ownAmount(line, portions),
    swappedTo: swappedTo,
    rest: rest == null
        ? null
        : (amount: rest.amount, unit: rest.unit.toInventoryAmountUnit()),
    item: stockItems.firstOrNull,
  );
}

// The cook's amount of a recipe line, scaled from the portions it was set
// for to the run's [portions], as cooking reads it; never below 1.
RecipeLineOwnAmount? _ownAmount(CookRunLine line, int portions) {
  final (amount, from) = (line.amount, line.amountPortions);
  if (amount == null || from == null) return null;
  final scaled = (amount * portions / max(1, from)).round();
  return (amount: amount > 0 ? max(1, scaled) : 0, unit: line.amountUnit);
}

/// The state of the line [lineId] in [states], `null` when the run has none
/// there or took another [ingredient] for it: a renamed line shows no state
/// rather than another food's.
RecipeLineState? recipeLineStateAt(
  Map<String, RecipeLineState>? states,
  String? lineId,
  String ingredient,
) => switch (states?[lineId]) {
  final state? when state.text == ingredient => state,
  _ => null,
};
