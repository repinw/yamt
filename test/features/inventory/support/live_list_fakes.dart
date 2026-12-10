import 'dart:async';

import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';

import '../../../helpers/fake_cook_run_repository.dart';
import '../../../helpers/fake_inventory_item_repository.dart';
import '../../../helpers/fake_prepared_meal_repository.dart';

/// A Vorrat whose live list fails while [failing] is set, so a test can
/// send an error down the stream and then let a retry succeed.
class FlakyInventoryItemRepository extends FakeInventoryItemRepository {
  /// Starts with [items].
  new([super.items = const <InventoryItem>[]]);

  /// Whether the next live lists fail.
  bool failing = false;

  /// What a failing live list throws.
  Object failure = StateError('offline');

  @override
  Stream<List<InventoryItem>> watchAll() =>
      failing ? Stream.error(failure) : super.watchAll();
}

/// Prepared meals that stream every change and fail while [failing] is set.
class LivePreparedMealRepository extends FakePreparedMealRepository {
  /// Starts with [meals].
  new({super.meals});

  /// Whether the next live lists fail.
  bool failing = false;

  /// What a failing live list throws.
  Object failure = StateError('offline');

  final _changes = StreamController<List<PreparedMeal>>.broadcast();

  @override
  Stream<List<PreparedMeal>> watchAll() async* {
    if (failing) {
      Error.throwWithStackTrace(failure, StackTrace.current);
    }
    yield List.of(meals);
    yield* _changes.stream;
  }

  /// Stores [meal] and tells every live list.
  Future<void> put(PreparedMeal meal) async {
    await save(meal);
    _changes.add(List.of(meals));
  }

  /// Deletes the meal [id] and tells every live list.
  Future<void> remove(String id) async {
    await delete(id);
    _changes.add(List.of(meals));
  }
}

/// Cook runs that fail while [failing] is set.
class FlakyCookRunRepository extends FakeCookRunRepository {
  /// Starts with [runs].
  new({super.runs});

  /// Whether the next live lists fail.
  bool failing = false;

  @override
  Stream<List<CookRun>> watchAll() =>
      failing ? Stream.error(StateError('offline')) : super.watchAll();
}
