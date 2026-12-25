import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/data/'
    'firestore_global_food_serving_suggestion_repository.dart';

// Review 1 of #1062, findings 11 and 13.

/// A Firestore that is offline: a transaction fails with "unavailable", as it
/// does without a connection, and nothing of it is written.
class _OfflineFirestore extends FakeFirebaseFirestore {
  @override
  Future<T> runTransaction<T>(
    TransactionHandler<T> transactionHandler, {
    Duration timeout = const Duration(seconds: 30),
    int maxAttempts = 5,
  }) async {
    throw FirebaseException(
      plugin: 'cloud_firestore',
      code: 'unavailable',
      message: 'Offline',
    );
  }
}

void main() {
  for (final name in ['Omas Teller', '½ Packung']) {
    test(
      '1: I eat "$name" of a shared food: the name stays with my '
      'personal "last eaten", the shared suggestion has no new name',
      () async {
        final firestore = FakeFirebaseFirestore();
        final repository = FirestoreGlobalFoodServingSuggestionRepository(
          firestore: firestore,
          currentUserId: 'user-1',
        );

        await repository.recordSelection(
          foodFingerprint: 'cheese__brand',
          globalFoodItemId: 'off-cheese',
          amount: 250,
          totalAmount: 250,
          unit: ConsumedUnit.grams,
          label: name,
          selectedAt: DateTime.parse('2026-12-24T10:00:00.000Z'),
        );

        final shared = await firestore
            .collection('global_food_item_serving_sizes')
            .get();
        expect(shared.docs, isNotEmpty, reason: 'the amount is still shared');
        for (final doc in shared.docs) {
          expect(
            doc.data()['label'],
            isNull,
            reason: 'no name of mine is shared',
          );
        }
        final mine = await repository.readSuggestions(
          foodFingerprint: 'cheese__brand',
          globalFoodItemId: 'off-cheese',
        );
        expect(mine.personalSuggestion?.label, name);
      },
    );
  }

  test('13: offline, a shared food still remembers what I ate last time '
      '(a plain write, not part of the transaction)', () async {
    final firestore = _OfflineFirestore();
    final repository = FirestoreGlobalFoodServingSuggestionRepository(
      firestore: firestore,
      currentUserId: 'user-1',
    );

    await repository
        .recordSelection(
          foodFingerprint: 'cheese__brand',
          globalFoodItemId: 'off-cheese',
          amount: 35,
          totalAmount: 70,
          unit: ConsumedUnit.grams,
          selectedAt: DateTime.parse('2026-12-24T10:00:00.000Z'),
        )
        .then<void>((_) {}, onError: (_) {});
    await pumpEventQueue();

    final prefs = await firestore
        .collection('users')
        .doc('user-1')
        .collection('global_food_item_serving_prefs')
        .get();
    expect(
      prefs.docs.map((doc) => doc.data()['amount']),
      contains(70),
      reason: 'the personal "last eaten" is written before the transaction',
    );
  });

  test(
    '11: "Schüssel" 250 then "schüssel" 300 leaves one portion, 300',
    () async {
      final firestore = FakeFirebaseFirestore();
      final repository = FirestoreGlobalFoodServingSuggestionRepository(
        firestore: firestore,
        currentUserId: 'user-1',
      );
      final savedAt = DateTime.parse('2026-12-24T10:00:00.000Z');
      for (final (name, amount) in [('Schüssel', 250.0), ('schüssel', 300.0)]) {
        await repository.saveOwnPortion(
          foodFingerprint: 'magerquark__milbona',
          amount: amount,
          unit: ConsumedUnit.grams,
          label: name,
          savedAt: savedAt,
        );
        await pumpEventQueue();
      }

      final read = await repository.readSuggestions(
        foodFingerprint: 'magerquark__milbona',
      );
      expect(read.ownPortions.map((p) => (p.label?.toLowerCase(), p.amount)), [
        ('schüssel', 300.0),
      ]);
    },
  );
}
