import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/data/firestore_global_food_item_repository.dart';
import 'package:yamt/features/inventory/domain/global_food_item.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';

import 'global_food_item_repository_test_support.dart';

const GlobalFoodNutritionQualityStatus _verified =
    GlobalFoodNutritionQualityStatus.verified;

FirestoreGlobalFoodItemRepository _repository(
  FakeFirebaseFirestore? firestore, {
  String? userId = 'user-1',
}) {
  return FirestoreGlobalFoodItemRepository(
    firestore: firestore,
    currentUserId: userId,
  );
}

Future<Map<String, dynamic>> _stored(FakeFirebaseFirestore firestore) async {
  return (await globalFoodItems(firestore).doc('milk').get()).data()!;
}

void main() {
  test('appendAll records the creator only on new items', () async {
    final firestore = FakeFirebaseFirestore();
    final item = catalogItem();

    await _repository(
      firestore,
      userId: 'creator',
    ).appendAll(<GlobalFoodItem>[item]);
    await _repository(
      firestore,
      userId: 'other-user',
    ).appendAll(<GlobalFoodItem>[item.copyWith(brand: 'Acme')]);

    final data = await _stored(firestore);
    expect(data['created_by_uid'], 'creator');
    expect(data['brand'], 'Acme');
  });

  test('appendAll fills missing fields without overwriting', () async {
    final firestore = FakeFirebaseFirestore();
    await globalFoodItems(firestore)
        .doc('milk')
        .set(storedItem(foodFingerprint: 'milk__old_brand'));

    await _repository(firestore).appendAll(<GlobalFoodItem>[
      catalogItem(brand: 'New Brand', updatedAt: '2026-04-13T10:00:00.000Z'),
    ]);

    final data = await _stored(firestore);
    expect(data['brand'], 'New Brand');
    expect(data['normalized_brand'], 'new brand');
    expect(data['food_fingerprint'], 'milk__old_brand');
    expect(data['search_tokens'], const <String>['milk']);
    expect(data['created_at'], '2026-03-01T10:00:00.000Z');
    expect(data['updated_at'], '2026-04-13T10:00:00.000Z');
  });

  test('appendAll keeps sparse existing docs sparse', () async {
    final firestore = FakeFirebaseFirestore();
    await globalFoodItems(firestore).doc('milk').set(storedItem());

    await _repository(firestore).appendAll(<GlobalFoodItem>[
      catalogItem(
        brand: 'Acme',
        barcode: '4006381333931',
        packageWeight: '500 g',
        nutrition: const GlobalFoodNutrition(
          qualityStatus: _verified,
          per100Kcal: 100,
        ),
        updatedAt: '2026-04-13T10:00:00.000Z',
      ),
    ]);

    final data = await _stored(firestore);
    final nutrition = Map<String, dynamic>.from(
      data['nutrition']! as Map<String, dynamic>,
    );
    expect(data['brand'], 'Acme');
    expect(data['normalized_brand'], 'acme');
    expect(data['barcode'], '4006381333931');
    expect(data['package_weight'], '500 g');
    expect(data, isNot(contains('category')));
    expect(data, isNot(contains('merged_into_id')));
    expect(data, isNot(contains('store_name')));
    expect(data, isNot(contains('image_url')));
    expect(nutrition['quality_status'], 'verified');
    expect(nutrition['per_100_kcal'], 100.0);
    expect(nutrition, isNot(contains('per_100_protein')));
  });

  test('appendAll keeps existing values when the patch has none', () async {
    final firestore = FakeFirebaseFirestore();
    await globalFoodItems(firestore)
        .doc('milk')
        .set(
          storedItem(
            extra: <String, dynamic>{
              'brand': 'Old Brand',
              'normalized_brand': 'old brand',
            },
          ),
        );

    await _repository(firestore).appendAll(<GlobalFoodItem>[
      catalogItem(updatedAt: '2026-04-13T10:00:00.000Z'),
    ]);

    final data = await _stored(firestore);
    expect(data['brand'], 'Old Brand');
    expect(data['normalized_brand'], 'old brand');
    expect(data['updated_at'], '2026-04-13T10:00:00.000Z');
  });

  test('appendAll initializes nutrition when the document has none', () async {
    final firestore = FakeFirebaseFirestore();
    await globalFoodItems(firestore).doc('milk').set(storedItem());

    await _repository(firestore).appendAll(<GlobalFoodItem>[
      catalogItem(
        nutrition: const GlobalFoodNutrition(
          qualityStatus: _verified,
          per100Kcal: 100,
          per100Protein: 10,
        ),
        updatedAt: '2026-04-13T10:00:00.000Z',
      ),
    ]);

    final data = await _stored(firestore);
    expect(data['nutrition'], <String, dynamic>{
      'quality_status': 'verified',
      'per_100_kcal': 100.0,
      'per_100_protein': 10.0,
    });
  });

  test('appendAll keeps existing nutrition when the patch has none', () async {
    final firestore = FakeFirebaseFirestore();
    await globalFoodItems(firestore)
        .doc('milk')
        .set(
          storedItem(
            extra: <String, dynamic>{
              'nutrition': <String, dynamic>{
                'quality_status': 'verified',
                'per_100_kcal': 100.0,
                'per_100_protein': 10.0,
              },
            },
          ),
        );

    await _repository(firestore).appendAll(<GlobalFoodItem>[
      catalogItem(brand: 'Acme', updatedAt: '2026-04-13T10:00:00.000Z'),
    ]);

    final data = await _stored(firestore);
    expect(data['brand'], 'Acme');
    expect(data['nutrition'], <String, dynamic>{
      'quality_status': 'verified',
      'per_100_kcal': 100.0,
      'per_100_protein': 10.0,
    });
  });

  test('appendAll does not overwrite existing global food items', () async {
    final firestore = FakeFirebaseFirestore();
    await globalFoodItems(firestore)
        .doc('milk')
        .set(
          storedItem(
            name: 'Existing Milk',
            normalizedName: 'existing milk',
            searchTokens: const <String>['existing', 'milk'],
            extra: <String, dynamic>{'barcode': '999'},
          ),
        );

    final saved = await _repository(firestore).appendAll(<GlobalFoodItem>[
      catalogItem(name: ' Whole Milk ', barcode: ' 123456 '),
    ]);
    final items = await _repository(firestore)
        .searchCandidates(normalizedName: 'existing milk');

    expect(saved, isTrue);
    expect(items, hasLength(1));
    expect(items.single.name, 'Existing Milk');
    expect(items.single.barcode, '999');
  });

  test('appendAll normalizes the items it saves', () async {
    final firestore = FakeFirebaseFirestore();

    final saved = await _repository(firestore).appendAll(<GlobalFoodItem>[
      catalogItem(
        name: ' Whole Milk ',
        brand: ' Acme ',
        barcode: ' 4000 4171-23 ',
      ).copyWith(storeName: ' ALDI Süd ', category: ' Dairy '),
    ]);
    final data = await _stored(firestore);

    expect(saved, isTrue);
    expect(data['name'], 'Whole Milk');
    expect(data['normalized_name'], 'whole milk');
    expect(data['brand'], 'Acme');
    expect(data['normalized_brand'], 'acme');
    expect(data['store_name'], 'Aldi');
    expect(data['normalized_store_name'], 'aldi');
    expect(data['category'], 'Dairy');
    expect(data['barcode'], '4000417123');
    expect(data['search_tokens'], containsAll(<String>['whole', 'milk']));
    expect(data['food_fingerprint'], isNotEmpty);
  });

  test('appendAll serializes concurrent writes', () async {
    final firestore = ConcurrencyCountingFirestore();
    final repository = _repository(firestore);

    final result = await Future.wait<bool>(<Future<bool>>[
      repository.appendAll(<GlobalFoodItem>[catalogItem(id: 'a')]),
      repository.appendAll(<GlobalFoodItem>[catalogItem(id: 'b')]),
    ]);

    expect(result, everyElement(isTrue));
    expect(firestore.maxConcurrentTransactions, 1);
    expect((await globalFoodItems(firestore).get()).docs, hasLength(2));
  });

  test('appendAll saves nothing without Firestore', () async {
    final repository = _repository(null);

    expect(await repository.appendAll(<GlobalFoodItem>[catalogItem()]), false);
    expect(await repository.appendAll(const <GlobalFoodItem>[]), isTrue);
  });
}
