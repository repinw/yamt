import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/application/prepared_meals.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';

/// Overrides for the one live list of the Vorrat items: the list follows
/// [source], the way the stream of the repository would feed it.
///
/// `inventoryItemsProvider.overrideWith(() => FakeInventoryItems(stream))`.
class FakeInventoryItems extends InventoryItems {
  /// Creates a list that follows [source].
  new(this.source);

  /// Creates a list that holds [items].
  new value(List<InventoryItem> items) : source = Stream.value(items);

  /// What the list follows.
  final Stream<List<InventoryItem>> source;

  @override
  FutureOr<List<InventoryItem>> build() =>
      _follow(ref, source, (next) => state = next);
}

/// Overrides for the one live list of the Vorrat meals: the list follows
/// [source].
///
/// `preparedMealsProvider.overrideWith(() => FakePreparedMeals(stream))`.
class FakePreparedMeals extends PreparedMeals {
  /// Creates a list that follows [source].
  new(this.source);

  /// Creates a list that holds [meals].
  new value(List<PreparedMeal> meals) : source = Stream.value(meals);

  /// What the list follows.
  final Stream<List<PreparedMeal>> source;

  @override
  FutureOr<List<PreparedMeal>> build() =>
      _follow(ref, source, (next) => state = next);
}

/// Completes with the first list of [source]; later lists and errors go to
/// [set], as the live list would show them.
Future<List<T>> _follow<T>(
  Ref ref,
  Stream<List<T>> source,
  void Function(AsyncValue<List<T>> next) set,
) {
  final first = Completer<List<T>>();
  final subscription = source.listen(
    (value) {
      if (first.isCompleted) {
        set(AsyncData(value));
      } else {
        first.complete(value);
      }
    },
    onError: (Object error, StackTrace stackTrace) {
      if (first.isCompleted) {
        set(AsyncError(error, stackTrace));
      } else {
        first.completeError(error, stackTrace);
      }
    },
  );
  ref.onDispose(() => unawaited(subscription.cancel()));
  return first.future;
}
