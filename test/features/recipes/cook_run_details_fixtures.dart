import 'package:yamt/features/recipes/domain/cook_run.dart';

/// [run] again, with what a cooking remembers of swaps (#1028): [swaps] (line
/// id to the new name) and [originals] (line id to the line of the Original,
/// filled only when a Fassung is cooked). The constructor takes both as named
/// parameters.
CookRun cookRunDetailed(
  CookRun run, {
  String? versionId,
  Map<String, String> swaps = const {},
  Map<String, String?> originals = const {},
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
  versionId: versionId ?? run.versionId,
  notWeighed: run.notWeighed,
  swaps: swaps,
  originals: originals,
);
