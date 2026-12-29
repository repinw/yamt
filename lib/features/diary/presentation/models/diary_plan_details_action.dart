import 'package:yamt/features/calories/domain/calorie_entry.dart';

/// What the user chose on the plan details page.
sealed class DiaryPlanDetailsAction {
  /// Creates the action for [plan].
  const new(this.plan);

  /// The plan as stored when the page closed; the page may have moved it.
  final CalorieEntry plan;
}

/// Eat the plan as planned.
final class DiaryPlanAccept extends DiaryPlanDetailsAction {
  /// Creates the action.
  const new(super.plan);
}

/// Remove the plan.
final class DiaryPlanRemove extends DiaryPlanDetailsAction {
  /// Creates the action.
  const new(super.plan);
}

/// Plan the food on more days.
final class DiaryPlanCopy extends DiaryPlanDetailsAction {
  /// Creates the action.
  const new(super.plan);
}

/// Save the plan with another amount or number of portions.
final class DiaryPlanChange extends DiaryPlanDetailsAction {
  /// Creates the action for the [changed] plan.
  const new(super.plan, this.changed);

  /// The plan with its new amount or portions.
  final CalorieEntry changed;
}
