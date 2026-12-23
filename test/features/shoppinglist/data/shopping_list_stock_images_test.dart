import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';

import '../../../helpers/hooked_fake_firestore.dart';
import '../acceptance/home_shop_harness.dart' show storedEntry;

// K89 (proposal 2026-12-23): the changed picture of a Vorrat item is stored on
// the entries of that item only, on the documents as they are stored at that
// moment, and a removal of another member is not undone by it.

const _old = 'https://example.com/old.png';
const _new = 'https://example.com/new.png';

ShoppingListItem _entry(
  String name, {
  String stock = 'v1',
  String image = _old,
  bool isPrivate = false,
  int quantity = 1,
  bool isDone = false,
  String? note,
}) => ShoppingListItem.fromJson(
  storedEntry(
    name,
    quantity: quantity,
    isDone: isDone,
    doneAt: isDone ? DateTime.utc(2026, 12, 20, 9, 30) : null,
    note: note,
    brand: 'Weihenstephan',
    addedAt: DateTime.utc(2026, 12, 19, 8),
    stockItemId: stock,
    imageUrl: image,
  ),
  isPrivate: isPrivate,
);

ShoppingStockLink _link([String stock = 'v1', String image = _new]) =>
    (itemId: stock, imageUrl: image);

class _Phones {
  new(this.firestore, this.mine, this.other);

  final HookedFakeFirestore firestore;
  final ShoppingListRepository mine;
  final ShoppingListRepository other;

  Future<Map<String, dynamic>?> raw(String id, {bool isPrivate = false}) async {
    final parent = isPrivate
        ? firestore.collection('users').doc('user-1')
        : firestore.collection('households').doc('household-1');
    return (await parent.collection('shopping_list_items').doc(id).get())
        .data();
  }

  Future<Map<String, dynamic>> stored(
    String id, {
    bool isPrivate = false,
  }) async => (await other.readAll())
      .firstWhere((item) => item.id == id && item.isPrivate == isPrivate)
      .toJson();
}

Future<_Phones> _open(List<ShoppingListItem> items) async {
  final firestore = HookedFakeFirestore();
  final key = await PayloadCipher.newDataKey();
  final userKey = await PayloadCipher.newDataKey();
  ShoppingListRepository phone() => ShoppingListRepository(
    firestore: firestore,
    householdCipher: (
      householdId: 'household-1',
      key: key,
      cipher: PayloadCipher(key),
    ),
    userCipher: (uid: 'user-1', cipher: PayloadCipher(userKey)),
  );
  final other = phone();
  final mine = phone();
  await other.readAll();
  await other.saveAll(items);
  await mine.readAll();
  return _Phones(firestore, mine, other);
}

void main() {
  group('K89: updateStockImages', () {
    test('K89: a household entry gets the new picture, a private entry of '
        'the same name on the private list stays as it is', () async {
      final w = await _open([
        _entry('Milch'),
        _entry('Milch', isPrivate: true),
      ]);
      final privateBefore = await w.raw('Milch', isPrivate: true);

      await w.mine.updateStockImages({'Milch': _link()}, privateIds: {});

      expect((await w.stored('Milch'))['image_url'], _new);
      expect(await w.raw('Milch', isPrivate: true), privateBefore);
    });

    test('K89: a private entry gets the new picture on the private list '
        'only, the household entry of the same name stays as it is', () async {
      final w = await _open([
        _entry('Milch'),
        _entry('Milch', isPrivate: true),
      ]);
      final householdBefore = await w.raw('Milch');

      await w.mine.updateStockImages({'Milch': _link()}, privateIds: {'Milch'});

      expect((await w.stored('Milch', isPrivate: true))['image_url'], _new);
      expect(await w.raw('Milch'), householdBefore);
    });

    test('K89: an entry that is tied to another Vorrat item by then is left '
        'alone, its neighbour with the same item gets the picture', () async {
      final w = await _open([_entry('Milch', stock: 'v2'), _entry('Sahne')]);
      final before = await w.raw('Milch');

      await w.mine.updateStockImages({
        'Milch': _link(),
        'Sahne': _link(),
      }, privateIds: {});

      expect(await w.raw('Milch'), before, reason: 'not written');
      expect((await w.stored('Sahne'))['image_url'], _new);
    });

    test('K89: an entry that has the picture already is not written, '
        'nor is one that no link names', () async {
      final w = await _open([
        _entry('Milch', image: _new),
        _entry('Brot', stock: 'v9'),
        _entry('Sahne'),
      ]);
      final milch = await w.raw('Milch');
      final brot = await w.raw('Brot');

      await w.mine.updateStockImages({
        'Milch': _link(),
        'Sahne': _link(),
      }, privateIds: {});

      expect(await w.raw('Milch'), milch);
      expect(await w.raw('Brot'), brot);
      expect((await w.stored('Sahne'))['image_url'], _new);
    });

    test('K89: an entry that is deleted by then stays gone', () async {
      final w = await _open([_entry('Milch'), _entry('Sahne')]);
      await w.other.saveAll([_entry('Sahne')]);

      await w.mine.updateStockImages({
        'Milch': _link(),
        'Sahne': _link(),
      }, privateIds: {});

      expect(await w.raw('Milch'), isNull, reason: 'no document came back');
      expect((await w.other.readAll()).map((item) => item.id), ['Sahne']);
    });

    test('K89: quantity, tick, note, added_at and every other field stay '
        'as another member stored them; only the picture changes', () async {
      final w = await _open([_entry('Milch')]);
      // What another member changed after this phone read the list.
      await w.other.saveAll([
        _entry('Milch', quantity: 3, isDone: true, note: 'laktosefrei'),
      ]);
      final before = await w.stored('Milch');

      await w.mine.updateStockImages({'Milch': _link()}, privateIds: {});

      final after = await w.stored('Milch');
      expect(after['image_url'], _new);
      expect(after['quantity'], 3);
      expect(after['is_done'], isTrue);
      expect(after['note'], 'laktosefrei');
      expect(after['added_at'], before['added_at']);
      expect(after..remove('image_url'), before..remove('image_url'));
    });
  });

  group('K89: a removal is not lost when a picture is stored meanwhile', () {
    for (final isPrivate in [false, true]) {
      final list = isPrivate ? 'private' : 'household';

      test('K89: $list list: "Milch" is removed with a save of the whole '
          'list while another phone stores its new picture: it stays '
          'gone', () async {
        final brot = _entry('Brot', stock: 'v2');
        final w = await _open([_entry('Milch', isPrivate: isPrivate), brot]);
        // Between the read of the collection by the save and its
        // transaction, the other phone stores the new picture.
        w.firestore.beforeNextWrite = () => w.other.updateStockImages(
          {'Milch': _link()},
          privateIds: {if (isPrivate) 'Milch'},
        );

        final saved = await w.mine.saveAll([brot]);

        expect(saved, isTrue);
        expect(w.firestore.beforeNextWrite, isNull, reason: 'the scene ran');
        expect((await w.other.readAll()).map((item) => item.id), [
          'Brot',
        ], reason: 'the removed "Milch" does not come back');
      });
    }
  });
}
