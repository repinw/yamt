import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';

import 'household_places.dart';
import 'offline_start_harness.dart';

// Source: OS1, OS2 and OS6 in lib/features/household/CRITERIA.md, the tables
// of the places: the foods and meals of the Vorrat, the recipes of the
// Kochbuch, the Einkaufsliste, the number at the cart, and the diary's plan of
// "Skyr" without "Fehlt im Vorrat". The other tests of these criteria look at
// the household key session.

const _keyPath = 'households/$home/keys/$me';
const _restorePath = 'households/$home/key_restores/$me';

Future<OfflineStartWorld> _world() async {
  final world = await OfflineStartWorld.create();
  await world.serverProfile();
  await world.serverMember(me);
  await world.serverKey(me);
  await world.serverPlaces();
  return world;
}

/// Every place was open once with a connection; then the app was closed.
Future<OfflineStartWorld> _usedPhone(WidgetTester tester) async {
  final world = await _world();
  final app = await world.open(more: placeOverrides());
  final places = HouseholdPlaces(app);
  await world.elapseUntil(
    tester,
    places.shows,
    limit: const Duration(seconds: 20),
  );
  expect(places.mismatch(), isNull, reason: 'the first run, online');
  return world;
}

/// The profile and the membership are in the cache, the key and the content
/// are not.
Future<OfflineStartWorld> _newPhone() async {
  final world = await _world();
  await world.cachedProfile();
  await world.cachedMember(me);
  return world;
}

void main() {
  for (final network in NoNetwork.values) {
    testWidgets('OS1: every place shows its content without network '
        '(${network.name})', (tester) async {
      final world = await _usedPhone(tester);
      world.goOffline(network);
      final app = await world.restart(
        deviceOffline: network == NoNetwork.flight,
        more: placeOverrides(),
      );
      final places = HouseholdPlaces(app);

      await world.elapseUntil(
        tester,
        places.shows,
        limit: switch (network) {
          NoNetwork.flight => const Duration(seconds: 2),
          NoNetwork.hanging => const Duration(seconds: 11),
        },
      );

      expect(places.mismatch(), isNull);
      expect(world.phone.queuedWrites, isEmpty);
    });
  }

  testWidgets('OS1: a food added without network shows after the restart, '
      'still without network', (tester) async {
    final world = await _usedPhone(tester);
    world.goOffline(NoNetwork.flight);
    final first = await world.restart(
      deviceOffline: true,
      more: placeOverrides(),
    );
    final firstPlaces = HouseholdPlaces(first);
    await world.elapseUntil(
      tester,
      firstPlaces.shows,
      limit: const Duration(seconds: 5),
    );
    // The write waits for the network, so its future does not end here.
    unawaited(
      first.container
          .read(inventoryItemRepositoryProvider)
          .save(brot().copyWith(id: 'quark', name: 'Quark')),
    );
    await world.elapseUntil(
      tester,
      () => firstPlaces.shows(moreFoods: {'Quark': 500}),
      limit: const Duration(seconds: 5),
    );
    expect(firstPlaces.mismatch(moreFoods: {'Quark': 500}), isNull);

    final app = await world.restart(
      deviceOffline: true,
      more: placeOverrides(),
    );
    final places = HouseholdPlaces(app);
    await world.elapse(tester, const Duration(seconds: 2));

    expect(places.mismatch(moreFoods: {'Quark': 500}), isNull);
  });

  for (final (name, offlineFor) in [
    ('during the tries', const Duration(seconds: 10)),
    ('after the tries', const Duration(minutes: 2)),
  ]) {
    for (final showedContent in [false, true]) {
      testWidgets('OS2: the network comes back $name, the places showed '
          '${showedContent ? 'their' : 'no'} content before: all of it and '
          '"Brot" of another member show', (tester) async {
        final world =
            (showedContent ? await _usedPhone(tester) : await _newPhone())
              ..goOffline(NoNetwork.flight);
        final app = await world.restart(
          deviceOffline: true,
          more: placeOverrides(),
        );
        final places = HouseholdPlaces(app);
        await world.elapse(tester, offlineFor);
        expect(places.shows(), showedContent, reason: places.mismatch());
        await world.serverItem(brot()); // Another member, meanwhile.

        await world.networkReturns(tester);
        await world.elapseUntil(
          tester,
          () => places.shows(moreFoods: {'Brot': 500}),
          limit: const Duration(seconds: 30),
        );

        expect(places.mismatch(moreFoods: {'Brot': 500}), isNull);
      });
    }
  }

  testWidgets('OS6: key not in the cache: no content without network, all of '
      'it afterwards, and the key on the server stays', (tester) async {
    final world = await _newPhone();
    final serverKey = await world.serverDoc(_keyPath);
    world.goOffline(NoNetwork.flight);
    final app = await world.open(deviceOffline: true, more: placeOverrides());
    final places = HouseholdPlaces(app);
    await world.elapse(tester, const Duration(minutes: 1));
    expect(places.showNoContent, isTrue, reason: places.mismatch());
    expect(world.phone.queuedWrites, isEmpty);

    await world.networkReturns(tester);
    await world.elapseUntil(
      tester,
      places.shows,
      limit: const Duration(seconds: 30),
    );

    expect(places.mismatch(), isNull);
    expect(await world.serverDoc(_keyPath), serverKey);
    expect(await world.serverDoc(_restorePath), isNull);
  });
}
