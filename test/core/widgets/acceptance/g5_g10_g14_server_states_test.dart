import 'package:flutter_test/flutter_test.dart';

import '../../../features/shoppinglist/acceptance/acceptance_harness.dart';
import '../../../features/shoppinglist/acceptance/shopping_icons_harness.dart';
import '../../../helpers/fake_item_icon_server.dart';

// Source: G5 to G10 and G14 in lib/core/widgets/CRITERIA.md (#967), driven
// through the shopping list page; the fake icon server is the only server.
//
// Not driven here, because the contract names no seam for it: that a
// fetched drawing replaces the carried one under the same name (G8 row 3, G9
// last "And"), and the drawing "in colour" (G2). The own-choice rows (G8
// row 5, the own-choice Givens of G10) wait for question Q2 and Q3.
//
// G9 uses the made-up icon `halloumi`: the app ships no drawing for it.

Future<void> _untilIcon(WidgetTester tester, Finder finder) async {
  final seen = await pumpUntil(tester, () => finder.evaluate().isNotEmpty);
  expect(seen, isTrue, reason: 'the icon shows once the answer is in');
}

void main() {
  group('G5: "nothing fits" is kept until the drawings change', () {
    testWidgets('G5: the app starts again, generation 1 still: the letter, '
        'not asked again', (tester) async {
      final server = FakeItemIconServer(answers: {'Pandanblatt': null});
      final world = await pumpShoppingWithIcons(
        tester,
        server: server,
        items: [iconEntry('Pandanblatt')],
      );
      await pumpUntil(tester, () => server.askedNames.isNotEmpty);
      await settle(tester);
      expect(server.askedNames, ['Pandanblatt']);

      await restartShopping(tester, world);
      await pumpForAsking(tester);

      expectLetter(tileOf('Pandanblatt'), 'P');
      expect(server.askedNames, ['Pandanblatt'], reason: 'not asked again');
    });

    testWidgets('G5: an answer that names generation 2: asked once more, '
        'shows what comes back', (tester) async {
      final server = FakeItemIconServer(answers: {'Pandanblatt': null});
      final world = await pumpShoppingWithIcons(
        tester,
        server: server,
        items: [iconEntry('Pandanblatt')],
      );
      await pumpUntil(tester, () => server.askedNames.isNotEmpty);
      await settle(tester);

      server
        ..generation = 2
        ..answers['Pandanblatt'] = 'gewuerz'
        ..answers['Quark'] = 'joghurt';
      await restartShopping(tester, world);
      await openAddLine(tester);
      await typeAndSubmit(tester, 'Quark');
      await closeAddLine(tester);
      await _untilIcon(tester, iconIn(tileOf('Pandanblatt'), 'gewuerz'));

      expect(
        server.askedNames.where((n) => n == 'Pandanblatt'),
        hasLength(2),
        reason: 'asked once more, not more often',
      );
      expectIcon(tileOf('Pandanblatt'), 'gewuerz');
    });
  });

  group('G5/G8: a given icon is never asked, "nothing fits" is', () {
    testWidgets('G5: an icon that came with the food (generation 0) is not '
        'asked, also when an answer names generation 2; "nothing fits" '
        'from generation 1 is asked once more', (tester) async {
      final server = FakeItemIconServer(
        generation: 2,
        answers: {'Feta': 'joghurt', 'Pandanblatt': 'gewuerz', 'Quark': 'ei'},
      );
      await pumpShoppingWithIcons(
        tester,
        server: server,
        items: [
          iconEntry('Feta', icon: storedIcon('milch', generation: 0)),
          iconEntry('Pandanblatt', icon: storedIcon(null)),
          iconEntry('Quark'),
        ],
      );
      await _untilIcon(tester, iconIn(tileOf('Pandanblatt'), 'gewuerz'));
      await pumpForAsking(tester);

      expect(server.askedNames, isNot(contains('Feta')));
      expect(server.askedNames.where((n) => n == 'Pandanblatt'), hasLength(1));
      expectIcon(tileOf('Feta'), 'milch');
    });
  });

  group('G6: "later" is asked again at the next start', () {
    testWidgets('G6: the letter now; asked again at the next start, not '
        'before', (tester) async {
      final server = FakeItemIconServer(later: {'Pandanblatt'});
      final world = await pumpShoppingWithIcons(
        tester,
        server: server,
        items: [iconEntry('Pandanblatt')],
      );
      await pumpUntil(tester, () => server.askedNames.isNotEmpty);
      await pumpForAsking(tester);

      expectLetter(tileOf('Pandanblatt'), 'P');
      expect(server.askedNames, ['Pandanblatt'], reason: 'not before a start');

      server
        ..later.clear()
        ..answers['Pandanblatt'] = 'gewuerz';
      await restartShopping(tester, world);
      await _untilIcon(tester, iconIn(tileOf('Pandanblatt'), 'gewuerz'));

      expect(server.askedNames.where((n) => n == 'Pandanblatt'), hasLength(2));
    });
  });

  group('G7: offline and failures stay silent', () {
    for (final fault in IconServerFault.values) {
      testWidgets('G7: $fault: the letter, no message, asked again at the '
          'next start', (tester) async {
        final server = FakeItemIconServer(answers: {'Pandanblatt': 'gewuerz'})
          ..postFault = fault;
        final world = await pumpShoppingWithIcons(
          tester,
          server: server,
          items: [iconEntry('Pandanblatt'), iconEntry('Milch')],
        );
        await pumpUntil(tester, () => server.askedNames.isNotEmpty);
        // Longer than the app waits for an answer.
        await tester.pump(const Duration(minutes: 11));
        await settle(tester);

        expectLetter(tileOf('Pandanblatt'), 'P');
        expectNoMessage();
        await tapAndSettle(tester, tileOf('Milch'));
        expect(
          (await world.storedNamed('Milch'))!.isDone,
          isTrue,
          reason: 'the page works as without icons',
        );

        server.postFault = null;
        await restartShopping(tester, world);
        await _untilIcon(tester, iconIn(tileOf('Pandanblatt'), 'gewuerz'));
      });
    }
  });

  group('G8: an icon stays with its item', () {
    testWidgets('G8: the server would now answer `joghurt`: still `milch`, '
        'also after a restart without network', (tester) async {
      final server = FakeItemIconServer(answers: {'Milch': 'joghurt'});
      final world = await pumpShoppingWithIcons(
        tester,
        server: server,
        items: [iconEntry('Milch', icon: storedIcon('milch'))],
      );
      await pumpForAsking(tester);
      expectIcon(tileOf('Milch'), 'milch');

      server.postFault = IconServerFault.unreachable;
      await restartShopping(tester, world);
      await pumpForAsking(tester);

      expectIcon(tileOf('Milch'), 'milch');
      expect(server.askedNames, isEmpty);
    });
  });

  group('G9: new drawings come later and stay', () {
    testWidgets('G9: no answer names another state: `halloumi` shows the '
        'letter "H"', (tester) async {
      final server = FakeItemIconServer();
      await pumpShoppingWithIcons(
        tester,
        server: server,
        items: [iconEntry('Halloumi', icon: storedIcon('halloumi'))],
      );
      await pumpForAsking(tester);

      expectLetter(tileOf('Halloumi'), 'H');
    });

    testWidgets('G9: an answer names state "B": the drawings are fetched, '
        '`halloumi` shows, and "B" is not fetched twice', (tester) async {
      final server = FakeItemIconServer(
        pictures: 'state-b',
        answers: {'Quark': 'joghurt', 'Brot': null},
      )..drawAll(['halloumi', 'joghurt']);
      await pumpShoppingWithIcons(
        tester,
        server: server,
        items: [
          iconEntry('Halloumi', icon: storedIcon('halloumi')),
          iconEntry('Quark'),
        ],
      );
      await _untilIcon(tester, iconIn(tileOf('Halloumi'), 'halloumi'));
      expectNoMessage();
      expect(server.gets, hasLength(1));

      await openAddLine(tester);
      await typeAndSubmit(tester, 'Brot');
      await closeAddLine(tester);
      await pumpUntil(tester, () => server.askedNames.contains('Brot'));
      await pumpForAsking(tester);

      expect(server.gets, hasLength(1), reason: 'state "B" is fetched once');
    });

    testWidgets('G9: after that the app starts again without network: '
        '`halloumi` still shows', (tester) async {
      final server = FakeItemIconServer(
        pictures: 'state-b',
        answers: {'Quark': 'joghurt'},
      )..drawAll(['halloumi', 'joghurt']);
      final world = await pumpShoppingWithIcons(
        tester,
        server: server,
        items: [
          iconEntry('Halloumi', icon: storedIcon('halloumi')),
          iconEntry('Quark'),
        ],
      );
      await _untilIcon(tester, iconIn(tileOf('Halloumi'), 'halloumi'));
      await settle(tester);

      server
        ..postFault = IconServerFault.unreachable
        ..getFault = IconServerFault.unreachable;
      await restartShopping(tester, world);
      await pumpForAsking(tester);

      expectIcon(tileOf('Halloumi'), 'halloumi');
    });

    testWidgets('G9: the fetch of "B" failed: the letter; fetched again when '
        'an answer next names "B"', (tester) async {
      final server =
          FakeItemIconServer(
              pictures: 'state-b',
              answers: {'Quark': 'joghurt', 'Brot': null},
            )
            ..drawAll(['halloumi', 'joghurt'])
            ..getFault = IconServerFault.errorStatus;
      await pumpShoppingWithIcons(
        tester,
        server: server,
        items: [
          iconEntry('Halloumi', icon: storedIcon('halloumi')),
          iconEntry('Quark'),
        ],
      );
      await pumpUntil(tester, () => server.gets.isNotEmpty);
      await pumpForAsking(tester);
      expectLetter(tileOf('Halloumi'), 'H');
      expectNoMessage();

      server.getFault = null;
      await openAddLine(tester);
      await typeAndSubmit(tester, 'Brot');
      await closeAddLine(tester);
      await _untilIcon(tester, iconIn(tileOf('Halloumi'), 'halloumi'));
    });

    testWidgets('G9: a fetched drawing that cannot be drawn: the letter', (
      tester,
    ) async {
      final server = FakeItemIconServer(
        pictures: 'state-b',
        answers: {'Quark': 'joghurt'},
      )..drawAll(['joghurt']);
      server.drawings['halloumi'] = 'this is not a drawing';
      await pumpShoppingWithIcons(
        tester,
        server: server,
        items: [
          iconEntry('Halloumi', icon: storedIcon('halloumi')),
          iconEntry('Quark'),
        ],
      );
      await pumpUntil(tester, () => server.gets.isNotEmpty);
      await _untilIcon(tester, iconIn(tileOf('Quark'), 'joghurt'));
      await pumpForAsking(tester);

      expectLetter(tileOf('Halloumi'), 'H');
      expectNoMessage();
    });

    testWidgets('G9: no name to ask (the icon came from another phone): at '
        'the start the app checks the state and fetches "B"', (tester) async {
      final server = FakeItemIconServer(pictures: 'state-b')
        ..drawAll(['halloumi']);
      await pumpShoppingWithIcons(
        tester,
        server: server,
        items: [iconEntry('Halloumi', icon: storedIcon('halloumi'))],
      );

      await _untilIcon(tester, iconIn(tileOf('Halloumi'), 'halloumi'));
      expect(server.askedNames, isEmpty);
    });
  });

  group('G10: an older app in the household does not cost the icon', () {
    testWidgets('G10: the older app saves the list without the icon: "Milch" '
        'shows `milch` again, asked once more, no message', (tester) async {
      final server = FakeItemIconServer(answers: {'Milch': 'milch'});
      final world = await pumpShoppingWithIcons(
        tester,
        server: server,
        items: [iconEntry('Milch', icon: storedIcon('milch'))],
      );
      await pumpForAsking(tester);
      expectIcon(tileOf('Milch'), 'milch');
      expect(server.askedNames, isEmpty);

      world.repository.emitWatchItems([iconEntry('Milch')]);
      await tester.pump(const Duration(milliseconds: 100));
      await _untilIcon(tester, iconIn(tileOf('Milch'), 'milch'));

      expect(server.askedNames, ['Milch']);
      expectNoMessage();
    });
  });

  group('G14: the app has no list of names for icons', () {
    testWidgets('G14: the server cannot be reached: "Brot", "Bread" and '
        '"Хлеб" show their letters', (tester) async {
      final server = FakeItemIconServer()
        ..postFault = IconServerFault.unreachable;
      await pumpShoppingWithIcons(tester, server: server);

      for (final name in ['Brot', 'Bread', 'Хлеб']) {
        await openAddLine(tester);
        await typeAndSubmit(tester, name);
        await closeAddLine(tester);
      }
      await pumpForAsking(tester);

      expectLetter(tileOf('Brot'), 'B');
      expectLetter(tileOf('Bread'), 'B');
      expectLetter(tileOf('Хлеб'), 'Х');
    });
  });
}
