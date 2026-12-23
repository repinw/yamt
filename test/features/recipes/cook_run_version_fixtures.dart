import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';

/// [run] again, with the Fassung it started with and the lines that are
/// "zählt nicht mit" (step 1 of #1028). The constructor takes both as named
/// parameters; a run built without them has no Fassung and none "zählt nicht
/// mit".
CookRun cookRunWith(
  CookRun run, {
  String? versionId,
  Set<String> notWeighed = const {},
}) => CookRun(
  id: run.id,
  kind: run.kind,
  step: run.step,
  recipeId: run.recipeId,
  name: run.name,
  imageAssetId: run.imageAssetId,
  imageUrl: run.imageUrl,
  basePortions: run.basePortions,
  portions: run.portions,
  steps: run.steps,
  startedBy: run.startedBy,
  startedByName: run.startedByName,
  startedAt: run.startedAt,
  lines: run.lines,
  pots: run.pots,
  withGuide: run.withGuide,
  guideStep: run.guideStep,
  timers: run.timers,
  meals: run.meals,
  toCookbook: run.toCookbook,
  droppedItemIds: run.droppedItemIds,
  versionId: versionId,
  notWeighed: notWeighed,
);

/// A recipe line with its own [text], to tell "Salz" from "Kümmel".
CookRunLine textLine(
  String id,
  String text, {
  LineSettlement settlement = const LineOpen(),
  int? weighed,
}) => CookRunLine(
  id: id,
  text: text,
  origin: CookLineOrigin.recipe,
  conversion: null,
  amount: null,
  amountPortions: null,
  amountUnit: null,
  settlement: settlement,
  weighed: weighed,
  potId: null,
  addedItemIds: const [],
);
