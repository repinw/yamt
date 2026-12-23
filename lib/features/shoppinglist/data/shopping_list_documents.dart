import 'dart:developer' show log;

import 'package:collection/collection.dart';
import 'package:yamt/core/data/firestore_atomic_replace_service.dart';
import 'package:yamt/core/data/sealed_collection.dart';
import 'package:yamt/core/data/sealed_document.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_item_migration.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';

const _logName = 'ShoppingListRepository';

/// The entries of the opened [documents] of one list, the private one when
/// [isPrivate]; a corrupted one is logged and left out.
List<ShoppingListItem> decodeShoppingListDocuments(
  List<OpenedDocument> documents, {
  required bool isPrivate,
}) {
  final items = <ShoppingListItem>[];
  for (final document in documents) {
    try {
      items.add(
        ShoppingListItem.fromJson(
          migrateStoredShoppingListTimes(
            migrateStoredShoppingListItem(document.data),
          ),
          isPrivate: isPrivate,
        ),
      );
    } on Object catch (error, stackTrace) {
      log(
        'Skipping corrupted shopping list item ${document.id}.',
        name: _logName,
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
  return items;
}

/// The stored content [stored] with the image of [link] on it; null when there
/// is nothing to store: it is tied to another Vorrat item or has that image.
Map<String, dynamic>? storedWithStockImage(
  Map<String, dynamic> stored,
  ShoppingStockLink link,
) =>
    stored['inventory_item_id'] != link.itemId ||
        stored['image_url'] == link.imageUrl
    ? null
    : {...stored, 'image_url': link.imageUrl};

/// Replaces all documents of [collection] with [items]; false when it fails.
Future<bool> replaceShoppingListDocuments(
  SealedCollection collection,
  List<ShoppingListItem> items,
) async {
  try {
    await collection.ensureAllSealed();
    final replace = FirestoreAtomicReplaceService(
      firestore: collection.reference.firestore,
      // An icon (#967) and the image of a Vorrat item (K89) are stored in the
      // background, without anyone touching the entry, so neither keeps a
      // removed entry.
      isSameContent: (reference, expected, latest) async {
        Future<Map<String, dynamic>> asLeftByUser(
          Map<String, dynamic> stored,
        ) async =>
            await openDocument(
                stored,
                path: reference.path,
                cipher: collection.cipher,
              )
              ..remove('icon')
              ..remove('image_url');
        return const DeepCollectionEquality().equals(
          await asLeftByUser(expected),
          await asLeftByUser(latest),
        );
      },
    );
    await replace.replaceAll(
      collection: collection.reference,
      documentsById: await collection.sealAll(<String, Map<String, dynamic>>{
        for (final item in items) item.id: item.toJson(),
      }),
    );
    return true;
  } on Object catch (error, stackTrace) {
    log(
      'Failed to replace shopping list items.',
      name: _logName,
      error: error,
      stackTrace: stackTrace,
    );
    return false;
  }
}
