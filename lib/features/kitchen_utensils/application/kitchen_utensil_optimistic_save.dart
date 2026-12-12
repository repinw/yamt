import 'dart:developer' show log;

import 'package:yamt/features/kitchen_utensils/data/'
    'kitchen_utensil_repository_contract.dart';
import 'package:yamt/features/kitchen_utensils/domain/kitchen_utensil.dart';
import 'package:yamt/features/kitchen_utensils/domain/kitchen_utensil_rules.dart';

const _logName = 'KitchenUtensilOptimisticSave';

/// Reports whether the owning controller can still write state.
typedef KitchenUtensilMountedReader = bool Function();

/// Writes a sorted kitchen utensil list into controller state.
typedef KitchenUtensilListWriter = void Function(List<KitchenUtensil>);

/// Shows [nextUtensils] at once, saves [utensil], and shows
/// [previousUtensils] again when the save fails. Returns whether it was saved.
Future<bool> saveKitchenUtensilOptimistically({
  required KitchenUtensilRepository repository,
  required List<KitchenUtensil> previousUtensils,
  required List<KitchenUtensil> nextUtensils,
  required KitchenUtensil utensil,
  required KitchenUtensilMountedReader canWrite,
  required KitchenUtensilListWriter writeUtensils,
}) async {
  if (canWrite()) {
    writeUtensils(sortKitchenUtensils(nextUtensils));
  }

  try {
    final saved = await repository.save(utensil);
    if (!saved && canWrite()) {
      writeUtensils(sortKitchenUtensils(previousUtensils));
    }
    return saved;
  } on Object catch (error, stackTrace) {
    log(
      'Failed to persist kitchen utensil mutation.',
      name: _logName,
      error: error,
      stackTrace: stackTrace,
    );
    if (canWrite()) {
      writeUtensils(sortKitchenUtensils(previousUtensils));
    }
    return false;
  }
}
