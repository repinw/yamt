import 'dart:async';
import 'dart:developer' show log;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:collection/collection.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/data/sealed_collection.dart';
import 'package:yamt/core/domain/known_item_icons.dart';
import 'package:yamt/core/provider/firebase_firestore_provider.dart';
import 'package:yamt/core/utils/combine_latest_pair.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/auth/data/user_data_key_session.dart';
import 'package:yamt/features/household/application/household_key_session.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_documents.dart';
import 'package:yamt/features/shoppinglist/data/shopping_private_list_state.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';

part 'shopping_list_repository.g.dart';

const _logName = 'ShoppingListRepository';
const _householdsCollection = 'households';
const _usersCollection = 'users';
const _shoppingListCollection = 'shopping_list_items';

/// The shopping list repository of the current household and user.
@riverpod
ShoppingListRepository shoppingListRepository(Ref ref) {
  ref.watch(authStateChangesProvider);
  return ShoppingListRepository(
    firestore: ref.watch(firebaseFirestoreProvider),
    householdCipher: ref.watch(householdCipherProvider),
    userCipher: ref.watch(userDataCipherProvider),
  );
}

/// Stores the shopping list items of a household, encrypted with its key,
/// and the private items of the user, encrypted with the user's key. Callers
/// see one list; [ShoppingListItem.isPrivate] tells the two apart.
///
/// Firestore and the household cipher are `null` while the user is signed out
/// or the household key is not ready. Reads then return no items and writes
/// throw a [StateError]. Without the user's key there are no private items,
/// and a write that holds one throws a [StateError].
class ShoppingListRepository {
  /// Creates an instance.
  new({
    required FirebaseFirestore? firestore,
    required HouseholdCipher? householdCipher,
    UserDataCipher? userCipher,
  }) : _collection = firestore == null || householdCipher == null
           ? null
           : SealedCollection(
               firestore
                   .collection(_householdsCollection)
                   .doc(householdCipher.householdId)
                   .collection(_shoppingListCollection),
               cipher: householdCipher.cipher,
             ),
       _privateCollection = firestore == null || userCipher == null
           ? null
           : SealedCollection(
               firestore
                   .collection(_usersCollection)
                   .doc(userCipher.uid)
                   .collection(_shoppingListCollection),
               cipher: userCipher.cipher,
             );

  final SealedCollection? _collection;
  final SealedCollection? _privateCollection;
  // What each list held at the last read or write, so a save writes only
  // the list that changed. Null while unknown.
  String? _sharedStored;
  final _privateState = ShoppingPrivateListState();
  Future<void> _writeBarrier = Future<void>.value();
  bool _holdsUnmigratedItems = false;

  /// Whether the private list failed at the last read. The household list
  /// still works; private entries are hidden and cannot be saved.
  bool get privateUnreadable => _privateState.isUnreadable;

  /// Temporary migration, added in 3.11.0: removed in 3.14.0. Whether the
  /// last read held a household document from before `is_done`. Reads hand
  /// such documents out in the new shape; [saveAll] stores them in it. A
  /// missing `added_at` does not count: it reads as "before the update" and
  /// is stored with the next change only, because a rewrite for it could
  /// undo what another member changed meanwhile.
  bool get holdsUnmigratedItems => _holdsUnmigratedItems;

  /// Watches all shopping list items in realtime.
  ///
  /// A watch that Firestore rules deny emits no items and ends.
  Stream<List<ShoppingListItem>> watchAll() {
    final collection = _collection;
    if (collection == null) {
      return Stream<List<ShoppingListItem>>.value(const <ShoppingListItem>[]);
    }
    final private = _privateCollection;
    if (private == null) return _watch(collection, isPrivate: false);
    // The household items with the private ones after them.
    return combineLatestPair(
      _watch(collection, isPrivate: false),
      _watch(private, isPrivate: true),
      (shared, own) => [...shared, ...own],
    );
  }

  /// Loads all shopping list items. Throws when the household list cannot
  /// be read. A private list that fails is left out and logged, and no save
  /// writes it until a read succeeds. After a failed watch, saving what this
  /// returned writes the private list.
  Future<List<ShoppingListItem>> readAll() async {
    final collection = _collection;
    if (collection == null) {
      return const <ShoppingListItem>[];
    }
    final snapshot = await collection.reference.get();
    final shared = _decode(
      await collection.openAll(snapshot),
      isPrivate: false,
    );
    final private = _privateCollection;
    if (private == null) return shared;
    try {
      // Records what is stored, so an unchanged save skips it.
      final own = _decode(
        await private.openAll(await private.reference.get()),
        isPrivate: true,
        tracksPrivate: false,
      );
      return [...shared, ...own];
    } on Object catch (error, stackTrace) {
      _privateState.markReadFailed();
      _logPrivateReadFailure(error, stackTrace);
      return shared;
    }
  }

