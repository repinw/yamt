import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/household/application/household_access_lost_notice.dart';
import 'package:yamt/features/household/application/household_scope_provider.dart';

import 'offline_start_harness.dart';

// Source: OS9 in lib/features/household/CRITERIA.md (K16 unchanged). The
// shown household is a shared one; while my phone had no network, the admin
// removed me on the server. Without network: no dialog, no switch, the shared
// household stays shown with its content, nothing is wiped, deleted, created
// or encrypted again. When the network comes back, the server confirms the end
// of my membership and K16 applies: the notice is raised once and my own
// household is the shown one.

const _shared = 'shared';
const _own = 'own';

Future<OfflineStartWorld> _removedWhileOffline(
  WidgetTester tester,
  NoNetwork network,
) async {
  final world = await OfflineStartWorld.create();
  await world.serverProfile(shown: _shared, own: _own);
  await world.serverMember('admin', household: _shared);
  await world.serverMember(me, household: _shared);
  await world.serverMember(me, household: _own);
  await world.serverKey(me, household: _shared);
  await world.serverKey(me, household: _own);
  await world.serverSkyr(household: _shared);
  await world.firstRunOnline(tester);
  // The admin removes me: my member entry and my key entry.
  await world.phone.server.doc('households/$_shared/members/$me').delete();
  await world.phone.server.doc('households/$_shared/keys/$me').delete();
  world.goOffline(network);
  return world;
}

void main() {
  for (final network in NoNetwork.values) {
    testWidgets(
      'OS9: removed on the server while the phone had no network: no dialog '
      'and no switch, the shared household stays shown with its content, '
      'nothing is written (${network.name})',
      (tester) async {
        final world = await _removedWhileOffline(tester, network);
        final serverBefore = world.serverDump;

        final app = await world.restart(
          deviceOffline: network == NoNetwork.flight,
        );
        await world.elapse(tester, const Duration(seconds: 40));

        expect(
          app.container.read(householdAccessLostNoticeProvider).raised,
          isFalse,
          reason: 'no dialog while there is no network',
        );
        expect(app.container.read(activeHouseholdIdProvider), _shared);
        expect(app.isReady, isTrue, reason: 'history ${app.sessionHistory}');
        expect(await world.readVorrat(tester, app), ['Skyr']);
        expect(world.phone.queuedWrites, isEmpty);
        expect(world.serverDump, serverBefore);
      },
    );

    testWidgets(
      'OS9: the network comes back: the server confirms, the notice is '
      'raised once and my own household is the shown one (${network.name})',
      (tester) async {
        final world = await _removedWhileOffline(tester, network);
        final app = await world.restart(
          deviceOffline: network == NoNetwork.flight,
        );
        await world.elapse(tester, const Duration(seconds: 40));

        await world.networkReturns(tester);
        final took = await world.elapseUntil(
          tester,
          () => app.container.read(activeHouseholdIdProvider) == _own,
          limit: world.recoveryLimit(network),
        );

        expect(took, isNotNull, reason: 'history ${app.sessionHistory}');
        expect(
          app.container.read(householdAccessLostNoticeProvider).raised,
          isTrue,
          reason: 'K16: the dialog shows once',
        );
        expect(
          await world.serverDoc('users/$me'),
          containsPair('householdId', _own),
        );
        expect(
          (await world.phone.server
                  .collection('households/$_shared/key_restores')
                  .get())
              .docs,
          isEmpty,
          reason: 'a removed member asks for nothing',
        );
      },
    );
  }
}
