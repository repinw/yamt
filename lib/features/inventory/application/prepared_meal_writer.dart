import 'dart:developer' show log;

import 'package:uuid/uuid.dart';
import 'package:yamt/features/inventory/application/prepared_meal_mutation_models.dart';
import 'package:yamt/features/inventory/data/meal_stock_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_activity_event.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';

/// Reads and writes Vorrat meals for the meal mutations: one meal document
/// per change, or the meals together with their stock in one batch.
class PreparedMealWriter {
  /// Creates the writer. The history of a stock change names [_actor] and is
  /// left out without one. With `newMealsInPot`, meals that a change adds
  /// start in the pot.
  new({
    required this._meals,
    required this._stock,
    required this._actor,
    required this._clock,
    required this._logName,
    this._newMealsInPot = false,
    this._onSaved,
    String Function()? newId,
  }) : _newId = newId ?? const Uuid().v4;

  final PreparedMealRepository _meals;
  final MealStockRepository _stock;
  final InventoryActivityActor? _actor;
  final DateTime Function() _clock;
  final String _logName;
  final bool _newMealsInPot;
  final String Function() _newId;
  final PreparedMealSaved? _onSaved;

  /// This writer, which also tells [onSaved] each meal that a save changes.
  PreparedMealWriter reportingTo(PreparedMealSaved? onSaved) =>
      PreparedMealWriter(
        meals: _meals,
        stock: _stock,
        actor: _actor,
        clock: _clock,
        logName: _logName,
        newMealsInPot: _newMealsInPot,
        newId: _newId,
        onSaved: onSaved,
      );

  /// Reads the meals of the household that a change starts from.
  Future<List<PreparedMeal>> loadMeals() => _meals.readAllForChange();

  /// Writes the meals that [nextMeals] changes against [previousMeals].
  /// Throws when the repository throws.
  Future<bool> saveMeals({
    required List<PreparedMeal> previousMeals,
    required List<PreparedMeal> nextMeals,
  }) async {
    final next = _withPotState(previousMeals, nextMeals);
    final saved = await _meals.saveChanges(previous: previousMeals, next: next);
    if (saved) {
      _report(previousMeals, next);
    }
    return saved;
  }

  /// Writes what [nextItems] and [nextMeals] change against the previous
  /// lists, and the Vorrat history of the stock change, in one batch. Throws
  /// when that fails; then nothing is written.
  Future<void> saveMealsWithStock({
    required List<InventoryItem> previousItems,
    required List<InventoryItem> nextItems,
    required List<PreparedMeal> previousMeals,
    required List<PreparedMeal> nextMeals,
  }) async {
    final items = _changes(previousItems, nextItems, (item) => item.id);
    final meals = _changes(
      previousMeals,
      _withPotState(previousMeals, nextMeals),
      (meal) => meal.id,
    );
    final actor = _actor;
    await _stock.saveStockChange(
      items: items.saved,
      deletedItemIds: items.deletedIds,
      meals: meals.saved,
      deletedMealIds: meals.deletedIds,
      events: actor == null
          ? const <InventoryActivityEvent>[]
          : _stockEvents(actor, previousItems, nextItems),
    );
    _report(previousMeals, meals.saved);
  }

  /// Tells [_onSaved] each of [savedMeals] that differs from [previousMeals].
  void _report(
    List<PreparedMeal> previousMeals,
    List<PreparedMeal> savedMeals,
  ) {
    final before = {for (final meal in previousMeals) meal.id: meal};
    for (final meal in savedMeals) {
      final previous = before[meal.id];
      if (previous != null && previous != meal) {
        _onSaved?.call(previous, meal);
      }
    }
  }

  /// A new id for a saved meal or event.
  String buildId() => _newId();

  /// The time of the change.
  DateTime buildNow() => _clock();

  /// Writes one log message.
  void logMessage(String message) => log(message, name: _logName);

  List<PreparedMeal> _withPotState(
    List<PreparedMeal> previousMeals,
    List<PreparedMeal> nextMeals,
  ) {
    final previousIds = {for (final meal in previousMeals) meal.id};
    return [
      for (final meal in nextMeals)
        if (_newMealsInPot && !previousIds.contains(meal.id))
          meal.copyWith(inPot: true)
        else
          meal,
    ];
  }

  /// One history event per item whose stock differs between [beforeItems]
  /// and [afterItems].
  List<InventoryActivityEvent> _stockEvents(
    InventoryActivityActor actor,
    List<InventoryItem> beforeItems,
    List<InventoryItem> afterItems,
  ) {
    final beforeById = {for (final item in beforeItems) item.id: item};
    final afterById = {for (final item in afterItems) item.id: item};
    final events = <InventoryActivityEvent>[];
    final happenedAt = buildNow();

    for (final itemId in {...beforeById.keys, ...afterById.keys}) {
      final beforeItem = beforeById[itemId];
      final afterItem = afterById[itemId];
      final beforeAmount = beforeItem == null ? 0 : _stockAmount(beforeItem);
      final afterAmount = afterItem == null ? 0 : _stockAmount(afterItem);
      final delta = afterAmount - beforeAmount;
      if (delta == 0) {
        continue;
      }

      final eventItem = delta < 0 ? beforeItem : afterItem;
      if (eventItem == null) {
        continue;
      }

      events.add(
        InventoryActivityEvent.fromStockChange(
          id: buildId(),
          type: delta < 0
              ? InventoryActivityEventType.itemUsedInPreparedMeal
              : InventoryActivityEventType.itemReturnedFromPreparedMeal,
          actor: actor,
          item: eventItem,
          amount: delta.abs(),
          beforeQuantity: beforeItem?.quantity,
          afterQuantity: afterItem?.quantity,
          beforeCurrentAmount: beforeItem?.currentAmount,
          afterCurrentAmount: afterItem?.currentAmount,
          happenedAt: happenedAt,
        ),
      );
    }

    return events;
  }
}

/// The entries of [next] that differ from [previous], and the ids of
/// [previous] that [next] leaves out.
({List<T> saved, List<String> deletedIds}) _changes<T>(
  List<T> previous,
  List<T> next,
  String Function(T entry) idOf,
) {
  final before = {for (final entry in previous) idOf(entry): entry};
  final nextIds = {for (final entry in next) idOf(entry)};
  return (
    saved: [
      for (final entry in next)
        if (before[idOf(entry)] != entry) entry,
    ],
    deletedIds: [
      for (final id in before.keys)
        if (!nextIds.contains(id)) id,
    ],
  );
}

int _stockAmount(InventoryItem item) {
  if (item.usesAmountProgress) {
    return item.currentAmount;
  }
  return item.quantity;
}
