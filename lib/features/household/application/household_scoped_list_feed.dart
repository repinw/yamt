import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The list of a household scoped collection that a controller shows.
///
/// It watches the collection of the active household, keeps the newest list,
/// and hands it to the controller's state. An error of the watch, a refused
/// read included, is a normal load error: the feed never switches the
/// household. Each start begins a new [generation]; lists and errors of an
/// earlier one are ignored.
///
/// It is a part of its controller and gets that controller's ref. It holds
/// no state of its own beyond the watch and the newest list.
class HouseholdScopedListFeed<T> {
  /// Creates the feed for the controller behind ref; watch reaches the
  /// collection of the active household.
  new({required this._ref, required this._watch, required this._setState});

  /// The controller's ref of its current build; Riverpod makes a new one
  /// for each build.
  final Ref Function() _ref;
  final Stream<List<T>> Function() _watch;
  final void Function(AsyncValue<List<T>> state) _setState;

  StreamSubscription<List<T>>? _subscription;
  List<T>? _items;
  Completer<List<T>>? _pendingFirst;

  int _generation = 0;

  /// Counts the starts; a change begun in an earlier one is out of date.
  int get generation => _generation;

  /// The newest list: the last one streamed or published, or null before
  /// the first one.
  List<T>? get items => _items;

  /// Keeps [items] as the newest list and shows it.
  void publish(List<T> items) {
    _items = items;
    if (_ref().mounted) {
      _setState(AsyncData(items));
    }
  }

  /// Watches the active household again and completes with its first list.
  ///
  /// A start that a newer one replaces before its first list ends with the
  /// result of the newer one, so no caller waits for a list that is ignored.
  Future<List<T>> start() async {
    final first = Completer<List<T>>();
    final replaced = _pendingFirst;
    if (replaced != null && !replaced.isCompleted) {
      replaced.complete(first.future);
    }
    _pendingFirst = first;
    final started = ++_generation;
    final stream = _watch();
    // The generation drops what the old watch still delivers, so its
    // cancellation, which a stream may take long to finish, is not awaited.
    unawaited(close());
    _items = null;
    if (!_ref().mounted) {
      return <T>[];
    }
    _subscription = stream.listen(
      (items) {
        if (started != _generation) {
          return;
        }
        _items = items;
        if (!first.isCompleted) {
          first.complete(items);
          return;
        }
        publish(items);
      },
      onError: (Object error, StackTrace stackTrace) {
        if (started != _generation) {
          return;
        }
        if (!first.isCompleted) {
          first.completeError(error, stackTrace);
          return;
        }
        if (_ref().mounted) {
          _setState(AsyncError(error, stackTrace));
        }
      },
    );
    return await first.future;
  }

  /// Shows loading, starts again, and shows the result.
  Future<void> refresh() async {
    _setState(const AsyncLoading());
    final next = await AsyncValue.guard(start);
    if (_ref().mounted) {
      _setState(next);
    }
  }

  /// Stops watching.
  Future<void> close() async {
    final cancelled = _subscription?.cancel();
    _subscription = null;
    await cancelled;
  }
}
