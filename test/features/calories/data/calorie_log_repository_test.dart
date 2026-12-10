import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/auth/data/user_data_key_session.dart';
import 'package:yamt/features/calories/data/calorie_log_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';

late UserDataCipher signedIn;

CalorieEntry _entry(
  String id, {
  required DateTime loggedAt,
  String name = 'Yogurt',
  String? imageUrl,
}) {
  return CalorieEntry.create(
    id: id,
    userId: 'user-1',
    name: name,
    imageUrl: imageUrl,
    mealType: MealType.breakfast,
    consumedAmount: 200,
    consumedUnit: ConsumedUnit.grams,
    per100Kcal: 80,
    per100Protein: 5,
    per100Carbs: 12,
    per100Fat: 1,
    loggedAt: loggedAt,
    createdAt: loggedAt,
    updatedAt: loggedAt,
  );
}

void main() {
  setUpAll(() async {
    signedIn = (
      uid: 'user-1',
      cipher: PayloadCipher(await PayloadCipher.newDataKey()),
    );
  });

  test('stored entries are encrypted', () async {
    final firestore = FakeFirebaseFirestore();
    final repository = FirestoreCalorieLogRepository(
      dataCipher: signedIn,
      firestore: firestore,
    );

    await repository.saveEntry(_entry('a', loggedAt: DateTime(2026, 2, 25, 8)));
    await pumpEventQueue();

    final stored = (await firestore.doc('users/user-1/calorie_entries/a').get())
        .data()!;
    expect(stored.keys, unorderedEquals(<String>['payload', 'logged_at']));
    expect(stored['payload'], isNot(contains('Yogurt')));
  });

  test('watchEntriesForDay only returns entries from selected day', () async {
    final firestore = FakeFirebaseFirestore();
    final repository = FirestoreCalorieLogRepository(
      dataCipher: signedIn,
      firestore: firestore,
    );

    await repository.saveEntry(_entry('a', loggedAt: DateTime(2026, 2, 25, 8)));
    await repository.saveEntry(_entry('b', loggedAt: DateTime(2026, 2, 26, 8)));

    final entries = await repository
        .watchEntriesForDay(DateTime(2026, 2, 25))
        .first;

    expect(entries, hasLength(1));
    expect(entries.single.id, 'a');
  });

  test('stage and stageDelete add to the batch of another writer and keep '
      'the cache in step', () async {
    final firestore = FakeFirebaseFirestore();
    final repository = FirestoreCalorieLogRepository(
      dataCipher: signedIn,
      firestore: firestore,
      now: () => DateTime(2026, 2, 25, 12),
    );
    final save = firestore.batch();

    final stored = await repository.stage(
      save,
      _entry('a', loggedAt: DateTime(2026, 2, 25, 8)),
    );
    await save.commit();

    expect(stored.updatedAt, DateTime(2026, 2, 25, 12));
    expect(repository.cachedById('a')?.updatedAt, stored.updatedAt);
    expect((await repository.getById('a'))?.toJson(), stored.toJson());

    final delete = firestore.batch();
    repository.stageDelete(delete, 'a');
    await delete.commit();

    expect(repository.cachedById('a'), isNull);
    expect(
      (await firestore.doc('users/user-1/calorie_entries/a').get()).exists,
      isFalse,
    );
  });

  test('deleteEntry forgets the entry at once and deletes it in the '
      'background', () async {
    final firestore = FakeFirebaseFirestore();
    final repository = FirestoreCalorieLogRepository(
      dataCipher: signedIn,
      firestore: firestore,
    );
    await repository.saveEntry(_entry('a', loggedAt: DateTime(2026, 2, 25, 8)));
    await pumpEventQueue();

    expect(await repository.deleteEntry('a'), isTrue);
    expect(repository.cachedById('a'), isNull);
    await pumpEventQueue();

    expect(
      (await firestore.doc('users/user-1/calorie_entries/a').get()).exists,
      isFalse,
    );
  });

  test('save getById and delete operate on one document per entry', () async {
    final firestore = FakeFirebaseFirestore();
    final repository = FirestoreCalorieLogRepository(
      dataCipher: signedIn,
      firestore: firestore,
    );

    final entry = _entry('entry-1', loggedAt: DateTime(2026, 2, 25, 9));
    await repository.saveEntry(entry);
    final loaded = await repository.getById(entry.id);
    final deleted = await repository.deleteEntry(entry.id);
    final afterDelete = await repository.getById(entry.id);

    expect(loaded?.id, entry.id);
    expect(deleted, isTrue);
    expect(afterDelete, isNull);
  });

  test('saveEntry normalizes imageUrl when loading entry back', () async {
    final firestore = FakeFirebaseFirestore();
    final repository = FirestoreCalorieLogRepository(
      dataCipher: signedIn,
      firestore: firestore,
    );

    final entry = _entry(
      'entry-image',
      loggedAt: DateTime(2026, 2, 25, 9),
      imageUrl: '/images/products/400/638/133/3931/front_de.3.400.jpg',
    );

    await repository.saveEntry(entry);
    final loaded = await repository.getById(entry.id);

    expect(
      loaded?.imageUrl,
      'https://world.openfoodfacts.org'
      '/images/products/400/638/133/3931/front_de.3.400.jpg',
    );
  });

  test('returns safe defaults when no user is signed in', () async {
    final firestore = FakeFirebaseFirestore();
    final repository = FirestoreCalorieLogRepository(
      dataCipher: null,
      firestore: firestore,
    );

    final watched = await repository
        .watchEntriesForDay(DateTime(2026, 2, 25))
        .first;
    final read = await repository.readEntriesForDay(DateTime(2026, 2, 25));

    expect(watched, isEmpty);
    expect(read, isEmpty);
    await expectLater(
      repository.saveEntry(
        _entry('entry-1', loggedAt: DateTime(2026, 2, 25, 9)),
      ),
      throwsStateError,
    );
  });

  test('getById returns null for a missing document', () async {
    final repository = FirestoreCalorieLogRepository(
      dataCipher: signedIn,
      firestore: FakeFirebaseFirestore(),
    );

    expect(await repository.getById('missing'), isNull);
  });

  test('getById throws when the stored payload cannot be read', () async {
    final firestore = FakeFirebaseFirestore();
    await firestore.doc('users/user-1/calorie_entries/broken').set({
      'payload': 'not a valid payload',
      'logged_at': Timestamp.fromDate(DateTime(2026, 2, 25, 9)),
    });
    final repository = FirestoreCalorieLogRepository(
      dataCipher: signedIn,
      firestore: firestore,
    );

    await expectLater(repository.getById('broken'), throwsA(anything));
  });

  test('readEntriesForDay keeps ordering by logged_at', () async {
    final firestore = FakeFirebaseFirestore();
    final repository = FirestoreCalorieLogRepository(
      dataCipher: signedIn,
      firestore: firestore,
    );

    await repository.saveEntry(
      _entry('later', loggedAt: DateTime(2026, 2, 25, 12)),
    );
    await repository.saveEntry(
      _entry('earlier', loggedAt: DateTime(2026, 2, 25, 7)),
    );

    final entries = await repository.readEntriesForDay(DateTime(2026, 2, 25));

    expect(entries.map((entry) => entry.id), <String>['earlier', 'later']);
  });

  test('readEntriesInRange returns ordered entries within bounds', () async {
    final firestore = FakeFirebaseFirestore();
    final repository = FirestoreCalorieLogRepository(
      dataCipher: signedIn,
      firestore: firestore,
    );

    await repository.saveEntry(
      _entry('outside-before', loggedAt: DateTime(2026, 2, 24, 23, 59)),
    );
    await repository.saveEntry(
      _entry('in-range-late', loggedAt: DateTime(2026, 2, 25, 18)),
    );
    await repository.saveEntry(
      _entry('in-range-early', loggedAt: DateTime(2026, 2, 25, 7)),
    );
    await repository.saveEntry(
      _entry('outside-after', loggedAt: DateTime(2026, 2, 27)),
    );

    final entries = await repository.readEntriesInRange(
      startInclusive: DateTime(2026, 2, 25),
      endExclusive: DateTime(2026, 2, 27),
    );

    expect(entries.map((entry) => entry.id), <String>[
      'in-range-early',
      'in-range-late',
    ]);
  });

  test('readFirstEntryDate returns earliest logged_at value', () async {
    final firestore = FakeFirebaseFirestore();
    final repository = FirestoreCalorieLogRepository(
      dataCipher: signedIn,
      firestore: firestore,
    );

    await repository.saveEntry(
      _entry('later', loggedAt: DateTime(2026, 2, 26, 12)),
    );
    await repository.saveEntry(
      _entry('earliest', loggedAt: DateTime(2026, 2, 25, 6)),
    );

    final firstEntryDate = await repository.readFirstEntryDate();

    expect(firstEntryDate, DateTime(2026, 2, 25, 6));
  });

  test('watchEntriesFrom returns every entry from the start on and follows '
      'changes', () async {
    final firestore = FakeFirebaseFirestore();
    final repository = FirestoreCalorieLogRepository(
      dataCipher: signedIn,
      firestore: firestore,
    );
    await repository.saveEntry(_entry('old', loggedAt: DateTime(2026, 2, 20)));
    await repository.saveEntry(_entry('b', loggedAt: DateTime(2026, 3, 2, 9)));
    await repository.saveEntry(_entry('a', loggedAt: DateTime(2026, 2, 25, 8)));

    final emitted = <List<CalorieEntry>>[];
    final subscription = repository
        .watchEntriesFrom(DateTime(2026, 2, 25))
        .listen(emitted.add);
    addTearDown(() {
      unawaited(subscription.cancel());
    });
    await _until(() => emitted.isNotEmpty);

    expect(emitted.last.map((entry) => entry.id), ['a', 'b']);

    await repository.saveEntry(_entry('c', loggedAt: DateTime(2026, 4, 1, 7)));
    await _until(() => emitted.last.length == 3);

    expect(emitted.last.map((entry) => entry.id), ['a', 'b', 'c']);

    await repository.saveEntry(
      _entry('b', loggedAt: DateTime(2026, 3, 2, 9), name: 'Quark'),
    );
    await repository.deleteEntry('a');
    await _until(() => emitted.last.length == 2);

    expect(emitted.last.map((entry) => entry.id), ['b', 'c']);
    expect(emitted.last.first.name, 'Quark');
  });

  test('watchEntriesFrom is empty when no user is signed in', () async {
    final repository = FirestoreCalorieLogRepository(
      dataCipher: null,
      firestore: FakeFirebaseFirestore(),
    );

    expect(
      await repository.watchEntriesFrom(DateTime(2026, 2, 25)).first,
      isEmpty,
    );
  });

  test('watchEntriesForDay streams realtime updates', () async {
    final firestore = FakeFirebaseFirestore();
    final repository = FirestoreCalorieLogRepository(
      dataCipher: signedIn,
      firestore: firestore,
    );

    final emitted = <List<CalorieEntry>>[];
    final subscription = repository
        .watchEntriesForDay(DateTime(2026, 2, 25))
        .listen(emitted.add);
    addTearDown(() {
      unawaited(subscription.cancel());
    });

    await repository.saveEntry(
      _entry('entry-1', loggedAt: DateTime(2026, 2, 25, 10)),
    );
    await Future<void>.delayed(const Duration(milliseconds: 1));

    expect(emitted, isNotEmpty);
    expect(emitted.last.map((entry) => entry.id), contains('entry-1'));
  });

  test('readEntriesInRange and readFirstEntryDate return safe defaults '
      'when no user is signed in', () async {
    final firestore = FakeFirebaseFirestore();
    final repository = FirestoreCalorieLogRepository(
      dataCipher: null,
      firestore: firestore,
    );

    final entries = await repository.readEntriesInRange(
      startInclusive: DateTime(2026, 2, 25),
      endExclusive: DateTime(2026, 2, 26),
    );
    final firstEntryDate = await repository.readFirstEntryDate();

    expect(entries, isEmpty);
    expect(firstEntryDate, isNull);
  });

  test(
    'readFirstEntryDate throws when a read fails, never answers null',
    () async {
      final firestore = FakeFirebaseFirestore();
      final repository = FirestoreCalorieLogRepository(
        dataCipher: signedIn,
        firestore: firestore,
      );
      await repository.saveEntry(
        _entry('a', loggedAt: DateTime(2026, 2, 25, 8)),
      );
      await pumpEventQueue();
      await firestore.doc('users/user-1/calorie_entries/a').update({
        'logged_at': 'not a timestamp',
      });

      await expectLater(repository.readFirstEntryDate(), throwsA(anything));
    },
  );

  test('cachedById returns entries the repository saved or watched', () async {
    final firestore = FakeFirebaseFirestore();
    final writer = FirestoreCalorieLogRepository(
      dataCipher: signedIn,
      firestore: firestore,
    );
    final reader = FirestoreCalorieLogRepository(
      dataCipher: signedIn,
      firestore: firestore,
    );
    final entry = _entry('entry-1', loggedAt: DateTime(2026, 2, 25, 9));

    await writer.saveEntry(entry);
    expect(writer.cachedById('entry-1')?.id, 'entry-1');
    expect(reader.cachedById('entry-1'), isNull);

    await reader.watchEntriesForDay(DateTime(2026, 2, 25)).first;
    expect(reader.cachedById('entry-1')?.name, 'Yogurt');

    await writer.deleteEntry('entry-1');
    expect(writer.cachedById('entry-1'), isNull);
  });
}

/// Waits until [done] holds; decryption runs outside the microtask queue.
Future<void> _until(bool Function() done) async {
  for (var attempt = 0; attempt < 200 && !done(); attempt++) {
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}
