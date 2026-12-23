import 'package:yamt/features/kochmodus/presentation/models/kochmodus_view.dart';

/// The kinds of places of the bar of the cooking page, in the bar's order.
enum KochmodusSpot {
  /// "Utensilien": "Worin kochst du?".
  utensils,

  /// "Bereitlegen": "Mise en place".
  ready,

  /// A numbered step, or "Kochen" without numbered steps.
  cooking,

  /// "Portionen": "Fertig gekocht".
  portions,
}

/// One place of the bar; `guide` is the instruction of a numbered step,
/// `null` for every other place and for "Kochen".
typedef KochmodusPlace = ({KochmodusSpot spot, int? guide});

/// "Utensilien".
const KochmodusPlace kochmodusUtensilsPlace = (
  spot: KochmodusSpot.utensils,
  guide: null,
);

/// "Bereitlegen".
const KochmodusPlace kochmodusReadyPlace = (
  spot: KochmodusSpot.ready,
  guide: null,
);

/// "Portionen".
const KochmodusPlace kochmodusPortionsPlace = (
  spot: KochmodusSpot.portions,
  guide: null,
);

/// The numbered step of the instruction [guide], or "Kochen" without one.
KochmodusPlace kochmodusCookingPlace([int? guide]) =>
    (spot: KochmodusSpot.cooking, guide: guide);

/// The tab of the controller that shows [spot].
KochmodusStep kochmodusStepAt(KochmodusSpot spot) => switch (spot) {
  KochmodusSpot.utensils || KochmodusSpot.ready => KochmodusStep.pots,
  KochmodusSpot.cooking => KochmodusStep.cook,
  KochmodusSpot.portions => KochmodusStep.portion,
};

/// The places of the bar of [view], in its order. Free cooking has no
/// "Bereitlegen".
List<KochmodusPlace> kochmodusPlaces(KochmodusView view) => [
  kochmodusUtensilsPlace,
  if (!view.isFree) kochmodusReadyPlace,
  if (view.showGuide)
    for (var i = 0; i < view.guide.length; i++) kochmodusCookingPlace(i)
  else
    kochmodusCookingPlace(),
  kochmodusPortionsPlace,
];

/// The place [view] shows. [atUtensils] says which of "Bereitlegen" and
/// "Utensilien" is open, both stored as the pots.
KochmodusPlace kochmodusPlaceOf(
  KochmodusView view, {
  required bool atUtensils,
}) => switch (view.step) {
  KochmodusStep.pots when view.isFree || atUtensils => kochmodusUtensilsPlace,
  KochmodusStep.pots => kochmodusReadyPlace,
  KochmodusStep.cook => kochmodusCookingPlace(
    view.showGuide ? view.run.guideStep.clamp(0, view.guide.length - 1) : null,
  ),
  KochmodusStep.portion => kochmodusPortionsPlace,
};

/// How far into the cooking [place] is, in the order the main button goes:
/// "Bereitlegen", "Utensilien", the steps, "Portionen".
int kochmodusPlaceOrder(KochmodusPlace place) => switch (place.spot) {
  KochmodusSpot.ready => 0,
  KochmodusSpot.utensils => 1,
  KochmodusSpot.cooking => 2 + (place.guide ?? 0),
  // Past every step a recipe has.
  KochmodusSpot.portions => _pastEveryStep,
};

const int _pastEveryStep = 1 << 30;
