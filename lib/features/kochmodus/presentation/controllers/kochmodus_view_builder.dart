import 'package:collection/collection.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/features/cookbook_new/application/cooking_line_values.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/recipe_ai_assignment.dart';
import 'package:yamt/features/inventory/domain/recipe_estimate.dart';
import 'package:yamt/features/kitchen_utensils/domain/kitchen_utensil.dart';
import 'package:yamt/features/kochmodus/application/cook_estimate.dart';
import 'package:yamt/features/kochmodus/application/cook_finish_check.dart';
import 'package:yamt/features/kochmodus/application/cook_line_amount.dart';
import 'package:yamt/features/kochmodus/application/cook_line_parse.dart';
import 'package:yamt/features/kochmodus/application/cook_run_finish_service.dart';
import 'package:yamt/features/kochmodus/application/cook_takes.dart';
import 'package:yamt/features/kochmodus/domain/cook_ai_assignment.dart';
import 'package:yamt/features/kochmodus/domain/cook_duration.dart';
import 'package:yamt/features/kochmodus/domain/cook_line_weight.dart';
import 'package:yamt/features/kochmodus/domain/cook_meal_name.dart';
import 'package:yamt/features/kochmodus/domain/cook_pot_split.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_done_builder.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_line_view_builder.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_portion_builder.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_line_view.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_stored_step.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_view.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';
import 'package:yamt/features/recipes/domain/cook_line_not_counted.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

/// The cooking page of [run] with the Vorrat [items], what the household's
/// other runs take from them ([otherReservations]) and their names
/// ([holders], see `kochmodusItemHolders`), and the [utensils]. [tab] is the
/// tab the cook opened, `null` to follow the run's step. [assignment] is the
/// AI assignment stored on the recipe the run cooks; it gives the guide steps
/// their tiles while it fits the run ([cookAssignmentOf]). [recipeWeights]
/// are the recipe's rough weights by line text, [recipeConversions] its own
/// piece weights, [recipeIcons] its drawn icons, [estimate] its estimated
/// values.
/// [textPortions] are those the step texts are written for, the run's base
/// portions for `null`.
KochmodusView buildKochmodusView({
  required CookRun run,
  required bool saved,
  required bool ended,
  required bool busy,
  required bool reopened,
  required CookFinishSummary? finished,
  required KochmodusStep? tab,
  required List<InventoryItem> items,
  required Map<String, int> otherReservations,
  required List<KitchenUtensil> utensils,
  required TemplateIngredientParser parser,
  Map<String, int>? allReservations,
  Map<String, String> holders = const {},
  int rejected = 0,
  RecipeAiAssignment? assignment,
  Map<String, RecipeLineWeight> recipeWeights = const {},
  Map<String, RecipeIngredientAmountConversion> recipeConversions = const {},
  Map<String, ItemIcon> recipeIcons = const {},
  RecipeEstimate? estimate,
  int? guide,
  int? textPortions,
}) {
  // Read only while it was made for the lines and steps this run holds.
  final usable = cookAssignmentOf(run, assignment);
  final byId = {for (final item in items) item.id: item};
  final blocks = cookFinishBlocks(run, byId);
  final byPot = cookLinesByPot(run);
  final potOf = {
    for (final MapEntry(key: potId, value: potLines) in byPot.entries)
      for (final line in potLines) line.id: potId,
  };
  final values = cookingLineValues(run, estimate: estimate, items: byId);
  final lines = [
    for (final line in _restUnderOrigin(run.lines))
      kochmodusLineView(
        run,
        line,
        parser,
        byId,
        blocks,
        potOf[line.id],
        run.isNotWeighed(line.id)
            ? allReservations ?? otherReservations
            : otherReservations,
        recipeIcons: recipeIcons,
        recipeWeight: recipeWeights[line.text],
        recipeConversion: recipeConversions[line.text],
        values: values[line.id],
      ),
  ];
  final viewOf = {for (final line in lines) line.id: line};
  List<KochmodusLineView> where(bool Function(KochmodusLineView) test) => [
    for (final line in lines)
      if (test(line)) line,
  ];
  final open = where((line) => line.settlement is LineOpen);
  final assigned = where((line) => line.settlement is LineAssigned);
  final shopping = where((line) => line.settlement is LineShopping);
  final newLines = where((line) => line.isNew);
  final settledAll = open.isEmpty && shopping.isEmpty;
  final pots = switch (run.pots) {
    CookPotsChosen(:final pots) => pots,
    CookCounted() || null => const <CookPot>[],
  };
  final linesByPot = {
    for (final MapEntry(key: potId, value: potLines) in byPot.entries)
      potId: [for (final line in potLines) viewOf[line.id]!],
  };
  final portionLabel = settledAll ? kochmodusPortionLabel(run, assigned) : null;
  final mealNames = {
    for (final potId in byPot.keys) potId: cookMealName(run, potId),
  };
  final portion = kochmodusPortionView(
    run: run,
    pots: pots,
    lines: lines,
    newLines: newLines,
    linesByPot: linesByPot,
    mealNames: mealNames,
    blocks: blocks,
  );
  return KochmodusView(
    run: run,
    saved: saved,
    ended: ended,
    rejected: rejected,
    busy: busy,
    reopened: reopened && open.isNotEmpty,
    finished: finished == null
        ? null
        : kochmodusDone(finished, run, portion.meals),
    step: tab ?? kochmodusStepOf(run.step),
    guideStep: guide ?? run.guideStep,
    locked: {
      if (!saved || run.pots == null) ...[
        KochmodusStep.cook,
        KochmodusStep.portion,
      ],
    },
    utensils: utensils,
    pots: pots,
    counted: run.pots is CookCounted,
    lines: lines,
    toAnswer: [
      ...open,
      for (final line in assigned)
        if (!line.notCounted &&
            (line.shortBy != null ||
                line.needsOtherFood ||
                kochmodusGuessedTakeOnly(line) != null))
          line,
    ],
    shopping: shopping,
    ignored: where((line) => line.settlement is LineIgnored),
    newLines: newLines,
    perPortion: portionLabel == null
        ? null
        : kochmodusPortionMacros(portionLabel),
    portionLabel: portionLabel,
    textPortions: textPortions ?? run.basePortions,
    guide: [
      for (final (index, text) in run.steps.indexed)
        _guideLine(
          text,
          usable == null ? const [] : _uses(usable, index, viewOf),
        ),
    ],
    timers: run.timers.sortedBy((timer) => timer.endsAt),
    estimated: [
      for (final line in assigned)
        if (!line.needsOtherFood &&
            !line.entryMissing &&
            switch (line.weight) {
              CookWeightEstimated() =>
                line.notCounted || !cookLineNotCounted(line.line.text),
              CookWeightMissing() =>
                !line.notCounted && !cookLineNotCounted(line.line.text),
              _ => false,
            })
          line,
    ],
    portion: portion,
    items: byId,
    otherReservations: otherReservations,
    allReservations: allReservations ?? otherReservations,
    holders: holders,
  );
}

