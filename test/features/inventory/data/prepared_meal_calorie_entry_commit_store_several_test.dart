import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cryptography/cryptography.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/core/data/sealed_collection.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/data/calorie_log_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_entry_bundle_component.dart';
import 'package:yamt/features/calories/domain/calorie_entry_delete_result.dart';
import 'package:yamt/features/calories/domain/combined_calorie_entry.dart';
import 'package:yamt/features/inventory/data/'
    'prepared_meal_calorie_entry_commit_store.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_component.dart';

/// One entry that takes portions from several meals (diary RP12) commits and
/// gives back all or nothing.
final DateTime _writtenAt = DateTime.parse('2026-12-24T12:30:00Z');

late PayloadCipher _cipher;
late PayloadCipher _householdCipher;
late SecretKey _householdKey;

PreparedMeal _meal(String id, {num remaining = 4}) => PreparedMeal(
  id: id,
  name: id,
  totalPortions: 4,
  remainingPortions: remaining,
  totalKcal: 400,
  totalProtein: 20,
  totalCarbs: 40,
  totalFat: 10,
  createdAt: DateTime.parse('2026-12-23T12:00:00Z'),
  updatedAt: DateTime.parse('2026-12-23T12:00:00Z'),
  components: const <PreparedMealComponent>[],
);

CalorieEntry _entry(Map<String, int> taken) => buildCombinedCalorieEntry(
  id: 'entry-1',
  userId: 'user-1',
  mealType: MealType.dinner,
  loggedAt: DateTime(2026, 12, 24, 19),
  now: DateTime(2026, 12, 24, 19),
  components: [
    for (final MapEntry(:key, :value) in taken.entries)
      CalorieEntryBundleComponent(
        name: key,
        amountLabel: '$value ×',
        totalKcal: 100.0 * value,
        totalProtein: 5,
        totalCarbs: 10,
        totalFat: 2,
        sourcePreparedMealId: key,
        sourcePortions: value,
      ),
  ],
);

SealedCollection _meals(FirebaseFirestore firestore) => SealedCollection(
  firestore
      .collection('households')
      .doc('household-1')
      .collection('prepared_meals'),
  cipher: _householdCipher,
);

Future<void> _put(FirebaseFirestore firestore, PreparedMeal meal) async {
  final meals = _meals(firestore);
  await meals.reference
      .doc(meal.id)
      .set(await meals.seal(meal.id, meal.toJson()));
}

Future<num> _left(FirebaseFirestore firestore, String id) async {
  final meals = _meals(firestore);
  final stored = await meals.open(await meals.reference.doc(id).get());
  return stored!['remaining_portions'] as num;
}

Future<bool> _hasEntry(FirebaseFirestore firestore) async =>
    (await firestore
            .collection('users')
            .doc('user-1')
            .collection('calorie_entries')
            .doc('entry-1')
            .get())
        .exists;

FirestorePreparedMealCalorieEntryCommitStore _store(
  FirebaseFirestore firestore,
) => FirestorePreparedMealCalorieEntryCommitStore(
  firestore: firestore,
  diary: FirestoreCalorieLogRepository(
    dataCipher: (uid: 'user-1', cipher: _cipher),
    firestore: firestore,
    now: () => _writtenAt,
  ),
  householdCipher: (
    householdId: 'household-1',
    key: _householdKey,
    cipher: _householdCipher,
  ),
  now: () => _writtenAt,
);

void main() {
  setUpAll(() async {
    _cipher = PayloadCipher(await PayloadCipher.newDataKey());
    _householdKey = await PayloadCipher.newDataKey();
    _householdCipher = PayloadCipher(_householdKey);
  });

  test('RP12: two meals commit together with the entry', () async {
    final firestore = FakeFirebaseFirestore();
    await _put(firestore, _meal('nudeln'));
    await _put(firestore, _meal('sosse'));

    final saved = await _store(firestore)
        .commitEntryAndPreparedMeal(entry: _entry({'nudeln': 1, 'sosse': 3}));
    await pumpEventQueue();

    expect(saved, isTrue);
    expect(await _left(firestore, 'nudeln'), 3);
    expect(await _left(firestore, 'sosse'), 1);
    expect(await _hasEntry(firestore), isTrue);
  });

  test('RP12: a meal without enough portions stops all of them', () async {
    final firestore = FakeFirebaseFirestore();
    await _put(firestore, _meal('nudeln'));
    await _put(firestore, _meal('sosse', remaining: 1));

    final saved = await _store(firestore)
        .commitEntryAndPreparedMeal(entry: _entry({'nudeln': 1, 'sosse': 2}));
    await pumpEventQueue();

    expect(saved, isFalse);
    expect(await _left(firestore, 'nudeln'), 4);
    expect(await _left(firestore, 'sosse'), 1);
    expect(await _hasEntry(firestore), isFalse);
  });

  test('RP12: a meal that is gone stops the commit', () async {
    final firestore = FakeFirebaseFirestore();
    await _put(firestore, _meal('nudeln'));

    final saved = await _store(firestore)
        .commitEntryAndPreparedMeal(entry: _entry({'nudeln': 1, 'sosse': 1}));
    await pumpEventQueue();

    expect(saved, isFalse);
    expect(await _left(firestore, 'nudeln'), 4);
    expect(await _hasEntry(firestore), isFalse);
  });

  test('RP12: deleting the entry gives every meal its portions back', () async {
    final firestore = FakeFirebaseFirestore();
    await _put(firestore, _meal('nudeln'));
    await _put(firestore, _meal('sosse'));
    final store = _store(firestore);
    final entry = _entry({'nudeln': 1, 'sosse': 3});
    await store.commitEntryAndPreparedMeal(entry: entry);
    await pumpEventQueue();

    final result = await store.deleteEntryAndRestorePreparedMeal(entry: entry);
    await pumpEventQueue();

    expect(result.restoredToInventory, isTrue);
    expect(await _left(firestore, 'nudeln'), 4);
    expect(await _left(firestore, 'sosse'), 4);
    expect(await _hasEntry(firestore), isFalse);
  });

  test('RP12: a meal that cannot take its portions back stops the delete '
      'of all of them', () async {
    final firestore = FakeFirebaseFirestore();
    await _put(firestore, _meal('nudeln', remaining: 2));
    // Already full: three more would be more than the meal ever had.
    await _put(firestore, _meal('sosse'));
    final store = _store(firestore);

    final result = await store.deleteEntryAndRestorePreparedMeal(
      entry: _entry({'nudeln': 1, 'sosse': 3}),
    );
    await pumpEventQueue();

    expect(result.failureReason, CalorieEntryDeleteFailureReason.restoreFailed);
    expect(await _left(firestore, 'nudeln'), 2);
    expect(await _left(firestore, 'sosse'), 4);
  });

  test('RP12: a meal that is gone takes nothing back, the others do', () async {
    final firestore = FakeFirebaseFirestore();
    await _put(firestore, _meal('nudeln', remaining: 2));

    final result = await _store(firestore).deleteEntryAndRestorePreparedMeal(
      entry: _entry({'nudeln': 1, 'sosse': 1}),
    );
    await pumpEventQueue();

    expect(result.restoredToInventory, isTrue);
    expect(await _left(firestore, 'nudeln'), 3);
  });
}
