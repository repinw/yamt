import 'package:collection/collection.dart';
import 'package:yamt/core/utils/log_failure.dart';
import 'package:yamt/features/inventory/application/prepared_meal_from_items.dart';
import 'package:yamt/features/inventory/application/prepared_meal_mutation_models.dart';
import 'package:yamt/features/inventory/data/cooked_meal_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_template_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_consumption.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

/// The picture of a cooked meal: an own photo by its local id, else a link.
typedef CookedMealPicture = ({String? assetId, String? url});

/// The picture for the meals of [run]: the recipe's as it is now, such as one
/// added while cooking, else the one the run took along. It reads the local
/// copy first, so it works offline, and a failure never stops the cooking.
Future<CookedMealPicture> cookedMealPicture(
  CookRun run,
  PreparedMealTemplateRepository templates,
) async {
  final taken = (assetId: run.imageAssetId, url: run.imageUrl);
  final recipeId = run.recipeId;
  if (recipeId == null) return taken;
  try {
    final recipe = (await templates.watchAll().first).firstWhereOrNull(
      (recipe) => recipe.id == recipeId,
    );
    final picture = (assetId: recipe?.imageAssetId, url: recipe?.imageUrl);
    return picture.assetId == null && picture.url == null ? taken : picture;
  } on Object catch (error, stackTrace) {
    logFailure(
      'Failed to read the picture of the cooked recipe.',
      'CookRunFinishService',
      error,
      stackTrace,
    );
    return taken;
  }
}

/// What [lines] take from each item; takes of 0 write nothing.
Map<String, int> cookTakenAmounts(List<CookRunLine> lines) {
  final amounts = <String, int>{};
  for (final line in lines) {
    if (line.settlement case LineAssigned(:final takes)) {
      for (final take in takes) {
        if (take.amount > 0) {
          amounts[take.itemId] = (amounts[take.itemId] ?? 0) + take.amount;
        }
      }
    }
  }
  return amounts;
}

/// The foods of a meal that takes [amounts] from the items. An added item holds
/// the cook's stock, so discarding the meal gives it back instead of deleting
/// it.
List<PreparedMealItemInput> cookMealInputs(Map<String, int> amounts) => [
  for (final MapEntry(:key, :value) in amounts.entries)
    PreparedMealItemInput(itemId: key, usedAmount: value),
];

/// The id of the meal the cooking [run] makes of the pot [potId].
String cookMealId(CookRun run, String potId) => '${run.cookingId}-$potId';

/// The meal of the pot [potId], built from the items before cooking, so a
/// second pot does not see the first one's takes.
PreparedMeal cookRunMeal(
  CookRun run,
  String potId,
  Map<String, int> amounts,
  List<InventoryItem> items,
  CookedMealPicture picture,
  DateTime now,
) {
  final draft = run.meals.where((meal) => meal.potId == potId).firstOrNull;
  if (draft == null) {
    // cookFinishBlocks names it first.
    throw StateError('Cook run ${run.id} has no meal for pot $potId.');
  }
  final typed = draft.name.trim();
  final name = typed.isEmpty ? run.name.trim() : typed;
  if (name.isEmpty) {
    // The page fills in the default name; free cooking has no run name.
    throw StateError('Cook run ${run.id} has no name for pot $potId.');
  }
  final meal = buildPreparedMealCreationResult(
    currentItems: items,
    preparedMealId: cookMealId(run, potId),
    now: now,
    name: name,
    imageAssetId: picture.assetId,
    totalPortions: draft.count,
    inputs: cookMealInputs(amounts),
  ).preparedMeal;
  final (emptyWeight, inCans) = switch (run.pots) {
    CookPotsChosen(:final pots, :final inCans) => (
      pots.where((pot) => pot.id == potId).firstOrNull?.emptyWeight,
      inCans,
    ),
    _ => (null, false),
  };
  final gross = draft.grossWeight;
  final net = emptyWeight == null || gross == null ? null : gross - emptyWeight;
  // Cans and pieces left the pot, so eating never weighs it again; pieces
  // have no weight at all (PreparedMealRules).
  final staysInPot = !inCans && !draft.inPieces;
  return meal.copyWith(
    imageUrl: picture.url,
    potTareWeight: net != null && staysInPot ? emptyWeight : null,
    finalNetWeight: draft.inPieces ? null : net,
    servedInPieces: draft.inPieces ? true : null,
    fromCookingMode: true,
  );
}

/// The item [before] after all pots took [total] from it.
CookedStockChange cookStockChange(InventoryItem? before, int total) {
  if (before == null) {
    throw const PreparedMealBuildException(
      PreparedMealCreationFailureReason.itemUnavailable,
    );
  }
  final after = before.reducedBy(total);
  if (after == null) {
    throw const PreparedMealBuildException(
      PreparedMealCreationFailureReason.insufficientAmount,
    );
  }
  return (before: before, after: after);
}
