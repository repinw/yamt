import 'package:flutter_test/flutter_test.dart';

import 'offline_start_harness.dart';

// Source: OS1 in lib/features/household/CRITERIA.md. A place that this phone
// loaded earlier shows its content at a start without network, without
// waiting for the app's tries (about 38 seconds). On a connected network
// that does not answer, a loading view for up to 10 seconds is allowed.
//
// At the level of the household key session: its state is "ready", so the
// Vorrat, the Kochbuch and the Einkaufsliste read through the household key
// as they do online. The real session, its repositories and the real Vorrat
// repository run over a phone with a server and its own cache.

/// How long the content may take: at once, or up to 10 seconds.
Duration _allowed(NoNetwork network) => switch (network) {
  NoNetwork.flight => const Duration(seconds: 2),
  NoNetwork.hanging => const Duration(seconds: 11),
};

Future<OfflineStartWorld> _usedPhone(WidgetTester tester) async {
  final world = await OfflineStartWorld.create();
  await world.serverProfile();
  await world.serverMember(me);
  await world.serverKey(me);
  await world.serverSkyr();
  await world.firstRunOnline(tester);
  return world;
}

void main() {
  for (final network in NoNetwork.values) {
    testWidgets(
      'OS1: the key was loaded earlier, no restore request: the session is '
      'ready without waiting for the tries and the Vorrat reads "Skyr" '
      '(${network.name})',
      (tester) async {
        final world = await _usedPhone(tester);
        world.goOffline(network);
        final serverBefore = world.serverDump;

        final app = await world.restart(
          deviceOffline: network == NoNetwork.flight,
        );
        final took = await world.elapseUntil(
          tester,
          () => app.isReady,
          limit: _allowed(network),
        );

        expect(
          took,
          isNotNull,
          reason:
              'ready in ${_allowed(network)}; history ${app.sessionHistory}',
        );
        expect(app.sessionHistory, isNot(contains('error')));
        expect(await world.readVorrat(tester, app), contains('Skyr'));
        expect(world.phone.queuedWrites, isEmpty);
        expect(world.serverDump, serverBefore);
      },
    );

    testWidgets(
      'OS1: a session that is ready from the phone stays ready while the '
      'server is asked again: the household cipher never goes away '
      '(${network.name})',
      (tester) async {
        final world = await _usedPhone(tester);
        world.goOffline(network);
        final app = await world.restart(
          deviceOffline: network == NoNetwork.flight,
        );
        await world.elapseUntil(
          tester,
          () => app.isReady,
          limit: _allowed(network),
        );
        expect(
          app.isReady,
          isTrue,
          reason: 'ready from the phone first: ${app.sessionHistory}',
        );

        await world.networkReturns(tester);
        await world.elapse(tester, const Duration(minutes: 2));

        expect(app.isReady, isTrue);
        expect(
          app.cipherWentAway,
          isFalse,
          reason: 'lists would go blank or to loading: ${app.sessionHistory}',
        );
        expect(app.sessionHistory, isNot(contains('refreshing')));
        expect(await world.readVorrat(tester, app), contains('Skyr'));
      },
    );
  }
}
