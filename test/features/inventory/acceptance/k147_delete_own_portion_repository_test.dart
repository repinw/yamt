import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/data/'
    'firestore_global_food_serving_suggestion_repository.dart';
import 'package:yamt/features/inventory/domain/food_fingerprint.dart';

import '../../../helpers/offline_phone_firestore.dart';

// Source: K147 in lib/features/inventory/CRITERIA.md (#1062, finding 10): the
// table "no connection", "my other phone", "another member of the household"
// and "I make Schüssel again with + Neue Portion, 300 g". The repository
// seam the tests call: `deleteOwnPortion({foodFingerprint, label})`.
//
// Over `OfflinePhoneFirestore`: a write made offline reaches the phone's
// cache at once and the server when `goOnline()` is called.

const _me = 'user-1';
const _other = 'user-2';
final String _fingerprint = computeFoodFingerprint(name: 'Haferflocken');
final _at = DateTime(2026, 12, 20, 12);

FirestoreGlobalFoodServingSuggestionRepository _repo(
  FirebaseFirestore firestore,
  String user,
) => FirestoreGlobalFoodServingSuggestionRepository(
  firestore: firestore,
  currentUserId: user,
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

Future<List<String>> _names(
  FirestoreGlobalFoodServingSuggestionRepository repo,
) async => [
  for (final portion in await repo.readOwnPortions(
    foodFingerprint: _fingerprint,
  ))
    '${portion.label} ${portion.amount.round()}',
];

Future<void> _later(WidgetTester tester) => tester.runAsync(
  () => Future<void>.delayed(const Duration(milliseconds: 50)),
);

void main() {
  testWidgets('K147: a delete without a connection: the row is gone on the '
      'phone at once; the server gets it when the phone is online again', (
    tester,
  ) async {
    final phone = OfflinePhoneFirestore();
    final mine = _repo(phone, _me);
    await _save(mine, 'Schüssel', 250);
    await _later(tester); // The save goes on in the background.
    expect(await _names(mine), ['Schüssel 250']);

    phone.mode = OfflinePhoneMode.failing;
    unawaited(
      mine.deleteOwnPortion(foodFingerprint: _fingerprint, label: 'Schüssel'),
    );
    await _later(tester);
    expect(await _names(mine), isEmpty, reason: 'gone on the phone at once');
    expect(await _names(_repo(phone.server, _me)), [
      'Schüssel 250',
    ], reason: 'the server does not know yet');

    await tester.runAsync(phone.goOnline);
    expect(
      await _names(_repo(phone.server, _me)),
      isEmpty,
      reason: 'the delete reached the server later',
    );
  });

  testWidgets('K147: I make "Schüssel" again with 300 g after the delete: a '
      'new "Schüssel 300"; the old 250 g does not come back', (tester) async {
    final phone = OfflinePhoneFirestore();
    final mine = _repo(phone, _me);
    await _save(mine, 'Schüssel', 250);
    phone.mode = OfflinePhoneMode.failing;
    unawaited(
      mine.deleteOwnPortion(foodFingerprint: _fingerprint, label: 'Schüssel'),
    );
    await _later(tester);
    unawaited(_save(mine, 'Schüssel', 300));
    await _later(tester);
    expect(await _names(mine), ['Schüssel 300']);

    await tester.runAsync(phone.goOnline);
    expect(await _names(_repo(phone.server, _me)), ['Schüssel 300']);
    expect(await _names(mine), ['Schüssel 300']);
  });

  testWidgets('K147: another member of the household keeps their own '
      '"Schüssel": my delete never touches it', (tester) async {
    final phone = OfflinePhoneFirestore();
    await _save(_repo(phone, _me), 'Schüssel', 250);
    await _save(_repo(phone.server, _other), 'Schüssel', 250);
    await _later(tester);

    await _repo(
      phone,
      _me,
    ).deleteOwnPortion(foodFingerprint: _fingerprint, label: 'Schüssel');
    await _later(tester); // The delete goes on in the background.

    expect(await _names(_repo(phone.server, _me)), isEmpty);
    expect(await _names(_repo(phone.server, _other)), ['Schüssel 250']);
  });

  testWidgets('K147: my other phone: the portion is gone there after it '
      'syncs: the first opening may still show it (cache first), the next '
      'one does not', (tester) async {
    final server = OfflinePhoneFirestore();
    final first = _repo(server, _me);
    await _save(first, 'Schüssel', 250);
    await _later(tester);
    final second = OfflinePhoneFirestore(server: server.server);
    expect(await _names(_repo(second, _me)), ['Schüssel 250']);

    await first.deleteOwnPortion(
      foodFingerprint: _fingerprint,
      label: 'Schüssel',
    );
    await _later(tester);

    // Own portions are read from the cache first and refreshed from the
    // server in the background: this opening may show the portion once more.
    await _names(_repo(second, _me));
    await _later(tester);
    expect(await _names(_repo(second, _me)), isEmpty);
  });
}
