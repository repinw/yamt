import 'package:yamt/features/kitchen_utensils/domain/kitchen_utensil.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_view.dart';

/// What is chosen on "Worin kochst du?": the utensils in the order they were
/// picked (the first is where the lines start), or "Ohne Topf".
typedef KochmodusPotPick = ({List<String> utensilIds, bool counted});

/// What "Utensilien" shows as chosen: [pick], the choice not stored yet, else
/// the run's.
KochmodusPotPick kochmodusShownPick(
  KochmodusView view,
  KochmodusPotPick? pick,
) =>
    pick ??
    (utensilIds: [for (final pot in view.pots) pot.id], counted: view.counted);

/// The utensils of [pick] that the household still has, in pick order.
List<KitchenUtensil> kochmodusPickedUtensils(
  KochmodusView view,
  KochmodusPotPick pick,
) {
  final utensils = {for (final utensil in view.utensils) utensil.id: utensil};
  return [for (final id in pick.utensilIds) ?utensils[id]];
}

/// Whether [pick] says what to cook in.
bool kochmodusPickReady(KochmodusView view, KochmodusPotPick pick) =>
    pick.counted || kochmodusPickedUtensils(view, pick).isNotEmpty;
