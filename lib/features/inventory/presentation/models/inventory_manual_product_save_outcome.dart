import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/domain/inventory_eat_outcome.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

/// Manual product inventory save status.
enum InventoryManualProductSaveStatus {
  /// Product was saved.
  saved,

  /// The food was planned: plans were saved, and no product.
  planned,

  /// User canceled a required save step.
  canceled,

  /// Save failed.
  failed,
}

/// Manual product inventory save outcome.
class InventoryManualProductSaveOutcome {
  const new _({
    required this.status,
    this.item,
    this.plans,
    this.pickedDays = false,
    this.planFailure,
  });

  /// Saved outcome.
  factory saved(InventoryItem item) {
    return InventoryManualProductSaveOutcome._(
      status: InventoryManualProductSaveStatus.saved,
      item: item,
    );
  }

  /// Planned outcome: [plans] were saved instead of the product.
  ///
  /// [pickedDays] tells that the plans were planned on days picked in the
  /// eat sheet.
  factory planned(List<CalorieEntry> plans, {required bool pickedDays}) {
    return InventoryManualProductSaveOutcome._(
      status: InventoryManualProductSaveStatus.planned,
      plans: plans,
      pickedDays: pickedDays,
    );
  }

  /// Failed outcome of a plan, for [planFailure].
  const new planFailed(InventoryEatFailure planFailure)
    : this._(
        status: InventoryManualProductSaveStatus.failed,
        planFailure: planFailure,
      );

  /// Canceled outcome.
  const new canceled()
    : this._(status: InventoryManualProductSaveStatus.canceled);

  /// Failed outcome.
  const new failed() : this._(status: InventoryManualProductSaveStatus.failed);

  /// Outcome status.
  final InventoryManualProductSaveStatus status;

  /// Saved inventory item.
  final InventoryItem? item;

  /// The saved plans, one per day, when the food was planned.
  final List<CalorieEntry>? plans;

  /// Whether the plans were planned on days picked in the eat sheet.
  final bool pickedDays;

  /// Why the plan failed, when a plan failed.
  final InventoryEatFailure? planFailure;
}
