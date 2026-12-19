import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:yamt/features/inventory/domain/global_food_item.dart';
import 'package:yamt/features/inventory/domain/global_food_receipt_alias.dart';

/// The collection that holds the shared receipt aliases.
CollectionReference<Map<String, dynamic>> receiptAliases(
  FirebaseFirestore firestore,
) {
  return firestore.collection('global_food_item_receipt_aliases');
}

/// The vote of [userId] for the alias [aliasId].
Future<DocumentSnapshot<Map<String, dynamic>>> receiptAliasVote(
  FirebaseFirestore firestore,
  String userId,
  String aliasId,
) {
  return firestore
      .collection('users')
      .doc(userId)
      .collection('global_food_item_receipt_alias_votes')
      .doc(aliasId)
      .get();
}

/// A shared catalog item that an alias points to.
GlobalFoodItem aliasedItem(String id) {
  return GlobalFoodItem.create(
    id: id,
    name: 'Whole Milk',
    brand: 'Milsani',
    storeName: 'Aldi',
    now: DateTime.parse('2026-03-01T09:00:00Z'),
  );
}

/// An alias of "Aldi" receipts, as a user saves it.
GlobalFoodReceiptAlias milkAlias({
  String receiptName = 'MILCH 3,5%',
  String itemId = 'milk',
  String now = '2026-03-01T10:00:00Z',
}) {
  return GlobalFoodReceiptAlias.tryCreate(
    storeName: 'Aldi',
    receiptName: receiptName,
    globalFoodItem: aliasedItem(itemId),
    now: DateTime.parse(now),
  )!;
}

/// A Firestore document of a saved alias, as older app versions wrote it.
Map<String, dynamic> storedAlias({
  required String id,
  required String receiptName,
  required String normalizedReceiptName,
  required String globalFoodItemId,
  int selectionCount = 1,
}) {
  return <String, dynamic>{
    'id': id,
    'global_food_item_id': globalFoodItemId,
    'store_name': 'Aldi',
    'normalized_store_name': 'aldi',
    'receipt_name': receiptName,
    'normalized_receipt_name': normalizedReceiptName,
    'compact_receipt_name': normalizedReceiptName.replaceAll(' ', ''),
    'receipt_search_tokens': <String>[
      normalizedReceiptName,
      normalizedReceiptName.replaceAll(' ', ''),
      ...normalizedReceiptName.split(' ').where((token) => token.isNotEmpty),
    ],
    'lookup_key': 'aldi|$normalizedReceiptName',
    'selection_count': selectionCount,
    'created_at': '2026-03-01T10:00:00.000Z',
    'updated_at': '2026-03-01T10:00:00.000Z',
    'global_food_item': <String, dynamic>{
      'id': globalFoodItemId,
      'name': 'Whole Milk',
      'food_fingerprint': 'whole_milk__milsani',
      'normalized_name': 'whole milk',
      'search_tokens': const <String>['whole milk', 'whole', 'milk'],
      'status': 'active',
      'created_at': '2026-03-01T09:00:00.000Z',
      'updated_at': '2026-03-01T09:00:00.000Z',
    },
  };
}
