import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/data/firestore_global_food_receipt_alias_repository.dart';
import 'package:yamt/features/inventory/domain/global_food_receipt_alias.dart';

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

Future<Map<String, dynamic>> _storedAlias(
  FakeFirebaseFirestore firestore,
  String id,
) async {
  return (await receiptAliases(firestore).doc(id).get()).data()!;
}

void main() {
  test('appendAll adds one save per call and keeps the alias text', () async {
    final firestore = FakeFirebaseFirestore();
    final repository = _repository(firestore);
    final first = milkAlias();
    // Same alias, written differently on the receipt.
    final second = milkAlias(
      receiptName: 'Milch 3,5 %',
      now: '2026-03-01T11:00:00Z',
    );

    await repository.appendAll(<GlobalFoodReceiptAlias>[first]);
    await repository.appendAll(<GlobalFoodReceiptAlias>[second]);

    final data = await _storedAlias(firestore, first.id);
    // Only counters, the product and the time change on a later save.
    expect(second.id, first.id);
    expect(data['receipt_name'], 'MILCH 3,5%');
    expect(data['selection_count'], 2);
    expect(data['unique_user_count'], 1);
    expect(data['created_at'], '2026-03-01T10:00:00.000Z');
    expect(data['updated_at'], '2026-03-01T11:00:00.000Z');
  });

  test('appendAll records the creator and keeps it on updates', () async {
    final firestore = FakeFirebaseFirestore();
    final alias = milkAlias();

    await _repository(
      firestore,
      userId: 'creator',
    ).appendAll(<GlobalFoodReceiptAlias>[alias]);
    await _repository(
      firestore,
      userId: 'other-user',
    ).appendAll(<GlobalFoodReceiptAlias>[alias]);

    final data = await _storedAlias(firestore, alias.id);
    expect(data['created_by_uid'], 'creator');
    expect(data['selection_count'], 2);
  });

  test('appendAll normalizes alias keys before writing', () async {
    final firestore = FakeFirebaseFirestore();
    final alias = GlobalFoodReceiptAlias.tryCreate(
      storeName: ' ALDI Süd ',
      receiptName: 'Waffelhörnchen',
      globalFoodItem: aliasedItem('milk'),
      now: DateTime.parse('2026-03-01T10:00:00Z'),
    )!;

    final saved = await _repository(firestore)
        .appendAll(<GlobalFoodReceiptAlias>[alias]);

    expect(saved, isTrue);
    final documents = (await receiptAliases(firestore).get()).docs;
    final document = documents.single.data();
    expect(document['lookup_key'], 'aldi|waffelhoernchen');
    expect(document['normalized_store_name'], 'aldi');
    expect(document['normalized_receipt_name'], 'waffelhoernchen');
    expect(document['compact_receipt_name'], 'waffelhoernchen');
    expect(
      document['receipt_search_tokens'],
      containsAll(<String>['waffelhoernchen']),
    );
    expect(document['selection_count'], 1);
  });

  group('user votes', () {
    Future<void> saveAs(FakeFirebaseFirestore firestore, String userId) {
      return _repository(
        firestore,
        userId: userId,
      ).appendAll(<GlobalFoodReceiptAlias>[milkAlias()]);
    }

    test('count each user once', () async {
      final firestore = FakeFirebaseFirestore();
      final id = milkAlias().id;

      await saveAs(firestore, 'user-1');
      await saveAs(firestore, 'user-1');
      expect((await _storedAlias(firestore, id))['unique_user_count'], 1);

      await saveAs(firestore, 'user-2');
      final data = await _storedAlias(firestore, id);
      expect(data['unique_user_count'], 2);
      expect(data['selection_count'], 3);

      final vote = await receiptAliasVote(firestore, 'user-2', id);
      expect(vote.data(), <String, dynamic>{
        'alias_id': id,
        'lookup_key': 'aldi|milch 3 5',
        'global_food_item_id': 'milk',
        'created_at': '2026-03-01T10:00:00.000Z',
        'updated_at': '2026-03-01T10:00:00.000Z',
      });
    });

    test('an older alias counts its author as its one user', () async {
      final firestore = FakeFirebaseFirestore();
      final id = milkAlias().id;
      // No `unique_user_count`: aliases from before the votes lack it.
      await receiptAliases(firestore).doc(id).set(<String, dynamic>{
        ...storedAlias(
          id: id,
          receiptName: 'MILCH 3,5%',
          normalizedReceiptName: 'milch 3 5',
          globalFoodItemId: 'milk',
          selectionCount: 5,
        ),
        'created_by_uid': 'author',
      });

      await saveAs(firestore, 'author');
      expect((await _storedAlias(firestore, id))['unique_user_count'], 1);

      await saveAs(firestore, 'user-2');
      final data = await _storedAlias(firestore, id);
      expect(data['unique_user_count'], 2);
      expect(data['selection_count'], 7);
    });

    test('the voting user finds the alias as own choice', () async {
      final firestore = FakeFirebaseFirestore();
      final id = milkAlias().id;
      // Created by someone else: only the vote makes it the user's own.
      await receiptAliases(firestore).doc(id).set(<String, dynamic>{
        ...milkAlias().toJson(),
        'created_by_uid': 'author',
      });
      await saveAs(firestore, 'user-1');

      Future<bool> isOwn(String userId) async {
        final aliases = await _repository(firestore, userId: userId)
            .searchCandidates(
              normalizedStoreName: 'aldi',
              normalizedReceiptName: 'milch 3 5',
            );
        return aliases.single.isOwnChoice;
      }

      expect(await isOwn('user-1'), isTrue);
      expect(await isOwn('user-2'), isFalse);
    });

    test('appendAll fails without a signed-in user', () async {
      final firestore = FakeFirebaseFirestore();

      final saved = await _repository(
        firestore,
        userId: null,
      ).appendAll(<GlobalFoodReceiptAlias>[milkAlias()]);

      expect(saved, isFalse);
    });
  });

  test('appendAll saves nothing without Firestore', () async {
    final repository = _repository(null);

    expect(
      await repository.appendAll(<GlobalFoodReceiptAlias>[milkAlias()]),
      isFalse,
    );
    expect(await repository.appendAll(const <GlobalFoodReceiptAlias>[]), true);
  });
}
