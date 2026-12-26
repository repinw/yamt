import 'package:uuid/uuid.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_version.dart';
import 'package:yamt/features/inventory/domain/cook_line_food.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/kitchen_utensils/domain/kitchen_utensil.dart';
import 'package:yamt/features/kochmodus/application/cook_estimate.dart';
import 'package:yamt/features/kochmodus/application/cook_run_start_service.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_view.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';
import 'package:yamt/features/recipes/domain/cook_run_rest.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';

/// What "+1 Min" adds to a timer.
const kochmodusTimerExtension = Duration(minutes: 1);

/// The run a page of [target] starts from before anything is stored: the
/// draft of the recipe [template] (`null` when it does not exist) for its
/// portions, or free cooking's; `null` for the target of a stored run. When
/// [template] holds the Fassung [version], the draft remembers it; it starts
/// without the lines at the places [omitted] (`LastTimeRecipe.omitted`).
CookRun? kochmodusDraft(
  KochmodusTarget target,
  PreparedMeal? template,
  RecipeVersion? version,
  CookRunStartService start, {
  Set<int> omitted = const {},
}) => switch (target) {
  KochmodusRecipeTarget(:final portions) when template != null =>
    start.recipeDraft(
      template,
      portions: portions,
      versionId: version?.id,
      originals: version?.originals,
      omitted: omitted,
    ),
  KochmodusFreeTarget(:final runId) => start.freeDraft(runId),
  _ => null,
};

/// A new open line [text] from [origin], with the id [id] or a new one.
CookRunLine kochmodusNewLine(
  String text,
  CookLineOrigin origin, {
  String? id,
}) => CookRunLine(
  id: id ?? const Uuid().v4(),
  text: text,
  origin: origin,
  conversion: null,
  amount: null,
  amountPortions: null,
  amountUnit: null,
  settlement: const LineOpen(),
  weighed: null,
  potId: null,
  addedItemIds: const [],
);

/// Whether the line [lineId] of [run] still waits for an estimate: it is
/// "nicht gewogen" without a food. A change of its amount or of the portions
/// meanwhile is no other answer.
bool kochmodusAwaitsEstimate(CookRun run, String lineId) {
  final line = run.lineOf(lineId);
  return line != null &&
      run.isNotWeighed(line.id) &&
      line.settlement is LineIgnored;
}

/// The step [run] goes on to once the cook chose its pots: "Kochen", but a
/// run past the pots stays where it is when the cook changes them.
CookRunStep kochmodusAfterPots(CookRun run) => switch (run.step) {
  CookRunStep.pots || CookRunStep.assign => CookRunStep.cook,
  final step => step,
};

/// [run] cooked in [utensils]. A cooking begun with "Danach in Dosen" keeps
/// that; no page asks for it any more.
CookRun kochmodusWithPots(CookRun run, List<KitchenUtensil> utensils) =>
    run.withPots(
      [
        for (final utensil in utensils)
          CookPot(
            id: utensil.id,
            name: utensil.name,
            emptyWeight: utensil.weightGrams,
            imageStoragePath: utensil.imageStoragePath,
          ),
      ],
      inCans: switch (run.pots) {
        CookPotsChosen(:final inCans) => inCans,
        _ => false,
      },
    );

/// The items the line [lineId] takes from once it takes the food [foundId]:
/// that one first, then its other items, unless it takes it [alone].
List<String> kochmodusFoundFirst(
  CookRun run,
  String lineId,
  String foundId, {
  required bool alone,
}) => [
  foundId,
  if (run.lineOf(lineId)?.settlement case LineAssigned(:final takes)
      when !alone)
    for (final take in takes)
      if (take.itemId != foundId) take.itemId,
];

/// [run] with the line [lineId] called [name] for this cooking
/// ("Austauschen"); the name of its own food takes the swap away, and `null`
/// leaves the line as it is.
CookRun kochmodusSwapped(CookRun run, String lineId, String? name) {
  final line = run.lineOf(lineId);
  final food = name?.trim();
  if (line == null || food == null || food.isEmpty) return run;
  return food.toLowerCase() == cookLineFoodName(line.text).toLowerCase()
      ? run.withoutSwap(lineId)
      : run.withSwap(lineId, food);
}

