import 'dart:async';

import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';

/// The first snapshot of a start, and whether that start may store the list
/// again: it received the stored list and is still the current start. A
/// later start or a stop makes it stale.
typedef ShoppingListStart = ({
  List<ShoppingListItem> items,
  bool Function() mayStore,
});

/// Manages the initial snapshot and subsequent realtime notifications.
class ShoppingListSubscription {
  Future<void> Function()? _cancelSubscription;
  Completer<ShoppingListStart?>? _initial;
  int _generation = 0;

  /// Replaces the stream and returns its first snapshot, or null when this
  /// start was replaced or stopped before it got one. A stream that ends
  /// without one gives an empty snapshot that may not be stored.
  Future<ShoppingListStart?> start(
    ShoppingListRepository repository, {
    required void Function(List<ShoppingListItem>) onData,
    required void Function(Object, StackTrace) onError,
  }) async {
    final pendingCancel = cancel();
    final generation = _generation;
    await pendingCancel;
    if (generation != _generation) return null;
    final initial = _initial = Completer<ShoppingListStart?>();
    final subscription = repository.watchAll().listen(
      (items) {
        if (!initial.isCompleted) {
          initial.complete((
            items: items,
            mayStore: () => generation == _generation,
          ));
        } else {
          onData(items);
        }
      },
      onError: (Object error, StackTrace stack) {
        if (!initial.isCompleted) {
          initial.completeError(error, stack);
        } else {
          onError(error, stack);
        }
      },
      onDone: () {
        if (!initial.isCompleted) {
          initial.complete((
            items: const <ShoppingListItem>[],
            mayStore: () => false,
          ));
        }
      },
    );
    _cancelSubscription = subscription.cancel;
    return await initial.future;
  }

  /// Releases realtime resources.
  Future<void> cancel() async {
    _generation++;
    final cancelSubscription = _cancelSubscription;
    _cancelSubscription = null;
    final initial = _initial;
    _initial = null;
    if (initial != null && !initial.isCompleted) initial.complete(null);
    await cancelSubscription?.call();
  }
}
