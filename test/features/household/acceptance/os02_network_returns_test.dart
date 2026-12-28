import 'package:flutter_test/flutter_test.dart';

import 'offline_start_harness.dart';

// Source: OS2 in lib/features/household/CRITERIA.md. The app is open without
// network and shows no content yet (the phone never loaded this household's
// key). When the network comes back, by itself, without a tap and without a
// restart, the session gets ready and the Vorrat reads its content: the
// session is what the Vorrat, the Kochbuch and the Einkaufsliste wait for.
//
// "Without network" is flight mode here. "The app's tries" are Riverpod's own
// tries (10 tries, about 38 seconds).

/// A phone that shows this household for the first time: its profile and
/// membership are in the cache, the household key is not.
Future<OfflineStartWorld> _newPhone() async {
  final world = await OfflineStartWorld.create();
  await world.serverProfile();
  await world.serverMember(me);
  await world.serverMember(anna);
  await world.serverKey(me);
  await world.serverKey(anna);
  await world.serverSkyr();
  await world.cachedProfile();
  await world.cachedMember(me);
  await world.cachedMember(anna);
  return world;
}

const _byItself = Duration(seconds: 15);

void main() {
  testWidgets(
    'OS2: the network comes back during the tries: the session gets ready by '
    'itself, "Skyr" and the item another member added show',
    (tester) async {
      final world = await _newPhone();
      world.goOffline(NoNetwork.flight);
      final app = await world.open(deviceOffline: true);
      await world.elapse(tester, const Duration(seconds: 10));
      expect(app.isReady, isFalse, reason: 'no network, no key yet');
      await world.serverItem(brot()); // Another member, meanwhile.

      await world.networkReturns(tester);
      final took = await world.elapseUntil(
        tester,
        () => app.isReady,
        limit: _byItself,
      );

      expect(took, isNotNull, reason: 'history ${app.sessionHistory}');
      expect(
        await world.readVorrat(tester, app),
        containsAll(['Skyr', 'Brot']),
      );
    },
  );

  testWidgets(
    'OS2: the network comes back after the tries ended: the session gets '
    'ready by itself, without a tap',
    (tester) async {
      final world = await _newPhone();
      world.goOffline(NoNetwork.flight);
      final app = await world.open(deviceOffline: true);
      await world.elapse(tester, const Duration(minutes: 2));
      expect(app.isReady, isFalse, reason: 'no network, no key yet');
      expect(app.session, 'error', reason: 'the tries ended: error view');
      await world.serverItem(brot());

      await world.networkReturns(tester);
      final took = await world.elapseUntil(
        tester,
        () => app.isReady,
        limit: _byItself,
      );

      expect(took, isNotNull, reason: 'history ${app.sessionHistory}');
      expect(
        await world.readVorrat(tester, app),
        containsAll(['Skyr', 'Brot']),
      );
    },
  );

  testWidgets(
    'OS2: Wi-Fi without internet: the first try after the device reports a '
    'connection fails; a later try, when the server answers, succeeds by '
    'itself',
    (tester) async {
      final world = await _newPhone();
      world.goOffline(NoNetwork.flight);
      final app = await world.open(deviceOffline: true);
      await world.elapse(tester, const Duration(seconds: 10));

      // The device reports Wi-Fi; the server still does not answer.
      world.connectivity.goOnline();
      await world.elapse(tester, const Duration(minutes: 1));
      expect(app.isReady, isFalse, reason: 'the server did not answer');

      // The server answers now; the device reports nothing new.
      await tester.runAsync(world.phone.goOnline);
      final took = await world.elapseUntil(
        tester,
        () => app.isReady,
        limit: const Duration(minutes: 2),
      );

      expect(
        took,
        isNotNull,
        reason: 'no tap, no new report of the device: ${app.sessionHistory}',
      );
      expect(await world.readVorrat(tester, app), contains('Skyr'));
    },
  );
}
