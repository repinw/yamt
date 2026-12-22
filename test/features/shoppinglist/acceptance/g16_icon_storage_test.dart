import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';

import '../../../helpers/fake_item_icon_server.dart';
import '../../../helpers/hooked_fake_firestore.dart';
import 'acceptance_harness.dart';
import 'icon_storage_harness.dart';
import 'shopping_icons_harness.dart';

// G16 in lib/core/widgets/CRITERIA.md (#967): storing an icon never undoes
// what someone did. The shopping list page runs over the real repository on a
// fake Firestore; the tests look at what is stored, not at how it is written.
// The answer of the fake icon server is held until the test has set the scene.

ShoppingListItem _eggs({int quantity = 1}) =>
    iconEntry('Eier', quantity: quantity);

ShoppingListItem _bread({bool isDone = false}) =>
    iconEntry('Brot', isDone: isDone, icon: storedIcon('gewuerz'));

FakeItemIconServer _server() =>
    FakeItemIconServer(answers: {'Eier': 'ei'})..hold();

void main() {
  testWidgets('G16: storing the icon of "Eier" leaves the document of '
      '"Brot" byte for byte as it was, and "Eier" differs in its icon '
      'only', (tester) async {
    final server = _server();
    final w = await pumpShoppingOnFirestore(
      tester,
      server: server,
      items: [_eggs(), _bread()],
    );
    final breadBefore = await w.rawDocument(tester, 'Brot');
    final eggsBefore = (await w.storedEntry(tester, 'Eier'))!;

    server.release();
    final stored = await realUntil(
      tester,
      () async => (await w.storedEntry(tester, 'Eier'))?.icon?.name == 'ei',
    );

    expect(stored, isTrue, reason: 'the icon of "Eier" is stored');
    expect(
      await w.rawDocument(tester, 'Brot'),
      breadBefore,
      reason: 'the document of "Brot" is not rewritten',
    );
    final eggs = (await w.storedEntry(tester, 'Eier'))!;
    expect(
      eggs.toJson()..remove('icon'),
      eggsBefore.toJson()..remove('icon'),
      reason: 'only the icon of "Eier" changed',
    );
  });

  for (final (label, changed, check)
      in <
        (
          String,
          List<ShoppingListItem>,
          void Function(List<ShoppingListItem> stored),
        )
      >[
        (
          'another member ticks "Brot"',
          [_eggs(), _bread(isDone: true)],
          (stored) => expect(
            stored.firstWhere((item) => item.id == 'Brot').isDone,
            isTrue,
            reason: '"Brot" stays ticked',
          ),
        ),
        (
          'another member deletes "Brot"',
          [_eggs()],
          (stored) => expect(
            stored.where((item) => item.id == 'Brot'),
            isEmpty,
            reason: 'a deleted "Brot" does not come back',
          ),
        ),
        (
          'another member changes the amount of "Eier" to 3',
          [_eggs(quantity: 3), _bread()],
          (stored) => expect(
            stored.firstWhere((item) => item.id == 'Eier').quantity,
            3,
            reason: 'the new amount stays',
          ),
        ),
        (
          'another member deletes "Eier"',
          [_bread()],
          (stored) => expect(
            stored.where((item) => item.id == 'Eier'),
            isEmpty,
            reason: '"Eier" does not come back',
          ),
        ),
      ]) {
    testWidgets('G16: $label between the answer and the write: it stays', (
      tester,
    ) async {
      final server = _server();
      final w = await pumpShoppingOnFirestore(
        tester,
        server: server,
        items: [_eggs(), _bread()],
      );
      // The other member writes just before the phone writes the icon.
      w.firestore.beforeNextWrite = () => w.other.saveAll(changed);

      server.release();
      final written = await realUntil(
        tester,
        () async => w.firestore.beforeNextWrite == null,
      );
      await realSettle(tester);

      expect(written, isTrue, reason: 'the phone tried to store the icon');
      check(await w.stored(tester));
    });
  }

  testWidgets('G16: offline nothing is stored and nothing is queued; the '
      'known icon shows; once online the next change stores it', (
    tester,
  ) async {
    final server = _server();
    final w = await pumpShoppingOnFirestore(
      tester,
      server: server,
      items: [_eggs(), _bread()],
    );
    w.firestore.offline = true;

    server.release();
    final shown = await realUntil(
      tester,
      () async => iconIn(tileOf('Eier'), 'ei').evaluate().isNotEmpty,
    );
    await realSettle(tester);

    expect(shown, isTrue, reason: 'the known icon shows');
    expectIcon(tileOf('Eier'), 'ei');
    expect(
      w.firestore.queuedWrites,
      0,
      reason: 'nothing is queued that would overwrite others later',
    );
    expect((await w.storedEntry(tester, 'Eier'))!.icon, isNull);
    expectNoMessage();

    w.firestore.offline = false;
    await openAddLine(tester);
    await typeAndSubmit(tester, 'Nudeln');
    await closeAddLine(tester);
    final stored = await realUntil(
      tester,
      () async => (await w.storedEntry(tester, 'Eier'))?.icon?.name == 'ei',
    );

    expect(stored, isTrue, reason: 'stored after the next change, online');
    final added = await realUntil(
      tester,
      () async => (await w.stored(tester)).any((item) => item.name == 'Nudeln'),
    );
    expect(added, isTrue, reason: 'the change of the user is stored too');
  });

  // A removal by this phone, while another phone stores an icon: the entry
  // stays gone. The repositories run on one fake Firestore, the household
  // list and the private list alike.
  group('G16: a removal is not lost when an icon is stored meanwhile', () {
    ShoppingListItem entry(
      String name, {
      required bool isPrivate,
      int quantity = 1,
      bool withIcon = false,
    }) => ShoppingListItem(
      id: name,
      name: name,
      normalizedName: name.toLowerCase(),
      normalizedBrand: '',
      quantity: quantity,
      estimatedUnitPrice: 0,
      isPrivate: isPrivate,
      icon: withIcon ? storedIcon('ei') : null,
    );

    Future<
      ({
        HookedFakeFirestore firestore,
        ShoppingListRepository mine,
        ShoppingListRepository other,
      })
    >
    open(List<ShoppingListItem> items) async {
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
      return (firestore: firestore, mine: mine, other: other);
    }

    for (final isPrivate in [false, true]) {
      final list = isPrivate ? 'private' : 'household';

      test('G16: $list list: "Eier" is removed while another phone stores '
          'its icon: it stays gone', () async {
        final bread = entry('Brot', isPrivate: false);
        final w = await open([entry('Eier', isPrivate: isPrivate), bread]);
        w.firestore.beforeNextWrite = () => w.other.saveAll([
          entry('Eier', isPrivate: isPrivate, withIcon: true),
          bread,
        ]);

        final saved = await w.mine.saveAll([bread]);

        expect(saved, isTrue);
        expect(w.firestore.beforeNextWrite, isNull, reason: 'the scene ran');
        expect((await w.other.readAll()).map((item) => item.name), [
          'Brot',
        ], reason: 'the removed "Eier" does not come back');
      });

      test('G16: $list list: "Eier" is removed while another phone changes '
          'its amount: it stays, as the other member left it', () async {
        final bread = entry('Brot', isPrivate: false);
        final w = await open([entry('Eier', isPrivate: isPrivate), bread]);
        w.firestore.beforeNextWrite = () => w.other.saveAll([
          entry('Eier', isPrivate: isPrivate, quantity: 3),
          bread,
        ]);

        await w.mine.saveAll([bread]);

        final stored = await w.other.readAll();
        expect(stored.map((item) => item.name).toSet(), {'Eier', 'Brot'});
        expect(stored.firstWhere((item) => item.name == 'Eier').quantity, 3);
      });
    }
  });
}
