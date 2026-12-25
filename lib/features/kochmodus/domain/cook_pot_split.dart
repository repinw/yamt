import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

/// The lines of [run] by the meal they go into, keyed by [CookPot.id] in
/// the pots' order, or by [countedMealPotId] without a pot. Ignored lines
/// go nowhere, every other one as [cookPotIdOf] says. Empty until the cook
/// chose the pots.
Map<String, List<CookRunLine>> cookLinesByPot(CookRun run) {
  final byPot = switch (run.pots) {
    null => <String, List<CookRunLine>>{},
    CookCounted() => {countedMealPotId: <CookRunLine>[]},
    CookPotsChosen(:final pots) => {
      for (final pot in pots) pot.id: <CookRunLine>[],
    },
  };
  for (final line in run.lines) {
    if (line.settlement is LineIgnored) continue;
    byPot[cookPotIdOf(line, run.pots)]?.add(line);
  }
  return byPot;
}

/// The meal [line] belongs to with [pots]: with one pot the only one, with
/// two or more its [CookRunLine.potId], else the first pot;
/// [countedMealPotId] without a pot, and `null` until the cook chose.
String? cookPotIdOf(CookRunLine line, CookPotChoice? pots) => switch (pots) {
  null => null,
  CookCounted() => countedMealPotId,
  CookPotsChosen(:final pots) =>
    pots.any((pot) => pot.id == line.potId) ? line.potId : pots.first.id,
};
