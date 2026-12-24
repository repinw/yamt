import 'package:yamt/core/utils/log_failure.dart';
import 'package:yamt/features/kitchen_utensils/data/'
    'kitchen_utensil_repository_contract.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

const _logName = 'rememberCookedPots';

/// Stores on each utensil of [utensils] that [run] cooked in that it was used
/// for cooking at [now] (`KitchenUtensil.lastCookedAt`). "Zuletzt geändert"
/// and so the order of "Utensilien" stay. A failure is logged, never thrown:
/// the cooking is in the Vorrat already.
Future<void> rememberCookedPots(
  KitchenUtensilRepository utensils,
  CookRun run,
  DateTime now,
) async {
  final ids = switch (run.pots) {
    CookPotsChosen(:final pots) => {for (final pot in pots) pot.id},
    _ => const <String>{},
  };
  if (ids.isEmpty) return;
  try {
    for (final utensil in await utensils.readAll()) {
      if (!ids.contains(utensil.id)) continue;
      if (!await utensils.save(utensil.copyWith(lastCookedAt: now))) {
        logFailure(
          'Utensil ${utensil.id} was not marked as cooked in.',
          _logName,
          StateError('not saved'),
          StackTrace.current,
        );
      }
    }
  } on Object catch (error, stackTrace) {
    logFailure(
      'The pots of ${run.id} were not marked as cooked in.',
      _logName,
      error,
      stackTrace,
    );
  }
}
