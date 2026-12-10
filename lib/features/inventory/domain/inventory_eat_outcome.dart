import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/'
    'calorie_inventory_create_context.dart';
import 'package:yamt/features/calories/domain/calorie_product_lookup_models.dart';

/// Why an eat from the Vorrat was not logged.
enum InventoryEatFailure {
  /// The item holds no stock to take, or is gone.
  noStock,

  /// The item has no nutrition values to log.
  noNutrition,

  /// The diary entry and the stock change were not saved.
  notSaved,

  /// The amount needs the calorie editor, which saves eaten food, not plans.
  cannotPlan,
}

/// What happened to an eat from the Vorrat.
sealed class InventoryEatOutcome {
  const new();
}

/// The diary entry and the stock change were saved together.
final class InventoryEatLogged extends InventoryEatOutcome {
  /// Creates the outcome.
  const new(this.entry, {required this.takenAmount});

  /// The saved diary entry.
  final CalorieEntry entry;

  /// The stock the eat took, which is less than asked when the stock ran
  /// low.
  final int takenAmount;
}

/// The day lies after today, or the user planned it, so [entries] were saved
/// as plans, one per day. A plan takes no stock; the reserved stock was
/// released.
final class InventoryEatPlanned extends InventoryEatOutcome {
  /// Creates the outcome.
  const new(this.entries);

  /// The saved plans, in the order of their days; never empty.
  final List<CalorieEntry> entries;
}

/// The amount cannot be logged without the calorie editor. The stock stays
/// reserved: the eat flow opens the editor and calls [confirm] with the
/// entry it returns, or [cancel] when the editor closes without one. Exactly
/// one of them ends the eat.
final class InventoryEatNeedsEditor extends InventoryEatOutcome {
  /// Creates the outcome.
  const new({
    required this.profile,
    required this.inventoryContext,
    required this.confirm,
    required this.cancel,
  });

  /// The item's nutrition as a calorie product.
  final CalorieProductProfile profile;

  /// The amounts and the reserved stock for the editor.
  final CalorieInventoryCreateContext inventoryContext;

  /// Logs the entry that the calorie editor returned with the reserved stock.
  /// Fails when the reservation is gone, and releases it when the save
  /// fails or throws.
  final Future<InventoryEatOutcome> Function(CalorieEntry edited) confirm;

  /// Releases the reserved stock when the editor closes without an entry.
  final Future<void> Function() cancel;
}

/// Nothing was saved and the reserved stock was released.
final class InventoryEatFailed extends InventoryEatOutcome {
  /// Creates the outcome.
  const new(this.failure);

  /// Why it failed.
  final InventoryEatFailure failure;
}
