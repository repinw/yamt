import 'package:flutter_test/flutter_test.dart';

import 'offline_start_harness.dart';

// Source: OS10 in lib/features/household/CRITERIA.md. I confirmed "Löschen
// und neu starten"; the household part of the fresh start has not finished
// (the app was closed before) and there is no network at the next start. The
// household part waits: nothing is wiped, deleted, created, replaced or
// encrypted again, no delete is queued to be sent later, and the decision
// whether other members share the household is not taken from the cache.
// When the network is back, it finishes against the server, by itself.

const _restorePath = 'households/$home/key_restores/$me';

/// A phone whose cache knows only me as a member, with the fresh start of the
/// household part pending.
Future<OfflineStartWorld> _pending({required bool annaShares}) async {
  final world = await OfflineStartWorld.create();
  await world.serverProfile();
  await world.serverMember(me);
  if (annaShares) {
    await world.serverMember(anna);
    await world.serverKey(anna);
  }
  await world.serverKey(me);
  await world.serverSkyr();
  await world.cachedProfile();
  await world.cachedMember(me);
  await world.cacheCopyOfServer('households/$home/inventory_items/skyr');
  await world.freshStartPending();
  return world;
}

void main() {
  for (final network in NoNetwork.values) {
    for (final annaShares in [true, false]) {
      final who = annaShares ? 'other members share' : 'I am alone';
      testWidgets(
        'OS10: fresh start pending, no network ($who): nothing is wiped, '
        'deleted or created, nothing is queued, no list is ready '
        '(${network.name})',
        (tester) async {
          final world = await _pending(annaShares: annaShares);
          final serverBefore = world.serverDump;
          world.goOffline(network);

          final app = await world.open(
            deviceOffline: network == NoNetwork.flight,
          );
          await world.elapse(tester, const Duration(minutes: 1));

          expect(
            world.phone.queuedWrites,
            isEmpty,
            reason: 'no delete is queued to be sent later',
          );
          expect(world.serverDump, serverBefore);
          expect(await world.serverVorratIds(), ['skyr']);
          expect(
            app.sessionHistory,
            isNot(contains('ready')),
            reason:
                'the lists wait, they show no empty state: '
                '${app.sessionHistory}',
          );
        },
      );
    }

    testWidgets(
      'OS10: the network comes back, other members share the household: the '
      'data stays and a restore is requested (${network.name})',
      (tester) async {
        final world = await _pending(annaShares: true);
        world.goOffline(network);
        final app = await world.open(
          deviceOffline: network == NoNetwork.flight,
        );
        await world.elapse(tester, const Duration(minutes: 1));

        await world.networkReturns(tester);
        final took = await world.elapseUntil(
          tester,
          () => app.session == 'restore',
          limit: world.recoveryLimit(network),
        );

        expect(took, isNotNull, reason: 'history ${app.sessionHistory}');
        expect(await world.serverVorratIds(), ['skyr']);
        expect(await world.serverDoc(_restorePath), isNotNull);
      },
    );

    testWidgets(
      'OS10: the network comes back, I am the only member: the household '
      'data is deleted as the dialog said and the Vorrat is empty '
      '(${network.name})',
      (tester) async {
        final world = await _pending(annaShares: false);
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
        expect(await world.serverVorratIds(), isEmpty);
        expect(await world.readVorrat(tester, app), isEmpty);
      },
    );
  }
}
