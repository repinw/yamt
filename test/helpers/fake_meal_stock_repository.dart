import 'package:yamt/features/inventory/data/inventory_activity_event_repository.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/meal_stock_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_activity_event.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';

/// A [MealStockRepository] over the in-memory item and meal fakes a test
/// already has. A stock change goes into them and into the history, or, when
/// [failure] is set, nowhere: it throws before anything is written, as the
/// real batch does. A write that the fake item or meal repository refuses
/// (it returns false) also makes the change throw, but unlike the real batch it
/// does not undo the writes before it: items go first, then meals. A test of
/// "nothing is written" uses [failure]. The fake does not read the fakes it
/// writes into, so their read counters stay as the service left them.
class FakeMealStockRepository implements MealStockRepository {
  /// Writes into [items] and [meals]. The events also go to [activity], when
  /// a test keeps its own history.
  new({required this.items, required this.meals, this.activity});

  /// The Vorrat that a stock change writes.
  final InventoryItemRepository items;

  /// The meals that a stock change writes.
  final PreparedMealRepository meals;

  /// A history that also takes the events, or null.
  final InventoryActivityEventRepository? activity;

  /// Every event written, in order.
  final List<InventoryActivityEvent> events = [];

  /// What the next calls throw instead of writing, or null to write.
  Object? failure;

  @override
  Future<void> saveStockChange({
    required List<InventoryItem> items,
    required List<String> deletedItemIds,
    required List<PreparedMeal> meals,
    required List<String> deletedMealIds,
    required List<InventoryActivityEvent> events,
  }) async {
    final failure = this.failure;
    if (failure != null) {
      Error.throwWithStackTrace(failure, StackTrace.current);
    }
    if (items.isEmpty &&
        deletedItemIds.isEmpty &&
        meals.isEmpty &&
        deletedMealIds.isEmpty &&
        events.isEmpty) {
      return;
    }
    for (final item in items) {
      _written(await this.items.save(item));
    }
    for (final id in deletedItemIds) {
      _written(await this.items.delete(id));
    }
    for (final meal in meals) {
      _written(await this.meals.save(meal));
    }
    for (final id in deletedMealIds) {
      _written(await this.meals.delete(id));
    }
    this.events.addAll(events);
    if (events.isNotEmpty) {
      await activity?.appendAll(events);
    }
  }

  /// A write that the fake item or meal repository refuses fails the change,
  /// as a rejected batch does.
  void _written(bool accepted) {
    if (!accepted) {
      throw StateError('The stock change was refused.');
    }
  }
}
