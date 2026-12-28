import 'package:flutter_test/flutter_test.dart';

import 'offline_start_harness.dart';

// Source: OS8 in lib/features/household/CRITERIA.md. Before household data is
// wiped or a key is deleted, created or replaced, "restore requested", "no
// key" and "no other members" must come from a server answer; an answer from
// the phone's copy, also an empty one, does not count.
//
// The household has me and "Anna" on the server; this phone's copy knows only
// me (it was used when I was alone, and Anna joined later). Opened and closed
// again for each kind of "no network".

const _annaKeyPath = 'households/$home/keys/$anna';

void main() {
  for (final network in NoNetwork.values) {
    testWidgets(
      'OS8: the phone knows only me, the server also has Anna: offline '
      'nothing is done as if I were alone; online Anna is still a member and '
      'the data is the same (${network.name})',
      (tester) async {
        final world = await OfflineStartWorld.create();
        await world.serverProfile();
        await world.serverMember(me);
        await world.serverKey(me);
        await world.serverSkyr();
        await world.firstRunOnline(tester); // Alone: the phone knows only me.
        await world.serverMember(anna); // Anna joins on another phone.
        await world.serverKey(anna);
        final annaKey = await world.serverDoc(_annaKeyPath);
        final serverBefore = world.serverDump;
        world.goOffline(network);

        for (var run = 0; run < 2; run++) {
          // Opened, closed, opened again.
          final app = await world.restart(
            deviceOffline: network == NoNetwork.flight,
          );
          await world.elapse(tester, const Duration(seconds: 40));

          expect(
            world.phone.queuedWrites,
            isEmpty,
            reason: 'nothing is queued to be sent later (run $run)',
          );
          expect(world.serverDump, serverBefore);
          expect(app.sessionHistory, isNot(contains('restore')));
        }

        final app = await world.restart(
          deviceOffline: network == NoNetwork.flight,
        );
        await world.networkReturns(tester);
        final took = await world.elapseUntil(
          tester,
          () => app.isReady,
          limit: world.recoveryLimit(network),
        );

        expect(took, isNotNull, reason: 'history ${app.sessionHistory}');
        expect(await world.readyKeyBytes(app), await world.householdKeyBytes);
        expect(await world.serverDoc(_annaKeyPath), annaKey);
        expect(
          await world.serverDoc('households/$home/members/$anna'),
          containsPair('role', 'member'),
        );
        expect(await world.serverVorratIds(), ['skyr']);
        expect(await world.readVorrat(tester, app), ['Skyr']);
      },
    );
  }
}
