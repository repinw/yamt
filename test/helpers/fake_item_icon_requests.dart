import 'dart:async';

import 'package:yamt/features/settings/data/item_icon_requests_repository.dart';

/// The account's choice "Icons für Artikel ohne Bild" (settings Q17), as the
/// repository seam `ItemIconRequestsRepository` gives it, under the control
/// of a test.
///
/// Nothing is read until the test calls [emit] ("not read yet"); [fail] is
/// "unreadable". A watcher that starts later gets the last value at once, as
/// Firestore's cache does. [saveEnabled] keeps the call in [saved], and by
/// default the saved value is read back at once (a local write).
class FakeItemIconRequests implements ItemIconRequestsRepository {
  /// Creates the fake; [initial] is read at once when given.
  new({bool? initial}) : _known = initial;

  bool? _known;
  final _watchers = <StreamController<bool>>[];

  /// Every value that was saved, in order.
  final List<bool> saved = [];

  /// While set, [saveEnabled] does not end until it completes (a phone that
  /// is offline).
  Completer<void>? saveHold;

  /// Whether the saved value is read back by the watchers.
  bool readsOwnWrites = true;

  /// How many watchers listen now.
  int get watcherCount => _watchers.length;

  /// The account says the choice is [enabled].
  void emit(bool enabled) {
    _known = enabled;
    for (final watcher in [..._watchers]) {
      watcher.add(enabled);
    }
  }

  /// Reading the choice fails.
  void fail() {
    for (final watcher in [..._watchers]) {
      watcher.addError(StateError('the choice cannot be read (fake)'));
    }
  }

  @override
  Stream<bool> watchEnabled() {
    late StreamController<bool> controller;
    controller = StreamController<bool>(
      onListen: () {
        _watchers.add(controller);
        final known = _known;
        if (known != null) controller.add(known);
      },
      onCancel: () => _watchers.remove(controller),
    );
    return controller.stream;
  }

  @override
  Future<void> saveEnabled({required bool enabled}) async {
    saved.add(enabled);
    if (readsOwnWrites) emit(enabled);
    await saveHold?.future;
  }
}
