import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/household/application/household_key_session.dart';

import 'offline_start_harness.dart';

// Source: OS7 in lib/features/household/CRITERIA.md. My own restore request
// that only the phone's cache knows decides nothing: without network no key,
// restore request or household data is created, changed or deleted because of
// what the cache says. When the network is back, the server decides.
//
// The phone asked for a restore once (its cache holds the request); the
// server differs:
//
// - b: another member has released the Vorrat for me meanwhile.
// - d: the request is still open, other members share the household, and the
//   cache knows only me as a member.
// - and: the server has no request at all, and it holds my key.

const _keyPath = 'households/$home/keys/$me';
const _restorePath = 'households/$home/key_restores/$me';

Future<OfflineStartWorld> _phone() async {
  final world = await OfflineStartWorld.create();
  await world.serverProfile();
  await world.serverMember(me);
  await world.serverMember(anna);
  await world.serverKey(anna);
  await world.serverSkyr();
  await world.cachedProfile();
  await world.cachedMember(me);
  await world.cachedRestoreRequest();
  await world.cacheCopyOfServer('households/$home/inventory_items/skyr');
  return world;
}

Future<void> _offlineStaysUntouched(
  WidgetTester tester,
  OfflineStartWorld world,
  NoNetwork network,
  OfflineStartApp app,
  String serverBefore,
) async {
  await world.elapse(tester, const Duration(minutes: 1));
  expect(world.phone.queuedWrites, isEmpty, reason: 'nothing is queued');
  expect(world.serverDump, serverBefore);
  expect(await world.serverVorratIds(), ['skyr']);
}

void main() {
  for (final network in NoNetwork.values) {
    testWidgets(
      'OS7 b: the cache holds my request, the server has the release: '
      'offline nothing changes; online I read the Vorrat again after I enter '
      'the code (${network.name})',
      (tester) async {
        final world = await _phone();
        final code = await world.serverRestoreRequest(me, released: true);
        final serverBefore = world.serverDump;
        world.goOffline(network);

        final app = await world.open(
          deviceOffline: network == NoNetwork.flight,
        );
        await _offlineStaysUntouched(tester, world, network, app, serverBefore);
        expect(await world.serverDoc(_keyPath), isNull);

        await world.networkReturns(tester);
        final took = await world.elapseUntil(
          tester,
          () => app.session == 'restore',
          limit: world.recoveryLimit(network),
        );
        expect(took, isNotNull, reason: 'history ${app.sessionHistory}');
        unawaited(
          app.container
              .read(householdKeySessionProvider.notifier)
              .restoreKey(code!),
        );
        await world.elapse(tester, const Duration(seconds: 5));
        expect(app.isReady, isTrue, reason: 'history ${app.sessionHistory}');
        expect(await world.readVorrat(tester, app), ['Skyr']);
      },
    );

    testWidgets(
      'OS7 d: the cache holds my request and knows only me, the server has '
      'other members: offline nothing is wiped or deleted or created; online '
      'the data stays and my request stays (${network.name})',
      (tester) async {
        final world = await _phone();
        await world.serverRestoreRequest(me);
        final serverBefore = world.serverDump;
        world.goOffline(network);

        final app = await world.open(
          deviceOffline: network == NoNetwork.flight,
        );
        await _offlineStaysUntouched(tester, world, network, app, serverBefore);
        expect(app.sessionHistory, isNot(contains('ready')));

        await world.networkReturns(tester);
        final took = await world.elapseUntil(
          tester,
          () => app.session == 'restore',
          limit: world.recoveryLimit(network),
        );

        expect(took, isNotNull, reason: 'history ${app.sessionHistory}');
        expect(await world.serverVorratIds(), ['skyr']);
        expect(await world.serverDoc(_restorePath), isNotNull);
        expect(await world.serverDoc(_keyPath), isNull);
        expect(
          await world.serverDoc('households/$home/members/$anna'),
          containsPair('role', 'member'),
        );
      },
    );

    testWidgets(
      'OS7: the cache holds a request that the server does not have, and '
      'the server holds my key: offline nothing changes; online the server '
      'decides, I am ready with my key and nothing was wiped (${network.name})',
      (tester) async {
        final world = await _phone();
        await world.serverKey(me);
        final keyBefore = await world.serverDoc(_keyPath);
        final serverBefore = world.serverDump;
        world.goOffline(network);

        final app = await world.open(
          deviceOffline: network == NoNetwork.flight,
        );
        await _offlineStaysUntouched(tester, world, network, app, serverBefore);
        expect(await world.serverDoc(_keyPath), keyBefore);

        await world.networkReturns(tester);
        final took = await world.elapseUntil(
          tester,
          () => app.isReady,
          limit: world.recoveryLimit(network),
        );

        expect(took, isNotNull, reason: 'history ${app.sessionHistory}');
        expect(await world.readyKeyBytes(app), await world.householdKeyBytes);
        expect(await world.serverDoc(_keyPath), keyBefore);
        expect(await world.serverVorratIds(), ['skyr']);
        expect(await world.readVorrat(tester, app), ['Skyr']);
      },
    );
  }
}
