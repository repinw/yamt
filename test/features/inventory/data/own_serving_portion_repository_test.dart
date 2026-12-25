import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/data/'
    'firestore_global_food_serving_suggestion_repository.dart';
import 'package:yamt/features/inventory/data/own_serving_portion_repository.dart';

const _globalCollection = 'global_food_item_serving_sizes';
const _usersCollection = 'users';
const _prefsCollection = 'global_food_item_serving_prefs';
const _votesCollection = 'global_food_item_serving_votes';

void main() {
  OwnServingPortionRepository repositoryFor(
    FakeFirebaseFirestore firestore, {
    String? user = 'user-1',
  }) => OwnServingPortionRepository(firestore: firestore, currentUserId: user);

  final savedAt = DateTime.parse('2026-12-24T10:00:00.000Z');

  Future<void> save(
    OwnServingPortionRepository repository,
    String label,
    double amount, {
    String fingerprint = 'magerquark__milbona',
  }) async {
    await repository.save(
      foodFingerprint: fingerprint,
      amount: amount,
      unit: ConsumedUnit.grams,
      label: label,
      savedAt: savedAt,
    );
    // The page does not wait for the server, so the write lands later.
    await pumpEventQueue();
  }

  group('the portions I named', () {
    test('saving one name twice leaves one portion, the later amount, and '
        'writes nothing shared', () async {
      final firestore = FakeFirebaseFirestore();
      final repository = repositoryFor(firestore);

      await save(repository, 'Schüssel', 250);
      await save(repository, 'Schüssel', 300);

      final read = await repository.read(
        foodFingerprint: 'magerquark__milbona',
      );
      expect(read, hasLength(1));
      expect(read.single.label, 'Schüssel');
      expect(read.single.amount, 300);
      final mine = await firestore
          .collection(_usersCollection)
          .doc('user-1')
          .collection(_prefsCollection)
          .get();
      expect(mine.docs, hasLength(1), reason: 'one document, not two');
      expect(
        (await firestore.collection(_globalCollection).get()).docs,
        isEmpty,
        reason: 'nothing shared',
      );
      expect(
        (await firestore
                .collection(_usersCollection)
                .doc('user-1')
                .collection(_votesCollection)
                .get())
            .docs,
        isEmpty,
        reason: 'no vote',
      );
    });

    test('they are read back per food, the smallest first, apart from the '
        'last eaten amount', () async {
      final firestore = FakeFirebaseFirestore();
      final repository = repositoryFor(firestore);
      final global = FirestoreGlobalFoodServingSuggestionRepository(
        firestore: firestore,
        currentUserId: 'user-1',
      );
      await save(repository, 'Schüssel', 250);
      await save(repository, 'Löffel', 15);
      await save(repository, 'Becher', 200, fingerprint: 'skyr__milbona');
      await global.recordSelection(
        foodFingerprint: 'magerquark__milbona',
        amount: 250,
        totalAmount: 500,
        unit: ConsumedUnit.grams,
        label: 'Schüssel',
        selectedAt: savedAt,
      );

      final read = await repository.read(
        foodFingerprint: 'magerquark__milbona',
      );
      expect(read.map((p) => (p.label, p.amount)), [
        ('Löffel', 15),
        ('Schüssel', 250),
      ]);
      final set = await global.readSuggestions(
        foodFingerprint: 'magerquark__milbona',
      );
      expect(set.personalSuggestion?.amount, 500);
      expect(set.personalSuggestion?.label, 'Schüssel');
      final other = await repository.read(foodFingerprint: 'skyr__milbona');
      expect(other.map((p) => p.label), ['Becher']);
      expect(
        (await global.readSuggestions(
          foodFingerprint: 'skyr__milbona',
        )).personalSuggestion,
        isNull,
      );
    });

    test('only I see them: another user reads none', () async {
      final firestore = FakeFirebaseFirestore();
      await save(repositoryFor(firestore), 'Schüssel', 250);
      final read = await repositoryFor(
        firestore,
        user: 'user-2',
      ).read(foodFingerprint: 'magerquark__milbona');
      expect(read, isEmpty);
    });

    test(
      'names with a slash and an umlaut are kept apart and come back',
      () async {
        final firestore = FakeFirebaseFirestore();
        final repository = repositoryFor(firestore);
        for (final (name, amount) in [
          ('Ø 1/2 Scheibe', 20.0),
          ('Ø 1', 40.0),
          ('Löffel / Äpfel', 12.0),
        ]) {
          await save(repository, name, amount);
        }

        final read = await repository.read(
          foodFingerprint: 'magerquark__milbona',
        );
        expect(read.map((p) => (p.label, p.amount)), [
          ('Löffel / Äpfel', 12),
          ('Ø 1/2 Scheibe', 20),
          ('Ø 1', 40),
        ]);
      },
    );

    test('signed out, saving throws and writes nothing', () async {
      final firestore = FakeFirebaseFirestore();
      await expectLater(
        save(repositoryFor(firestore, user: null), 'Schüssel', 250),
        throwsA(anything),
      );
      expect(
        (await firestore.collection(_usersCollection).get()).docs,
        isEmpty,
      );
    });
  });

  test('review 1, 11: "Schüssel" 250 then "schüssel" 300 leaves one portion, '
      '300', () async {
    final repository = repositoryFor(FakeFirebaseFirestore());
    for (final (name, amount) in [('Schüssel', 250.0), ('schüssel', 300.0)]) {
      await save(repository, name, amount);
    }

    final read = await repository.read(foodFingerprint: 'magerquark__milbona');
    expect(read.map((p) => (p.label?.toLowerCase(), p.amount)), [
      ('schüssel', 300.0),
    ]);
  });
}
