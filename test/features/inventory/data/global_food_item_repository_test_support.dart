import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:yamt/features/inventory/domain/global_food_item.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';

/// The collection that holds the shared catalog items.
CollectionReference<Map<String, dynamic>> globalFoodItems(
  FirebaseFirestore firestore,
) {
  return firestore.collection('global_food_items');
}

/// A catalog item as the repository receives it.
GlobalFoodItem catalogItem({
  String id = 'milk',
  String name = 'Milk',
  String? brand,
  String? barcode,
  String? packageWeight,
  GlobalFoodNutrition? nutrition,
  String updatedAt = '2026-03-01T10:00:00.000Z',
}) {
  return GlobalFoodItem(
    id: id,
    foodFingerprint: '',
    name: name,
    normalizedName: '',
    searchTokens: const <String>[],
    status: GlobalFoodItemStatus.active,
    createdAt: DateTime.parse(updatedAt),
    updatedAt: DateTime.parse(updatedAt),
    brand: brand,
    barcode: barcode,
    packageWeight: packageWeight,
    nutrition: nutrition,
  );
}

/// A Firestore document of a saved item, as older app versions wrote it.
Map<String, dynamic> storedItem({
  String id = 'milk',
  String name = 'Milk',
  String normalizedName = 'milk',
  List<String> searchTokens = const <String>['milk'],
  String foodFingerprint = 'milk__fingerprint',
  Map<String, dynamic> extra = const <String, dynamic>{},
}) {
  return <String, dynamic>{
    'id': id,
    'name': name,
    'food_fingerprint': foodFingerprint,
    'normalized_name': normalizedName,
    'search_tokens': searchTokens,
    'status': 'active',
    'created_at': '2026-03-01T10:00:00.000Z',
    'updated_at': '2026-03-01T10:00:00.000Z',
    ...extra,
  };
}

/// A Firestore whose transactions record how many run at the same time.
class ConcurrencyCountingFirestore extends FakeFirebaseFirestore {
  int _active = 0;

  /// The most transactions that ran at once.
  int maxConcurrentTransactions = 0;

  @override
  Future<T> runTransaction<T>(
    TransactionHandler<T> transactionHandler, {
    Duration timeout = const Duration(seconds: 30),
    int maxAttempts = 5,
  }) async {
    _active++;
    if (_active > maxConcurrentTransactions) {
      maxConcurrentTransactions = _active;
    }
    try {
      await Future<void>.delayed(const Duration(milliseconds: 25));
      return await super.runTransaction(
        transactionHandler,
        timeout: timeout,
        maxAttempts: maxAttempts,
      );
    } finally {
      _active--;
    }
  }
}

/// A Firestore that fails as soon as a collection is read.
class FailingFirestore extends FakeFirebaseFirestore {
  @override
  CollectionReference<Map<String, dynamic>> collection(String path) {
    throw StateError('search failed');
  }
}