  /// Replaces all stored shopping list items with [items].
  ///
  /// Writes run one after another. Returns `false` when the write fails.
  /// Throws a [StateError] while the user is signed out or the household key
  /// is not ready.
  Future<bool> saveAll(List<ShoppingListItem> items) {
    final collection = _collection;
    if (collection == null) {
      return Future<bool>.error(
        StateError('Shopping list is not available while signed out.'),
      );
    }
    final private = _privateCollection;
    final own = [
      for (final item in items)
        if (item.isPrivate) item,
    ];
    final writesPrivate = private != null && _privateState.mayWrite(own);
    // Only a change to private entries that cannot be written fails.
    if (!writesPrivate && own.isNotEmpty && _privateState.differs(own)) {
      return Future<bool>.error(
        StateError('The private shopping list is not readable.'),
      );
    }
    final shared = [
      for (final item in items)
        if (!item.isPrivate) item,
    ];
    // The two lists are written one after the other, not together: when the
    // second write fails, the first one stays.
    final write = _writeBarrier.then((_) async {
      final sharedNext = shoppingListSignature(shared);
      if (sharedNext != _sharedStored || _holdsUnmigratedItems) {
        if (!await replaceShoppingListDocuments(collection, shared)) {
          return false;
        }
        _sharedStored = sharedNext;
        _holdsUnmigratedItems = false;
      }
      // A save that may not write the private list leaves it alone.
      if (!writesPrivate || !_privateState.differs(own)) return true;
      if (!await replaceShoppingListDocuments(private, own)) {
        return false;
      }
      _privateState.recordWrite(own);
      return true;
    });
    _writeBarrier = write.then<void>((_) {}, onError: (Object _) {});
    return write;
  }

  /// Stores the drawn [icons] (by item id) on their entries (#967), those of
  /// [privateIds] on the private list. An entry that is renamed or has a named
  /// icon by then is left as it is. Throws a [StateError] while signed out.
  Future<void> updateIcons(
    Map<String, ItemIconToStore> icons, {
    required Set<String> privateIds,
  }) => _updateEntries(
    icons.keys,
    privateIds,
    (id, stored) => storedWithIcon(stored, icons[id]),
  );

  /// Stores the image of a Vorrat item on its entries (K89): [links] by entry
  /// id, those of [privateIds] on the private list. Only `image_url` is
  /// written; an entry that is tied to another item by then is left as it is.
  /// Throws a [StateError] while signed out, before anything is written.
  Future<void> updateStockImages(
    Map<String, ShoppingStockLink> links, {
    required Set<String> privateIds,
  }) => _updateEntries(
    links.keys,
    privateIds,
    (id, stored) => storedWithStockImage(stored, links[id]!),
  );

  /// Writes what [change] returns for the stored entries [ids], those of
  /// [privateIds] on the private list. Each list takes one transaction (see
  /// [SealedCollection.updateEach]) that reads those entries again, so one
  /// that is gone is not brought back. Not behind the write barrier: a save
  /// must not wait for the server. Throws while signed out, before writing.
  Future<void> _updateEntries(
    Iterable<String> ids,
    Set<String> privateIds,
    Map<String, dynamic>? Function(String id, Map<String, dynamic> stored)
    change,
  ) async {
    final private = ids.where(privateIds.contains).toList();
    final collection = _collection;
    final privateCollection = _privateCollection;
    if (collection == null || private.isNotEmpty && privateCollection == null) {
      throw StateError(
        'Shopping list entries cannot be updated while signed out.',
      );
    }
    await collection.updateEach(ids.whereNot(privateIds.contains), change);
    await privateCollection?.updateEach(private, change);
  }

  Stream<List<ShoppingListItem>> _watch(
    SealedCollection collection, {
    required bool isPrivate,
  }) async* {
    try {
      await for (final snapshot in collection.reference.snapshots()) {
        yield _decode(await collection.openAll(snapshot), isPrivate: isPrivate);
      }
    } on Object catch (error, stackTrace) {
      if (isPrivate) {
        // The household list stays usable when the private one fails.
        _privateUnreadable(error, stackTrace);
        yield const <ShoppingListItem>[];
        return;
      }
      final denied =
          error is FirebaseException && error.code == 'permission-denied';
      log(
        denied
            ? 'Shopping list watch denied by Firestore rules.'
            : 'Failed to watch shopping list items.',
        name: _logName,
        error: error,
        stackTrace: stackTrace,
      );
      if (!denied) {
        rethrow;
      }
      yield const <ShoppingListItem>[];
    }
  }

  /// An unreadable private list counts as empty; saves leave it alone.
  void _privateUnreadable(Object error, StackTrace stackTrace) {
    _privateState.markUnreadable();
    _logPrivateReadFailure(error, stackTrace);
  }

  void _logPrivateReadFailure(Object error, StackTrace stack) => log(
    'Private list unreadable.',
    name: _logName,
    error: error,
    stackTrace: stack,
  );

  List<ShoppingListItem> _decode(
    List<OpenedDocument> documents, {
    required bool isPrivate,
    bool tracksPrivate = true,
  }) {
    final items = decodeShoppingListDocuments(documents, isPrivate: isPrivate);
    if (isPrivate) {
      _privateState.recordRead(items, fromWatch: tracksPrivate);
    } else {
      _holdsUnmigratedItems = documents.any(
        (document) => !document.data.containsKey('is_done'),
      );
      _sharedStored = shoppingListSignature(items);
    }
    return items;
  }
}
