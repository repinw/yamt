import 'package:flutter_test/flutter_test.dart';

import 'offline_start_harness.dart';

// Source: OS6 in lib/features/household/CRITERIA.md. The household key is on
// the server, but not in this phone's cache, and there is no network (flight
// mode, or a connected network that does not answer). Nothing is created or
// wiped: no new key, no change of the key on the server, no restore request,
// no write at all. When the network is back, the app uses the key from the
// server and nothing is lost.

const _keyPath = 'households/$home/keys/$me';
const _restorePath = 'households/$home/key_restores/$me';

/// A phone with the profile and the membership in its cache, but without the
/// key; the server has everything.
Future<OfflineStartWorld> _phoneWithoutKey() async {
  final world = await OfflineStartWorld.create();
  await world.serverProfile();
  await world.serverMember(me);
  await world.serverKey(me);
  await world.serverSkyr();
  await world.cachedProfile();
  await world.cachedMember(me);
  return world;
}

void main() {
  for (final network in NoNetwork.values) {
    testWidgets(
      'OS6: no key in the cache, one on the server, no network: no write, '
      'no new key, no restore request (${network.name})',
      (tester) async {
        final world = await _phoneWithoutKey();
        final serverBefore = world.serverDump;
        world.goOffline(network);

        final app = await world.open(
          deviceOffline: network == NoNetwork.flight,
        );
        await world.elapse(tester, const Duration(minutes: 1));

        expect(
          world.phone.queuedWrites,
          isEmpty,
          reason: 'nothing is queued to be sent later',
        );
        expect(world.serverDump, serverBefore);
        expect(await world.serverDoc(_restorePath), isNull);
        expect(await world.serverDoc(_keyPath), isNotNull);
        expect(app.sessionHistory, isNot(contains('restore')));
        expect(
          app.sessionHistory,
          isNot(contains('ready')),
          reason:
              'a key that is not on the phone cannot be ready: '
              '${app.sessionHistory}',
        );
      },
    );

    testWidgets(
      'OS6: the network comes back: the app uses the key from the server, '
      'nothing is lost, nothing is created (${network.name})',
      (tester) async {
        final world = await _phoneWithoutKey();
        final serverKey = await world.serverDoc(_keyPath);
        world.goOffline(network);
        final app = await world.open(
          deviceOffline: network == NoNetwork.flight,
        );
        await world.elapse(tester, const Duration(minutes: 1));

        await world.networkReturns(tester);
        final took = await world.elapseUntil(
          tester,
          () => app.isReady,
          limit: world.recoveryLimit(network),
        );

        expect(took, isNotNull, reason: 'history ${app.sessionHistory}');
        expect(await world.readyKeyBytes(app), await world.householdKeyBytes);
        expect(await world.serverDoc(_keyPath), serverKey);
        expect(await world.serverDoc(_restorePath), isNull);
        expect(await world.serverVorratIds(), ['skyr']);
        expect(await world.readVorrat(tester, app), ['Skyr']);
        expect(app.sessionHistory, isNot(contains('restore')));
      },
    );
  }
}
