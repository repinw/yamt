import 'package:yamt/core/utils/log_failure.dart';
import 'package:yamt/features/kitchen_utensils/data/'
    'kitchen_utensil_repository_contract.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

const _logName = 'rememberCookedPots';

/// Stores on each utensil of [utensils] that [run] cooked in that it was used
/// for cooking at [now] (`KitchenUtensil.lastCookedAt`). "Zuletzt geändert"
/// and so the order of "Utensilien" stay. Each utensil is changed in its own
/// transaction on what the server holds, so another member's change stays and
/// a deleted utensil does not come back. A failure, offline too, is logged,
/// never thrown, and nothing is queued: the cooking is in the Vorrat already.
Future<void> rememberCookedPots(
  KitchenUtensilRepository utensils,
  CookRun run,
  DateTime now,
) async {
  final ids = switch (run.pots) {
    CookPotsChosen(:final pots) => {for (final pot in pots) pot.id},
    _ => const <String>{},
  };
  for (final id in ids) {
    try {
      await utensils.update(id, (stored) => stored.copyWith(lastCookedAt: now));
    } on Object catch (error, stackTrace) {
      logFailure(
        'Utensil $id was not marked as cooked in.',
        _logName,
        error,
        stackTrace,
      );
    }
  }
}
