import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/data/firestore_global_food_receipt_alias_repository.dart';

import 'global_food_receipt_alias_repository_test_support.dart';

FirestoreGlobalFoodReceiptAliasRepository _repository(
  FakeFirebaseFirestore? firestore, {
  String? userId = 'user-1',
}) {
  return FirestoreGlobalFoodReceiptAliasRepository(
    firestore: firestore,
    currentUserId: userId,
  );
}

Future<void> _seed(FakeFirebaseFirestore firestore, Map<String, dynamic> data) {
  return receiptAliases(firestore).doc(data['id'] as String).set(data);
}

void main() {
  // Each stored alias matches exactly one of the three queries.
  final onlyOneQuery = <String, Map<String, dynamic>>{
    'lookup key': <String, dynamic>{
      'normalized_store_name': 'other',
      'compact_receipt_name': 'other',
      'receipt_search_tokens': const <String>[],
    },
    'compact name': <String, dynamic>{
      'lookup_key': 'other|other',
      'receipt_search_tokens': const <String>[],
    },
    'tokens': <String, dynamic>{
      'lookup_key': 'other|other',
      'compact_receipt_name': 'other',
      'receipt_search_tokens': const <String>['milch'],
    },
  };
  for (final entry in onlyOneQuery.entries) {
    test('searchCandidates finds aliases by ${entry.key}', () async {
      final firestore = FakeFirebaseFirestore();
      await _seed(firestore, <String, dynamic>{
        ...storedAlias(
          id: 'alias-1',
          receiptName: 'MILCH 3,5%',
          normalizedReceiptName: 'milch 3 5',
          globalFoodItemId: 'milk',
        ),
        ...entry.value,
      });

      final aliases = await _repository(firestore).searchCandidates(
        normalizedStoreName: 'aldi',
        normalizedReceiptName: 'milch 3 5',
      );

      expect(aliases, hasLength(1));
      expect(aliases.single.receiptName, 'MILCH 3,5%');
    });
  }

  test(
    'searchCandidates finds similar receipt names by token overlap',
    () async {
      final firestore = FakeFirebaseFirestore();
      await _seed(
        firestore,
        storedAlias(
          id: 'alias-1',
          receiptName: 'KAESE SCHEIBEN 150G',
          normalizedReceiptName: 'kaese scheiben 150g',
          globalFoodItemId: 'cheese',
        ),
      );

      final aliases = await _repository(firestore).searchCandidates(
        normalizedStoreName: 'aldi',
        normalizedReceiptName: 'kaese scheiben',
      );

      expect(aliases, hasLength(1));
      expect(aliases.single.globalFoodItemId, 'cheese');
    },
  );

  test('searchCandidates orders aliases by selection count first', () async {
    final firestore = FakeFirebaseFirestore();
    final older = milkAlias(itemId: 'milk-old').copyWith(selectionCount: 2);
    final newer = milkAlias(
      itemId: 'milk-new',
      now: '2026-03-01T11:00:00Z',
    ).copyWith(selectionCount: 7);
    await _seed(firestore, older.toJson());
    await _seed(firestore, newer.toJson());

    final aliases = await _repository(firestore).searchCandidates(
      normalizedStoreName: 'aldi',
      normalizedReceiptName: 'milch 3 5',
    );

    expect(aliases.map((alias) => alias.globalFoodItem.id), <String>[
      'milk-new',
      'milk-old',
    ]);
    expect(aliases.map((alias) => alias.selectionCount), <int>[7, 2]);
  });

  test('searchCandidates ranks more users above more saves', () async {
    final firestore = FakeFirebaseFirestore();
    await _seed(
      firestore,
      milkAlias(itemId: 'milk-busy').copyWith(selectionCount: 9).toJson(),
    );
    await _seed(
      firestore,
      milkAlias(itemId: 'milk-shared')
          .copyWith(selectionCount: 2, uniqueUserCount: 2)
          .toJson(),
    );

    final aliases = await _repository(firestore).searchCandidates(
      normalizedStoreName: 'aldi',
      normalizedReceiptName: 'milch 3 5',
    );

    expect(aliases.map((alias) => alias.globalFoodItem.id), <String>[
      'milk-shared',
      'milk-busy',
    ]);
    expect(aliases.first.uniqueUserCount, 2);
  });

  test(
    'searchCandidates marks aliases the user voted for or created',
    () async {
      final firestore = FakeFirebaseFirestore();
      for (final entry in <String, String>{
        'milk-voted': 'user-2',
        'milk-created': 'user-1',
        'milk-other': 'user-2',
      }.entries) {
        await _seed(firestore, <String, dynamic>{
          ...milkAlias(itemId: entry.key).toJson(),
          'created_by_uid': entry.value,
        });
      }
      // Vote ids are alias document ids.
      final voted = milkAlias(itemId: 'milk-voted');
      await firestore
          .collection('users')
          .doc('user-1')
          .collection('global_food_item_receipt_alias_votes')
          .doc(voted.id)
          .set(<String, dynamic>{
            'alias_id': voted.id,
            'lookup_key': voted.lookupKey,
          });

      final aliases = await _repository(firestore).searchCandidates(
        normalizedStoreName: 'aldi',
        normalizedReceiptName: 'milch 3 5',
      );

      expect(
        <String, bool>{
          for (final alias in aliases)
            alias.globalFoodItemId: alias.isOwnChoice,
        },
        <String, bool>{
          'milk-voted': true,
          'milk-created': true,
          'milk-other': false,
        },
      );
    },
  );

  test('searchCandidates finds nothing without Firestore', () async {
    final aliases = await _repository(null).searchCandidates(
      normalizedStoreName: 'aldi',
      normalizedReceiptName: 'milch 3 5',
    );

    expect(aliases, isEmpty);
  });
}
