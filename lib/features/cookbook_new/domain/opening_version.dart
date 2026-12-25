import 'package:collection/collection.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_version.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

/// The id of the Fassung the page of a recipe opens with: the one the last of
/// [lastCooks] started with, `null` for the Original. A Fassung kept from that
/// cooking has a record of the same time; of those, the one cooked is the one
/// that was there before the cooking ended. Without the cooked Fassung among
/// [versions] it is the Original.
String? openingVersionId(
  List<RecipeLastCook> lastCooks,
  List<RecipeVersion> versions,
) {
  if (lastCooks.isEmpty) return null;
  final newest = lastCooks.map((last) => last.cookedAt).max;
  final cooked = [
    for (final last in lastCooks)
      if (last.cookedAt == newest) last.versionId,
  ];
  if (cooked.contains(null)) return null;
  if (cooked.contains(lastCookVersionId)) return lastCookVersionId;
  return versions
      .firstWhereOrNull(
        (version) =>
            cooked.contains(version.id) &&
            (cooked.length == 1 || !version.createdAt.isAfter(newest)),
      )
      ?.id;
}