// The lines the AI [assignment] gives step [index], each once, in the AI's
// order; a line the run no longer has is left out.
List<KochmodusLineView> _uses(
  RecipeAiAssignment assignment,
  int index,
  Map<String, KochmodusLineView> viewOf,
) => [
  if (index < assignment.steps.length) ...{
    for (final use in assignment.linesOfStep(index))
      ?viewOf[cookRecipeLineId(use.line)],
  },
];

// The instruction [text] with the timers of the times it names and the lines
// [uses] the AI assigned to it.
KochmodusGuideLine _guideLine(String text, List<KochmodusLineView> uses) => (
  text: text,
  timerSteps: [
    for (final duration in cookDurationsIn(text)) cookTimerSteps(duration),
  ],
  uses: uses,
);

/// [run] with the line [lineId] taking from the Vorrat [items] with
/// [itemIds] in that order, as much as this cooking needs or the cook
/// weighed (`cookTakesFor`), next to what the household's other runs take
/// ([otherReservations]). An item missing from [items] keeps its take.
/// No items open the line again. Throws a
/// [StateError] when the line is gone.
///
/// [found] is the food the cook just found for the line, which [items] may
/// not hold yet. It takes over from an item missing from [items], so
/// "Eintrag fehlt" goes.
CookRun refillKochmodusTakes(
  CookRun run,
  String lineId,
  List<String> itemIds, {
  required List<InventoryItem> items,
  required Map<String, int> otherReservations,
  required TemplateIngredientParser parser,
  Map<String, RecipeLineWeight> recipeWeights = const {},
  InventoryItem? found,
}) {
  final line = run.lineOf(lineId);
  if (line == null) throw StateError('Line $lineId is gone.');
  final byId = {
    for (final item in [...items, ?found]) item.id: item,
  };
  final chosen = [for (final id in itemIds) ?byId[id]];
  final refilled = {
    for (final take in cookTakesFor(
      run: run,
      line: line,
      need: cookNeedOfEstimate(
        run,
        line,
        cookLineNeed(
          run,
          line,
          parseKochmodusLine(parser, run, line),
          firstItem: chosen.firstOrNull,
        ),
        chosen,
        recipeWeights[line.text],
      ),
      items: chosen,
      otherReservations: otherReservations,
    ))
      take.itemId: take,
  };
  // An item gone from the Vorrat keeps its take, so the line keeps showing
  // "Eintrag fehlt" instead of opening again.
  final kept = {
    if (line.settlement case LineAssigned(:final takes) when found == null)
      for (final take in takes) take.itemId: take,
  };
  return run.withTakes(lineId, [
    for (final id in itemIds)
      if (byId.containsKey(id)) ?refilled[id] else ?kept[id],
  ]);
}

// [lines] in their order, the rest of a line on the shopping list
// (`cookRestLineId`) right under that line instead of at the end.
List<CookRunLine> _restUnderOrigin(List<CookRunLine> lines) {
  final rests = {
    for (final line in lines)
      if (lines.any((origin) => cookRestLineId(origin.id) == line.id))
        line.id: line,
  };
  return [
    for (final line in lines)
      if (!rests.containsKey(line.id)) ...[
        line,
        ?rests[cookRestLineId(line.id)],
      ],
  ];
}
