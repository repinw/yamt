import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/application/calorie_entry_saver.dart';
import 'package:yamt/features/calories/application/'
    'calorie_overview_revision_provider.dart';
import 'package:yamt/features/calories/data/calorie_log_repository.dart';
import 'package:yamt/features/calories/data/calorie_log_repository_contract.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/application/'
    'inventory_plan_accept_service.dart';
import 'package:yamt/features/inventory/application/'
    'inventory_quick_eat_data_providers.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';

/// Overrides for a diary where a tap on the check button of a plan eats it:
/// the plan leaves the plans and the same entry lands in the day log, as the
/// real service does for a plan without stock. With [missedStock] the food is
/// gone from the Vorrat.
List<Override> planAcceptOverrides(
  PlannedEntryRepository plans, {
  bool missedStock = false,
}) => [
  inventoryQuickEatInventoryProvider.overrideWith(
    (ref) async => const InventoryQuickEatInventoryData(items: [], meals: []),
  ),
  inventoryPlanAcceptServiceProvider.overrideWith(
    (ref) => _EatingAcceptService(
      plans,
      ref.read(calorieLogRepositoryProvider),
      ref.read(calorieEntrySaverProvider),
      ref.read(calorieOverviewRevisionProvider.notifier),
      missedStock: missedStock,
    ),
  ),
];

class _EatingAcceptService implements InventoryPlanAcceptService {
  const new(
    this._plans,
    this._log,
    this._save,
    this._revision, {
    required this.missedStock,
  });

  final bool missedStock;

  final PlannedEntryRepository _plans;
  final CalorieLogRepositoryContract _log;
  final CalorieEntrySaver _save;
  final CalorieOverviewRevision _revision;

  @override
  Future<InventoryPlanAcceptResult> accept(
    CalorieEntry plan, {
    required List<InventoryItem> items,
    required List<PreparedMeal> meals,
    MealType? mealType,
  }) async {
    final entry = plan.copyWith(mealType: mealType);
    await _plans.deletePlannedEntry(plan.id);
    await _save(entry);
    _revision.markChanged();
    return (entry: entry, missedStock: missedStock);
  }

  @override
  Future<void> undo(CalorieEntry entry, CalorieEntry plan) async {
    await _log.deleteEntry(entry.id);
    await _plans.savePlannedEntry(plan);
    _revision.markChanged();
  }
}
