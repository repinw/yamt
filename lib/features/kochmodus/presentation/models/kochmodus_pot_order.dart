import 'dart:math' as math;

import 'package:collection/collection.dart';
import 'package:yamt/features/kitchen_utensils/domain/kitchen_utensil.dart';

/// How many tiles "Worin kochst du?" shows before "Alle zeigen".
const kochmodusShortPotCount = 4;

/// [utensils] in the order of "Worin kochst du?": with more than
/// [kochmodusShortPotCount], the last used for cooking first, then the never
/// used ones in their order.
List<KitchenUtensil> kochmodusPotOrder(List<KitchenUtensil> utensils) {
  if (utensils.length <= kochmodusShortPotCount) return utensils;
  final used = [
    for (final utensil in utensils)
      if (utensil.lastCookedAt case final at?) (at: at, utensil: utensil),
  ];
  mergeSort(used, compare: (a, b) => b.at.compareTo(a.at));
  return [
    for (final entry in used) entry.utensil,
    for (final utensil in utensils)
      if (utensil.lastCookedAt == null) utensil,
  ];
}

/// The ids of the tiles of the short view of [ordered]: every chosen one of
/// [chosenIds], and others from the front until [kochmodusShortPotCount] show.
Set<String> kochmodusShortPots(
  List<KitchenUtensil> ordered,
  List<String> chosenIds,
) {
  final chosen = {
    for (final utensil in ordered)
      if (chosenIds.contains(utensil.id)) utensil.id,
  };
  return {
    ...chosen,
    ...ordered
        .map((utensil) => utensil.id)
        .whereNot(chosen.contains)
        .take(math.max(0, kochmodusShortPotCount - chosen.length)),
  };
}
