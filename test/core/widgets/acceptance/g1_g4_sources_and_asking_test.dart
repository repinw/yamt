import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import '../../../features/shoppinglist/acceptance/acceptance_harness.dart';
import '../../../features/shoppinglist/acceptance/shopping_icons_harness.dart';
import '../../../helpers/fake_item_icon_server.dart';

// Source: G1, G3 and G4 in lib/core/widgets/CRITERIA.md (#967). The rules of
// the order of sources and of what is asked are driven through the shopping
// list page, the one page here that needs no other feature. Only the data
// layer and the icon server are faked. The own-choice rows of G1 and the
// diary, meal and recipe rows of G3 wait for the user's answers (Q1 to Q3)
// or belong to other features.

Future<void> _untilIcon(WidgetTester tester, Finder finder) async {
  final seen = await pumpUntil(tester, () => finder.evaluate().isNotEmpty);
  expect(seen, isTrue, reason: 'the answer of the server brings the icon');
}

void main() {
  group('G1: the order of the sources', () {
    testWidgets('G1: the stored icon wins over the household; the server is '
        'not asked', (tester) async {
      final server = FakeItemIconServer(answers: {'Milch': 'joghurt'});
      await pumpShoppingWithIcons(
        tester,
        server: server,
        items: [iconEntry('Milch', icon: storedIcon('milch'))],
        vorratItems: [vorratItem('Milch', icon: 'butter')],
      );
      await pumpForAsking(tester);

      expectIcon(tileOf('Milch'), 'milch');
      expect(server.askedNames, isEmpty);
    });

    testWidgets('G1: nothing stored, the household holds "Milch" with '
        '`butter`: `butter` at once, the server is not asked', (tester) async {
      final server = FakeItemIconServer(answers: {'Milch': 'joghurt'})..hold();
      await pumpShoppingWithIcons(
        tester,
        server: server,
        items: [iconEntry('Milch')],
        vorratItems: [vorratItem('Milch', icon: 'butter')],
      );

      expectIcon(tileOf('Milch'), 'butter', reason: 'at once, no answer yet');
      await pumpForAsking(tester);
      expect(server.askedNames, isEmpty);
      server.release();
    });

    testWidgets('G1: "same-named" ignores letter case and spaces at the '
        'ends', (tester) async {
      final server = FakeItemIconServer(answers: {'milch': 'joghurt'})..hold();
      await pumpShoppingWithIcons(
        tester,
        server: server,
        items: [iconEntry('milch')],
        vorratItems: [vorratItem('  MILCH ', icon: 'butter')],
      );

      expectIcon(tileOf('milch'), 'butter');
      await pumpForAsking(tester);
      expect(server.askedNames, isEmpty);
      server.release();
    });

    testWidgets('G1: nothing stored, nothing in the household: the letter, '
        'then the icon of the answer, with no message while it waits', (
      tester,
    ) async {
      final server = FakeItemIconServer(answers: {'Milch': 'joghurt'})..hold();
      await pumpShoppingWithIcons(
        tester,
        server: server,
        items: [iconEntry('Milch')],
      );
      await pumpUntil(tester, () => server.requests.isNotEmpty);

      expectLetter(tileOf('Milch'), 'M');
      expectNoMessage();

      server.release();
      await _untilIcon(tester, iconIn(tileOf('Milch'), 'joghurt'));
      expectIcon(tileOf('Milch'), 'joghurt');
      expect(server.askedNames, ['Milch']);
    });

    testWidgets('G1: the answer is kept at the item once it is in', (
      tester,
    ) async {
      final server = FakeItemIconServer(answers: {'Milch': 'joghurt'});
      final world = await pumpShoppingWithIcons(
        tester,
        server: server,
        items: [iconEntry('Milch')],
      );
      await _untilIcon(tester, iconIn(tileOf('Milch'), 'joghurt'));
      await settle(tester);

      final milk = await world.storedNamed('Milch');
      expect(milk!.icon?.name, 'joghurt');
      expect(milk.icon?.generation, 1);
    });

    testWidgets('G1: "nothing fits": the letter, kept as "asked"', (
      tester,
    ) async {
      final server = FakeItemIconServer(answers: {'Milch': null});
      final world = await pumpShoppingWithIcons(
        tester,
        server: server,
        items: [iconEntry('Milch')],
      );
      await pumpUntil(tester, () => server.askedNames.isNotEmpty);
      await settle(tester);

      expectLetter(tileOf('Milch'), 'M');
      final milk = await world.storedNamed('Milch');
      expect(milk!.icon, isNotNull, reason: 'asked: the answer is stored');
      expect(milk.icon!.name, isNull, reason: 'nothing fits');
    });
  });

  group('G3: only the name leaves the phone', () {
    testWidgets('G3: the entry "Bananen", count 6, note "bio": only '
        '"Bananen" goes, in the body, never in the address', (tester) async {
      final server = FakeItemIconServer(answers: {'Bananen': 'banane'});
      await pumpShoppingWithIcons(
        tester,
        server: server,
        items: [iconEntry('Bananen', quantity: 6, note: 'bio')],
      );
      await _untilIcon(tester, iconIn(tileOf('Bananen'), 'banane'));

      expect(server.posts, hasLength(1));
      final post = server.posts.single;
      expect(post.url, FakeItemIconServer.address);
      expect(post.url.query, isEmpty);
      expect(jsonDecode(post.body), {
        'names': ['Bananen'],
      });
    });

    testWidgets('G3: the brand and the count of an entry do not go', (
      tester,
    ) async {
      final server = FakeItemIconServer(answers: {});
      await pumpShoppingWithIcons(
        tester,
        server: server,
        items: [
          iconEntry(
            'Frische Bio-Alpenmilch 3,5 %',
            brand: 'Berchtesgadener Land',
            quantity: 2,
          ),
        ],
      );
      await pumpUntil(tester, () => server.askedNames.isNotEmpty);

      expect(server.askedNames, ['Frische Bio-Alpenmilch 3,5 %']);
      expect(server.posts.single.body, isNot(contains('Berchtesgadener')));
    });
  });

  group('G4: names are asked in the background, collected, each once', () {
    testWidgets('G4: 120 entries with 120 names: 3 requests, 50, 50 and '
        '20 names', (tester) async {
      final server = FakeItemIconServer();
      final names = [for (var i = 1; i <= 120; i++) 'Artikel $i'];
      await pumpShoppingWithIcons(
        tester,
        server: server,
        items: [for (final name in names) iconEntry(name)],
      );
      await pumpUntil(tester, () => server.askedNames.length >= 120);
      await pumpForAsking(tester);

      expect(server.askedBatches.map((b) => b.length).toList()..sort(), [
        20,
        50,
        50,
      ]);
      expect(server.askedNames.toSet(), names.toSet());
      expect(server.askedNames, hasLength(120), reason: 'each name once');
      expect(server.refusedPosts, isEmpty);
    });

    testWidgets('G4: "Milch" on the list and in the Vorrat, neither with an '
        'icon: "Milch" is sent once', (tester) async {
      final server = FakeItemIconServer(answers: {'Milch': 'milch'});
      await pumpShoppingWithIcons(
        tester,
        server: server,
        items: [iconEntry('Milch')],
        vorratItems: [vorratItem('Milch')],
      );
      await pumpUntil(tester, () => server.askedNames.isNotEmpty);
      await pumpForAsking(tester);

      expect(server.askedNames.where((n) => n == 'Milch'), hasLength(1));
    });

    testWidgets('G4: typing "M", "Mi", "Mil", "Milch" sends nothing; adding '
        '"Milch" sends "Milch" once', (tester) async {
      final server = FakeItemIconServer(answers: {'Milch': 'milch'});
      await pumpShoppingWithIcons(tester, server: server);
      await openAddLine(tester);

      for (final text in ['M', 'Mi', 'Mil', 'Milch']) {
        await typeInAddField(tester, text);
      }
      await pumpForAsking(tester);
      expect(server.askedNames, isEmpty, reason: 'nothing while I type');

      await typeAndSubmit(tester, 'Milch');
      await closeAddLine(tester);
      await pumpUntil(tester, () => server.askedNames.isNotEmpty);
      await pumpForAsking(tester);

      expect(server.askedNames, ['Milch']);
    });

    testWidgets('G4: a name of 100 characters is sent; one of 101 is never '
        'sent and shows the letter', (tester) async {
      final server = FakeItemIconServer();
      final long100 = 'a' * 100;
      final long101 = 'b' * 101;
      await pumpShoppingWithIcons(
        tester,
        server: server,
        items: [iconEntry(long100), iconEntry(long101)],
      );
      await pumpUntil(tester, () => server.askedNames.isNotEmpty);
      await pumpForAsking(tester);

      expect(server.askedNames, contains(long100));
      expect(server.askedNames, isNot(contains(long101)));
      expect(server.refusedPosts, isEmpty, reason: 'no request is refused');
      expectLetter(tileOf(long101), 'B');
    });

    testWidgets('G4: entries that already have an icon, or got "nothing '
        'fits", are not sent', (tester) async {
      final server = FakeItemIconServer();
      await pumpShoppingWithIcons(
        tester,
        server: server,
        items: [
          iconEntry('Milch', icon: storedIcon('milch')),
          iconEntry('Pandanblatt', icon: storedIcon(null)),
        ],
      );
      await pumpForAsking(tester);

      expect(server.askedNames, isEmpty);
      expectIcon(tileOf('Milch'), 'milch');
      expectLetter(tileOf('Pandanblatt'), 'P');
    });

    testWidgets('G4: an entry with a product picture is not sent', (
      tester,
    ) async {
      final server = FakeItemIconServer();
      await pumpShoppingWithIcons(
        tester,
        server: server,
        items: [
          iconEntry(
            'Vollmilch',
            stock: (
              itemId: 'v1',
              imageUrl: 'https://images.example.test/vollmilch.jpg',
            ),
          ),
        ],
      );
      await pumpForAsking(tester);

      expect(server.askedNames, isEmpty);
    });
  });
}
