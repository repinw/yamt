import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/application/'
    'inventory_serving_suggestion_service.dart';
import 'package:yamt/features/inventory/data/'
    'firestore_global_food_serving_suggestion_repository.dart';
import 'package:yamt/features/inventory/data/own_serving_portion_repository.dart';
import 'package:yamt/features/inventory/domain/food_fingerprint.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import '../../../helpers/offline_phone_firestore.dart';

// K123 at the repositories: a read of what a phone knows of a food answers
// from the cache at once and lets the server fill the cache in the
// background; a food that this phone never loaded waits for the server only a
// moment (half a second in total for both parts), then counts as a food never
// eaten. Never an error, never a hang.

const _user = 'user-1';
final String _fingerprint = computeFoodFingerprint(name: 'Haferflocken');
final _at = DateTime(2026, 12, 20, 12);

OwnServingPortionRepository _own(OfflinePhoneFirestore phone) =>
    OwnServingPortionRepository(firestore: phone, currentUserId: _user);

FirestoreGlobalFoodServingSuggestionRepository _global(
  OfflinePhoneFirestore phone,
) => FirestoreGlobalFoodServingSuggestionRepository(
  firestore: phone,
  currentUserId: _user,
);

InventoryServingSuggestionService _service(OfflinePhoneFirestore phone) =>
    InventoryServingSuggestionService(_global(phone), _own(phone));

final InventoryItem _item = InventoryItem.create(
  id: 'oats',
  name: 'Haferflocken',
  entryDate: DateTime.utc(2026, 11),
  storeName: 'Aldi',
  quantity: 1,
  foodFingerprint: _fingerprint,
);

Future<void> _save(
  OwnServingPortionRepository repo,
  String label,
  double grams,
) => repo.save(
  foodFingerprint: _fingerprint,
  amount: grams,
  unit: ConsumedUnit.grams,
  label: label,
  savedAt: _at,
);

Future<List<String>> _ownOf(InventoryServingSuggestionService service) async =>
    [
      for (final portion in (await service.readSuggestions(_item)).ownPortions)
        '${portion.label} ${portion.amount.round()}',
    ];

void main() {
  test('a food the phone loaded: the cache answers at once and the server '
      'refreshes it in the background', () async {
    final phone = OfflinePhoneFirestore();
    final mine = _service(phone);
    await _save(_own(phone), 'Schüssel', 250);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await _ownOf(mine); // The first read fills the cache.

    // Another phone adds a portion on the server only.
    final other = OfflinePhoneFirestore(server: phone.server);
    await _save(_own(other), 'Becher', 150);
    // The portion is saved in the background; let it reach the server.
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(await _ownOf(mine), ['Schüssel 250'], reason: 'the cache first');
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(await _ownOf(mine), [
      'Becher 150',
      'Schüssel 250',
    ], reason: 'the background refresh filled the cache');
  });

  test('a food the phone loaded, the server hangs: answered at once from the '
      'cache, no waiting for the half second', () async {
    final phone = OfflinePhoneFirestore();
    final mine = _service(phone);
    await _save(_own(phone), 'Schüssel', 250);
    await _ownOf(mine);

    phone.mode = OfflinePhoneMode.hanging;
    final clock = Stopwatch()..start();
    final portions = await _ownOf(mine);
    clock.stop();

    expect(portions, ['Schüssel 250']);
    expect(clock.elapsedMilliseconds, lessThan(300));
    expect(phone.serverReadsWhileOffline, greaterThan(0), reason: 'refresh');
  });

  test('a food the phone never loaded, the server hangs: after half a '
      'second in total for both parts it counts as a food never eaten, '
      'empty', () async {
    final phone = OfflinePhoneFirestore()..mode = OfflinePhoneMode.hanging;
    final clock = Stopwatch()..start();
    final set = await _service(phone).readSuggestions(_item);
    clock.stop();

    expect(set.ownPortions, isEmpty);
    expect(set.personalSuggestion, isNull);
    expect(clock.elapsedMilliseconds, greaterThanOrEqualTo(450));
    expect(
      clock.elapsedMilliseconds,
      lessThan(900),
      reason: 'half a second for both parts together, not one after the other',
    );
  });

  test('own portions of a food never loaded, the server hangs: empty after '
      'half a second', () async {
    final phone = OfflinePhoneFirestore()..mode = OfflinePhoneMode.hanging;
    final clock = Stopwatch()..start();
    final portions = await _own(phone).read(foodFingerprint: _fingerprint);
    clock.stop();

    expect(portions, isEmpty);
    expect(clock.elapsedMilliseconds, greaterThanOrEqualTo(450));
  });

  test('a food never loaded, the server answers "unavailable": empty at '
      'once, no error', () async {
    final phone = OfflinePhoneFirestore()..mode = OfflinePhoneMode.failing;
    final clock = Stopwatch()..start();
    final set = await _service(phone).readSuggestions(_item);
    clock.stop();

    expect(set.ownPortions, isEmpty);
    expect(clock.elapsedMilliseconds, lessThan(300));
  });

  test('only my own portions are cached, the server hangs: the page starts '
      'at once with them', () async {
    final phone = OfflinePhoneFirestore();
    await _save(_own(phone), 'Schüssel', 250);
    await _own(phone).read(foodFingerprint: _fingerprint);

    phone.mode = OfflinePhoneMode.hanging;
    final clock = Stopwatch()..start();
    final portions = await _ownOf(_service(phone));
    clock.stop();

    expect(portions, ['Schüssel 250']);
    expect(clock.elapsedMilliseconds, lessThan(300));
  });

  test('only what I ate last time is cached, the server hangs: the page '
      'starts at once with it', () async {
    final phone = OfflinePhoneFirestore();
    await _global(phone).recordSelection(
      foodFingerprint: _fingerprint,
      amount: 50,
      totalAmount: 50,
      unit: ConsumedUnit.grams,
      selectedAt: _at,
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await _service(phone).readSuggestions(_item); // Fills the cache.

    phone.mode = OfflinePhoneMode.hanging;
    final clock = Stopwatch()..start();
    final set = await _service(phone).readSuggestions(_item);
    clock.stop();

    expect(set.personalSuggestion?.amount, 50);
    expect(clock.elapsedMilliseconds, lessThan(300));
  });

  test('a cache read of the "last eaten" document that fails with '
      '"permission-denied" is no cache miss to give up on: the server '
      'answers and the food still gets its last amount', () async {
    final server = OfflinePhoneFirestore();
    await _global(server).recordSelection(
      foodFingerprint: _fingerprint,
      amount: 50,
      totalAmount: 50,
      unit: ConsumedUnit.grams,
      selectedAt: _at,
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final phone = OfflinePhoneFirestore(server: server.server)
      ..cacheDocumentErrorCode = 'permission-denied';

    final set = await _service(phone).readSuggestions(_item);

    expect(set.personalSuggestion?.amount, 50);
  });
}
