import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/settings/data/item_icon_requests_repository.dart';
import 'package:yamt/features/settings/presentation/controllers/item_icon_requests_controller.dart';

import '../../../../helpers/fake_item_icon_requests.dart';

void main() {
  test('G20: off tapped while the first read is on its way; the older read '
      '"on" arrives, then the own write is read back: the state is never '
      'on after the tap', () async {
    // The app root opens the gate for names whenever this state is true, so a
    // moment of true after the tap would let names out (G20: off counts at
    // once).
    final choice = FakeItemIconRequests()..readsOwnWrites = false;
    final container = ProviderContainer(
      overrides: [
        itemIconRequestsRepositoryProvider.overrideWith((ref) => choice),
      ],
    );
    addTearDown(container.dispose);
    final states = <bool?>[];
    container.listen(
      itemIconRequestsControllerProvider,
      (_, next) => states.add(next),
      fireImmediately: true,
    );
    await pumpEventQueue();
    expect(states, [null]);

    unawaited(
      container
          .read(itemIconRequestsControllerProvider.notifier)
          .setEnabled(enabled: false),
    );
    await pumpEventQueue();
    choice.emit(true); // the older read, from before the tap
    await pumpEventQueue();
    choice.emit(false); // the own write read back
    await pumpEventQueue();

    expect(states.skip(1), isNot(contains(true)));
    expect(states.last, isFalse);
  });
}
