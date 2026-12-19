import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/data/firestore_global_food_item_repository.dart';

import 'global_food_item_repository_test_support.dart';

FirestoreGlobalFoodItemRepository _repository(
  FakeFirebaseFirestore? firestore,
) {
  return FirestoreGlobalFoodItemRepository(
    firestore: firestore,
    currentUserId: 'user-1',
  );
}

void main() {
  test(
    'searchCandidates merges exact and token-based matches without duplicates',
    () async {
      final firestore = FakeFirebaseFirestore();
      await globalFoodItems(firestore)
          .doc('milk')
          .set(
            storedItem(
              name: 'Whole Milk',
              normalizedName: 'whole milk',
              searchTokens: const <String>['whole milk', 'whole', 'milk'],
              foodFingerprint: 'milk__acme',
            ),
          );

      final items = await _repository(firestore).searchCandidates(
        normalizedName: 'whole milk',
        foodFingerprint: 'milk__acme',
        searchTokens: const <String>['whole milk', 'milk'],
      );

      expect(items, hasLength(1));
      expect(items.single.id, 'milk');
    },
  );

  test('searchCandidates returns barcode matches without tokens', () async {
    final firestore = FakeFirebaseFirestore();
    await globalFoodItems(firestore)
        .doc('apple')
        .set(
          storedItem(
            id: 'apple',
            name: 'Apple Juice',
            normalizedName: 'apple juice',
            searchTokens: const <String>['apple juice', 'apple', 'juice'],
            extra: <String, dynamic>{'barcode': '4006381333931'},
          ),
        );

    final items = await _repository(firestore)
        .searchCandidates(barcode: '4006381333931');

    expect(items, hasLength(1));
    expect(items.single.id, 'apple');
  });

  test('searchCandidates looks up the barcode without separators', () async {
    final firestore = FakeFirebaseFirestore();
    await globalFoodItems(firestore)
        .doc('milk')
        .set(storedItem(extra: <String, dynamic>{'barcode': '4000417123'}));

    final items = await _repository(firestore)
        .searchCandidates(barcode: ' 4000 4171-23 ');

    expect(items.single.barcode, '4000417123');
  });

  test('searchCandidates returns store matches when available', () async {
    final firestore = FakeFirebaseFirestore();
    await globalFoodItems(firestore)
        .doc('milk')
        .set(
          storedItem(
            name: 'Whole Milk',
            normalizedName: 'whole milk',
            searchTokens: const <String>['whole milk', 'whole', 'milk'],
            extra: <String, dynamic>{
              'store_name': 'Aldi',
              'normalized_store_name': 'aldi',
            },
          ),
        );

    final items = await _repository(firestore)
        .searchCandidates(normalizedStoreName: 'aldi');

    expect(items, hasLength(1));
    expect(items.single.id, 'milk');
    expect(items.single.storeName, 'Aldi');
  });

  test('searchCandidates falls back to the document id', () async {
    final firestore = FakeFirebaseFirestore();
    await globalFoodItems(firestore)
        .doc('doc-a')
        .set(
          storedItem(name: 'Whole Milk', normalizedName: 'whole milk')
            ..remove('id'),
        );

    final items = await _repository(firestore)
        .searchCandidates(normalizedName: 'whole milk');

    expect(items.single.id, 'doc-a');
  });

  test('searchCandidates keeps the author of an item', () async {
    final firestore = FakeFirebaseFirestore();
    await globalFoodItems(firestore)
        .doc('milk')
        .set(storedItem(extra: <String, dynamic>{'created_by_uid': 'author'}));

    final items = await _repository(firestore)
        .searchCandidates(searchTokens: const <String>['milk']);

    expect(items.single.createdByUid, 'author');
  });

  test('searchCandidates normalizes the items it returns', () async {
    final firestore = FakeFirebaseFirestore();
    await globalFoodItems(firestore)
        .doc('milk')
        .set(
          storedItem(
            name: ' Whole Milk ',
            normalizedName: 'whole milk',
            extra: <String, dynamic>{'brand': ' Acme '},
          ),
        );

    final items = await _repository(firestore)
        .searchCandidates(normalizedName: 'whole milk');

    expect(items.single.name, 'Whole Milk');
    expect(items.single.normalizedBrand, 'acme');
    expect(items.single.foodFingerprint, items.single.resolvedFoodFingerprint);
  });

  test('searchCandidates throws when the search fails', () async {
    await expectLater(
      _repository(FailingFirestore()).searchCandidates(
        normalizedName: 'milk',
        searchTokens: const <String>['milk'],
      ),
      throwsA(anything),
    );
  });

  test('searchCandidates finds nothing without a query', () async {
    final firestore = FakeFirebaseFirestore();
    await globalFoodItems(firestore).doc('milk').set(storedItem());

    final items = await _repository(firestore)
        .searchCandidates(normalizedName: '  ');

    expect(items, isEmpty);
  });

  test('searchCandidates finds nothing without Firestore', () async {
    final items = await _repository(null)
        .searchCandidates(normalizedName: 'milk');

    expect(items, isEmpty);
  });
}
