import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';

import '../../../helpers/fake_item_icon_server.dart';
import 'acceptance_harness.dart';
import 'shopping_icons_harness.dart';

// G3 (the private list) and E60 in lib/core/widgets/CRITERIA.md, and K97 in
// lib/features/shoppinglist/CRITERIA.md (#967).
//
// The private list: a name on it never goes to the server. A same-named item
// of the household may still lend its icon.
//
// E60: an entry that came from a Vorrat item is never asked by itself: it
// takes its Vorrat item's icon, also a later one.

ShoppingListItem _privateEntry(String name) => ShoppingListItem(
  id: name,
  name: name,
  normalizedName: name.toLowerCase(),
  normalizedBrand: '',
  quantity: 1,
  estimatedUnitPrice: 0,
  isPrivate: true,
);

void main() {
  testWidgets('G3: "Deo" on my private list is not sent and shows "D"', (
    tester,
  ) async {
    final server = FakeItemIconServer(answers: {'Deo': 'seife'});
    await pumpShoppingWithIcons(
      tester,
      server: server,
      items: [_privateEntry('Deo')],
    );
    await pumpForAsking(tester);

    expect(server.askedNames, isEmpty);
    expectLetter(tileOf('Deo'), 'D');
  });

  testWidgets('G3: with a same-named household item that has an icon, '
      '"Deo" on my private list shows that icon; nothing is sent', (
    tester,
  ) async {
    final server = FakeItemIconServer(answers: {'Deo': 'butter'});
    await pumpShoppingWithIcons(
      tester,
      server: server,
      items: [_privateEntry('Deo')],
      vorratItems: [vorratItem('Deo', icon: 'seife')],
    );
    await pumpForAsking(tester);

    expect(server.askedNames, isEmpty);
    expectIcon(tileOf('Deo'), 'seife');
  });

  testWidgets('E60/K97: "Quark" from a Vorrat item "Magerquark" without an '
      'icon shows "Q", "Quark" is never sent, and the entry takes the icon '
      'that the Vorrat item gets', (tester) async {
    final server = FakeItemIconServer(
      answers: {'Quark': 'ei', 'Magerquark': 'butter'},
    )..hold();
    await pumpShoppingWithIcons(
      tester,
      server: server,
      items: [
        iconEntry(
          'Quark',
          stock: (itemId: 'vorrat-Magerquark', imageUrl: null),
        ),
      ],
      vorratItems: [vorratItem('Magerquark')],
    );
    await pumpUntil(tester, () => server.requests.isNotEmpty);

    expectLetter(tileOf('Quark'), 'Q');

    server.release();
    final shown = await pumpUntil(
      tester,
      () => iconIn(tileOf('Quark'), 'butter').evaluate().isNotEmpty,
    );
    await pumpForAsking(tester);

    expect(shown, isTrue, reason: 'the entry takes the icon of its item');
    expectIcon(tileOf('Quark'), 'butter');
    expect(
      server.askedNames,
      isNot(contains('Quark')),
      reason: 'the list entry never asks by itself',
    );
  });
}