/// [run] as a food picked by hand for the line [lineId] finds it, before it is
/// taken from: the line counts again (P28), also where the pick is the food it
/// kept, with the cook's [own] amount and [weighed] grams (`kochmodusWithOwn`)
/// and called [swap] (`kochmodusSwapped`). A line that takes [recounted]
/// already stays "nicht gewogen": only the amount of that new food changed.
CookRun kochmodusPicked(
  CookRun run,
  String lineId,
  ({int? amount, TemplateIngredientUnit? unit})? own,
  int? weighed,
  String? swap, [
  String? recounted,
]) {
  final line = run.lineOf(lineId);
  final counted = switch (line?.settlement) {
    null => run,
    _ when !run.isNotWeighed(lineId) => run,
    LineAssigned(:final takes)
        when takes.any((take) => take.itemId == recounted) =>
      run,
    final settlement => run.settle(lineId, settlement),
  };
  return kochmodusSwapped(
    kochmodusWithOwn(counted, lineId, own, weighed),
    lineId,
    swap,
  );
}

/// [run] with the line [lineId] taking [amount] of the item [itemId] alone:
/// all of it, when the line's unit cannot say how much that is; `null` leaves
/// the takes as they are.
CookRun kochmodusWithWholeTake(
  CookRun run,
  String lineId,
  String itemId,
  int? amount,
) => amount == null
    ? run
    : run.withTakes(lineId, [ItemTake(itemId: itemId, amount: amount)]);

/// [run] with [rest] of the line [lineId], such as "200 ml Milch", on the
/// shopping list as a line of its own (`cookRestLineId`), in place of an
/// earlier one.
CookRun kochmodusWithRest(CookRun run, String lineId, String rest) {
  final restId = cookRestLineId(lineId);
  final cleared = run.lineOf(restId) == null ? run : run.removeLine(restId);
  return cleared.addLine(
    kochmodusNewLine(
      rest,
      CookLineOrigin.added,
      id: restId,
    ).copyWith(settlement: const LineShopping()),
  );
}

/// [kochmodusWithOwn] for "Menge ändern": [amount] in the line's unit, or in
/// [unit] when its text names none, `null` for the recipe's. An estimate the
/// line takes of a food of [view] grows with it (`cookGrownEstimate`).
CookRun kochmodusAmounted(
  CookRun run,
  String lineId,
  int? amount,
  TemplateIngredientUnit? unit,
  KochmodusView? view,
) => cookGrownEstimate(
  run,
  kochmodusWithOwn(run, lineId, (amount: amount, unit: unit), null),
  lineId,
  view?.items.values ?? const [],
);

/// [run] with the line [lineId] at the [amount] said while cooking; an
/// estimate it takes among [items] grows with it (`cookGrownEstimate`).
CookRun kochmodusCounted(
  CookRun run,
  String lineId,
  int amount,
  Iterable<InventoryItem> items,
) => cookGrownEstimate(run, run.withAmount(lineId, amount), lineId, items);

/// [run] with the line [lineId] decided anew by a pick or an amount: its rest
/// on the shopping list goes (`CookRunChanges.withoutRest`), then it has the
/// amount [own] the cook answered and the weight [weighed] in grams, as
/// "Wiegen" stores it; each `null` leaves the line as it is then. The caller
/// refills the takes.
CookRun kochmodusWithOwn(
  CookRun run,
  String lineId,
  ({int? amount, TemplateIngredientUnit? unit})? own,
  int? weighed,
) {
  final anew = run.withoutRest(lineId);
  final amounted = own == null
      ? anew
      : anew.withAmount(lineId, own.amount, unit: own.unit);
  return weighed == null ? amounted : amounted.weigh(lineId, weighed);
}
