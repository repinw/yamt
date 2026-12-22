import 'dart:async';

import 'package:yamt/features/inventory/data/inventory_item_repository_contract.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import '../../../helpers/inventory_item_whole_list_writes.dart';

/// A Vorrat in memory that, like the real one, also answers the "recently
/// picked" read: items added by hand or eaten from, newest first.
class FakeSearchVorrat
    with InventoryItemWholeListWrites
    implements InventoryItemRecentManualReader {
  /// Creates the Vorrat with [items].
  new(List<InventoryItem> items) : items = List.of(items);

  /// The stored Vorrat.
  List<InventoryItem> items;

  final _changes = StreamController<List<InventoryItem>>.broadcast();

  @override
  bool get supportsLimitedRecentManualReads => true;

  @override
  Future<bool> appendAll(List<InventoryItem> items) =>
      replaceItems([...this.items, ...items]);

  @override
  Future<List<InventoryItem>> readAll() async {
    await Future<void>.delayed(Duration.zero);
    return List.of(items);
  }

  @override
  Future<List<InventoryItem>> readRecentManualItems({
    required int limit,
  }) async {
    await Future<void>.delayed(Duration.zero);
    return items.where((item) => item.isManuallyAdded).take(limit).toList();
  }

  @override
  Future<bool> replaceItems(List<InventoryItem> items) async {
    this.items = List.of(items);
    _changes.add(List.of(items));
    return true;
  }

  @override
  Stream<List<InventoryItem>> watchAll() async* {
    await Future<void>.delayed(Duration.zero);
    yield List.of(items);
    yield* _changes.stream;
  }
}

/// Per 100 g label values; a null value is a value the food does not have.
GlobalFoodNutrition label({
  double? kcal,
  double? fat,
  double? carbs,
  double? protein,
}) {
  return GlobalFoodNutrition(
    qualityStatus: GlobalFoodNutritionQualityStatus.unverified,
    per100Kcal: kcal,
    per100Fat: fat,
    per100Carbs: carbs,
    per100Protein: protein,
  );
}
