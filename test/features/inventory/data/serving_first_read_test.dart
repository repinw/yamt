import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/data/'
    'firestore_global_food_serving_suggestion_repository.dart';
import 'package:yamt/features/inventory/domain/food_fingerprint.dart';

import '../../../helpers/offline_phone_firestore.dart';

// K123 at the repository: a read of what a phone knows of a food answers from
// the cache at once and lets the server fill the cache in the background; a
// food that this phone never loaded waits for the server only a moment (half
// a second), then counts as a food never eaten. Never an error, never a hang.

const _user = 'user-1';
final String _fingerprint = computeFoodFingerprint(name: 'Haferflocken');
final _at = DateTime(2026, 12, 20, 12);

FirestoreGlobalFoodServingSuggestionRepository _repo(
  OfflinePhoneFirestore phone,
) => FirestoreGlobalFoodServingSuggestionRepository(
  firestore: phone,
  currentUserId: _user,
);

Future<void> _save(
  FirestoreGlobalFoodServingSuggestionRepository repo,
  String label,
  double grams,
) => repo.saveOwnPortion(
  foodFingerprint: _fingerprint,
  amount: grams,
  unit: ConsumedUnit.grams,
  label: label,
  savedAt: _at,
);

Future<List<String>> _own(
  FirestoreGlobalFoodServingSuggestionRepository repo,
) async => [
  for (final portion in (await repo.readSuggestions(
    foodFingerprint: _fingerprint,
  )).ownPortions)
    '${portion.label} ${portion.amount.round()}',
];

void main() {
  test('a food the phone loaded: the cache answers at once and the server '
      'refreshes it in the background', () async {
    final phone = OfflinePhoneFirestore();
    final mine = _repo(phone);
    await _save(mine, 'Schüssel', 250);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await _own(mine); // The first read fills the cache.

    // Another phone adds a portion on the server only.
    final other = OfflinePhoneFirestore(server: phone.server);
    await _save(_repo(other), 'Becher', 150);
    // The portion is saved in the background; let it reach the server.
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(await _own(mine), ['Schüssel 250'], reason: 'the cache first');
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(await _own(mine), [
      'Becher 150',
      'Schüssel 250',
    ], reason: 'the background refresh filled the cache');
  });

  test('a food the phone loaded, the server hangs: answered at once from the '
      'cache, no waiting for the half second', () async {
    final phone = OfflinePhoneFirestore();
    final mine = _repo(phone);
    await _save(mine, 'Schüssel', 250);
    await _own(mine);

    phone.mode = OfflinePhoneMode.hanging;
    final clock = Stopwatch()..start();
    final portions = await _own(mine);
    clock.stop();

    expect(portions, ['Schüssel 250']);
    expect(clock.elapsedMilliseconds, lessThan(300));
    expect(phone.serverReadsWhileOffline, greaterThan(0), reason: 'refresh');
  });

  test('a food the phone never loaded, the server hangs: after half a '
      'second it counts as a food never eaten, empty', () async {
    final phone = OfflinePhoneFirestore()..mode = OfflinePhoneMode.hanging;
    final clock = Stopwatch()..start();
    final set = await _repo(phone)
        .readSuggestions(foodFingerprint: _fingerprint);
    clock.stop();

    expect(set.ownPortions, isEmpty);
    expect(set.personalSuggestion, isNull);
    expect(clock.elapsedMilliseconds, greaterThanOrEqualTo(450));
    expect(clock.elapsedMilliseconds, lessThan(3000));
  });

  test('own portions of a food never loaded, the server hangs: empty after '
      'half a second', () async {
    final phone = OfflinePhoneFirestore()..mode = OfflinePhoneMode.hanging;
    final clock = Stopwatch()..start();
    final portions = await _repo(phone)
        .readOwnPortions(foodFingerprint: _fingerprint);
    clock.stop();

    expect(portions, isEmpty);
    expect(clock.elapsedMilliseconds, greaterThanOrEqualTo(450));
  });

  test('a food never loaded, the server answers "unavailable": empty at '
      'once, no error', () async {
    final phone = OfflinePhoneFirestore()..mode = OfflinePhoneMode.failing;
    final clock = Stopwatch()..start();
    final set = await _repo(phone)
        .readSuggestions(foodFingerprint: _fingerprint);
    clock.stop();

    expect(set.ownPortions, isEmpty);
    expect(clock.elapsedMilliseconds, lessThan(300));
  });
}
