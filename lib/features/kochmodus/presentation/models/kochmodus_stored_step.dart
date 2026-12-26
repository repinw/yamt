import 'package:yamt/features/kochmodus/presentation/models/kochmodus_view.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';

/// The tab that shows the run on [step]; a run that has not cooked yet
/// shows "Bereitlegen" or "Utensilien".
KochmodusStep kochmodusStepOf(CookRunStep step) => switch (step) {
  CookRunStep.pots ||
  CookRunStep.assign ||
  CookRunStep.paused => KochmodusStep.pots,
  CookRunStep.cook => KochmodusStep.cook,
  CookRunStep.portion => KochmodusStep.portion,
};

/// The step to store when the cook opens the tab [step] of the stored [run],
/// also going back from "Portionen" to "Kochen", so "Läuft" says where the
/// cook is and the cooking opens there again. `null` to store nothing: while
/// the run is paused or not stored, and on a look at "Utensilien" or
/// "Bereitlegen" once it cooks.
CookRunStep? kochmodusStepToStore(CookRun? run, KochmodusStep step) =>
    switch ((run?.step, step)) {
      (null || CookRunStep.paused, _) => null,
      (CookRunStep.cook || CookRunStep.portion, KochmodusStep.pots) => null,
      (_, KochmodusStep.pots) => CookRunStep.pots,
      (_, KochmodusStep.cook) => CookRunStep.cook,
      (_, KochmodusStep.portion) => CookRunStep.portion,
    };
