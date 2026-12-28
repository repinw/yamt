import 'dart:developer' show log;

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/features/settings/data/item_icon_requests_repository.dart';

part 'item_icon_requests_controller.g.dart';

const _logName = 'ItemIconRequestsController';

/// Whether the names of items without a picture may go to the icon server, as
/// the account holds it; null while that is not known or cannot be read.
///
/// The settings row and the app root, which lets names be sent only while
/// this is true, both read this state.
@riverpod
class ItemIconRequestsController extends _$ItemIconRequestsController {
  bool? _lastRead;

  // While true, a read of "on" is older than the own "off" and does not count.
  var _awaitingOwnOff = false;

  @override
  bool? build() {
    // A rebuild, such as for another account, starts from null again.
    _lastRead = null;
    _awaitingOwnOff = false;
    final subscription = ref
        .watch(itemIconRequestsRepositoryProvider)
        .watchEnabled()
        .listen(
          (enabled) {
            _lastRead = enabled;
            if (enabled && _awaitingOwnOff) return;
            _awaitingOwnOff = false;
            state = enabled;
          },
          onError: (Object error, StackTrace stackTrace) {
            state = null;
            log(
              'Failed to read the icon request setting.',
              name: _logName,
              error: error,
              stackTrace: stackTrace,
            );
          },
        );
    ref.onDispose(subscription.cancel);
    return null;
  }

  /// Turns the icon requests on or off. Counts at once, also offline.
  Future<void> setEnabled({required bool enabled}) async {
    // The stream gives no value twice in a row: after a read of "on", the
    // next "on" can only follow an "off".
    _awaitingOwnOff = !enabled && _lastRead != true;
    state = enabled;
    try {
      await ref
          .read(itemIconRequestsRepositoryProvider)
          .saveEnabled(enabled: enabled);
    } on Object catch (error, stackTrace) {
      log(
        'Failed to save the icon request setting.',
        name: _logName,
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}
