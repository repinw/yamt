// Source: K26, K27, K30, K56, K69 and K75 of lib/features/shoppinglist/
// CRITERIA.md as changed on 2026-12-22 (issue #1068): the hits of the tray
// are tiles, the typed text is the tile "neu", OK or a comma adds the first
// hit. K28 is retired (no "Mehr aus" chips), so it has no test.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_suggestion.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'acceptance_harness.dart';
import 'tray_harness.dart';

void main() {
  setUpAll(loadAppFonts);

  group('K26: hits come from favorites, receipts, the Vorrat and the '
      'catalog', () {
    testWidgets('K26: a favorite hit shows its brand under the name', (
      tester,
    ) async {
      // Wide enough for a tile that holds the whole brand: a longer one is
      // cut (K122).
      await pumpTrayPage(
        tester,
        stored: [
          storedEntry(
            'Milch',
            brand: 'Berchtesgadener',
            isFavorite: true,
            isArchived: true,
          ),
        ],
        width: 600,
      );

      await typeInTray(tester, 'Milch');

      expect(trayLines(tester, 'Milch'), ['Berchtesgadener']);
    });

    testWidgets('K26: a hit of an earlier purchase shows its brand, not how '
        'often it was bought', (tester) async {
      await pumpTrayPage(
        tester,
        suggestions: const AsyncData([
          ShoppingSuggestion(name: 'Mineralwasser', brand: 'Gerolsteiner'),
        ]),
      );

      await typeInTray(tester, 'Mineralwasser');

      expect(trayLines(tester, 'Mineralwasser'), ['Gerolsteiner']);
      expect(find.textContaining('gekauft'), findsNothing);
    });

    testWidgets('K26: a hit of a used up Vorrat item shows no line', (
      tester,
    ) async {
      await pumpTrayPage(
        tester,
        suggestions: AsyncData([usedUp('Miso-Paste')]),
      );

      await typeInTray(tester, 'Miso');

      expect(trayLines(tester, 'Miso-Paste'), isEmpty);
      expect(find.textContaining('aufgebraucht'), findsNothing);
    });

    testWidgets('K26: a catalog hit shows no line', (tester) async {
      await pumpTrayPage(tester);

      await typeInTray(tester, 'ban');

      expect(trayLines(tester, 'Bananen'), isEmpty);
    });

    testWidgets('K26: the typed text, when no product has that name, shows '
        '"neu"', (tester) async {
      await pumpTrayPage(tester);

      await typeInTray(tester, 'Zaubertrank');

      expect(tileLinesOf(tester, trayTile('new'), 'Zaubertrank'), [
        'neu',
      ], reason: 'the line under the typed name is "neu"');
    });

    testWidgets('K26: no hit shows a shelf name or a shelf icon', (
      tester,
    ) async {
      await pumpTrayPage(tester);

      await typeInTray(tester, 'ban');

      for (final shelf in ['Obst & Gemüse', 'Kühlregal', 'Sonstiges']) {
        expect(textWords(shelf), findsNothing, reason: shelf);
      }
    });
  });

  group('K27: how hits match and in which order they stand', () {
    final vorrat = AsyncData([
      const ShoppingSuggestion(name: 'Nesquick Milchpulver', brand: 'Nestlé'),
      const ShoppingSuggestion(name: 'Kit Kat Milch', brand: 'Nestlé'),
      const ShoppingSuggestion(name: 'Yunmi'),
      const ShoppingSuggestion(name: 'Mineralwasser', brand: 'Gerolsteiner'),
      usedUp('Miso-Paste'),
    ]);

    testWidgets('K27: "mi" finds Milch, Mineralwasser, Miso-Paste', (
      tester,
    ) async {
      await pumpTrayPage(tester, suggestions: vorrat);

      await typeInTray(tester, 'mi');

      final names = await collectTrayNames(tester);
      expect(names, containsAll(['Milch', 'Mineralwasser', 'Miso-Paste']));
    });

    testWidgets('K27: "mi" does not find Yunmi (inside the word, two '
        'letters)', (tester) async {
      await pumpTrayPage(tester, suggestions: vorrat);

      await typeInTray(tester, 'mi');

      expect(await collectTrayNames(tester), isNot(contains('Yunmi')));
    });

    testWidgets('K27: "mi": the catalog hit Milch stands before branded '
        'products', (tester) async {
      await pumpTrayPage(tester, suggestions: vorrat);

      await typeInTray(tester, 'mi');

      final names = await collectTrayNames(tester);
      final milk = names.indexOf('Milch');
      expect(milk, isNonNegative);
      for (final branded in ['Nesquick Milchpulver', 'Kit Kat Milch']) {
        if (names.contains(branded)) {
          expect(milk, lessThan(names.indexOf(branded)));
        }
      }
    });

    testWidgets('K27: "mi": the tile "neu" that adds "mi" stands last', (
      tester,
    ) async {
      await pumpTrayPage(tester, suggestions: vorrat);

      await typeInTray(tester, 'mi');

      final names = await collectTrayNames(tester);
      expect(names.last, 'new');
      expect(names, hasLength(greaterThan(3)));
    });

    testWidgets('K27: "an" does not find Bananen (inside the word, two '
        'letters)', (tester) async {
      await pumpTrayPage(tester);

      await typeInTray(tester, 'an');

      expect(await collectTrayNames(tester), isNot(contains('Bananen')));
    });

    testWidgets('K27: "ana" finds Bananen (inside the word, three letters)', (
      tester,
    ) async {
      await pumpTrayPage(tester);

      await typeInTray(tester, 'ana');

      expect(await collectTrayNames(tester), contains('Bananen'));
    });

    testWidgets('K27: "ana": "Ananas" (word start) stands above "Bananen" '
        '(inside the word)', (tester) async {
      await pumpTrayPage(tester);

      await typeInTray(tester, 'ana');

      final names = await collectTrayNames(tester);
      expect(names.indexOf('Ananas'), isNonNegative);
      expect(names.indexOf('Ananas'), lessThan(names.indexOf('Bananen')));
    });

    testWidgets('K27: "ban": the catalog hit Bananen stands first', (
      tester,
    ) async {
      await pumpTrayPage(tester);

      await typeInTray(tester, 'ban');

      expect((await collectTrayNames(tester)).first, 'Bananen');
    });
  });

  group('K30: free text is added as typed', () {
    testWidgets('K30: a tap on the tile "ban" with the line "neu" puts an '
        'entry "ban" on the list as the newest', (tester) async {
      final app = await pumpTrayPage(
        tester,
        stored: [storedEntry('Milch', addedAt: hoursBefore(3))],
      );
      await typeInTray(tester, 'ban');
      expect(tileLinesOf(tester, trayTile('new'), 'ban'), ['neu']);

      await tapAndSettle(tester, trayTile('new'));

      expect((await app.storedNamed('ban'))!.isOpen, isTrue);
      expect(await app.storedNamed('Bananen'), isNull);
      expect(homeNames(tester), ['Milch', 'ban']);
    });
  });

  group('K56: search when adding forgives typos', () {
    Future<List<String>> hitsFor(WidgetTester tester, String typed) async {
      await pumpTrayPage(tester);
      await typeInTray(tester, typed);
      return await collectTrayNames(tester);
    }

    testWidgets('K56: Banna finds Bananen', (tester) async {
      expect(await hitsFor(tester, 'Banna'), contains('Bananen'));
    });

    testWidgets('K56: Bonone (two typos) does not find Bananen', (
      tester,
    ) async {
      expect(await hitsFor(tester, 'Bonone'), isNot(contains('Bananen')));
    });

    testWidgets('K56: Gehakte Tomatn finds Gehackte Tomaten', (tester) async {
      expect(
        await hitsFor(tester, 'Gehakte Tomatn'),
        contains('Gehackte Tomaten'),
      );
    });

    testWidgets('K56: Salz stands first, Salat (one letter off) after it', (
      tester,
    ) async {
      final names = await hitsFor(tester, 'Salz');

      expect(names.first, 'Salz');
      expect(names, contains('Salat'));
      expect(names.indexOf('Salz'), lessThan(names.indexOf('Salat')));
    });

    testWidgets('K56: Mlich (two swapped neighboring letters) finds Milch', (
      tester,
    ) async {
      expect(await hitsFor(tester, 'Mlich'), contains('Milch'));
    });

    testWidgets('K56: Äpfelmus does not find Äpfel (three letters more is '
        'more than one typo)', (tester) async {
      expect(await hitsFor(tester, 'Äpfelmus'), isNot(contains('Äpfel')));
    });

    testWidgets('K56: Qqtest does not find the favorite Test (two letters '
        'more is more than one typo)', (tester) async {
      await pumpTrayPage(tester, stored: [storedFavoriteOff('Test')]);

      await typeInTray(tester, 'Qqtest');

      expect(await collectTrayNames(tester), isNot(contains('Test')));
    });

    testWidgets('K56: hits found through a typo stand after the exact hits '
        'and before the tile "neu"', (tester) async {
      // "Banna" hits "Bananen" through one typo; no product has the name
      // "Banna", so the tile "neu" stands in the tray.
      final names = await hitsFor(tester, 'Banna');

      expect(names, contains('Bananen'));
      expect(names, contains('new'));
      expect(names.indexOf('Bananen'), lessThan(names.indexOf('new')));
      expect(names.last, 'new');
    });
  });

  group('K69: comma and OK add the first hit', () {
    testWidgets('K69: "Banane," puts Bananen on the list with quantity 1 at '
        'once; the input is empty', (tester) async {
      final app = await pumpTrayPage(tester);

      await typeInTray(tester, 'Banane,');

      final bananas = (await app.storedNamed('Bananen'))!;
      expect(bananas.quantity, 1);
      expect(await app.storedNamed('Banane'), isNull);
      expect(trayInputText(tester), isEmpty);
    });

    testWidgets('K69: "Banane, Gurke", then OK: both on the list, "Gurke" as '
        'the newest', (tester) async {
      final app = await pumpTrayPage(tester);

      await addInTray(tester, 'Banane, Gurke');

      expect(await app.storedNamed('Bananen'), isNotNull);
      expect(await app.storedNamed('Gurke'), isNotNull);
      expect(await app.storedNamed('Banane'), isNull);
      expect(homeNames(tester), ['Bananen', 'Gurke']);
    });

    testWidgets('K69: "Banane", then OK: Bananen, no entry "Banane"', (
      tester,
    ) async {
      final app = await pumpTrayPage(tester);

      await addInTray(tester, 'Banane');

      expect(await app.storedNamed('Bananen'), isNotNull);
      expect(await app.storedNamed('Banane'), isNull);
    });

    testWidgets('K69: "Zaubertrank", then OK: an own entry "Zaubertrank"', (
      tester,
    ) async {
      final app = await pumpTrayPage(tester);

      await addInTray(tester, 'Zaubertrank');

      expect((await app.storedNamed('Zaubertrank'))!.isOpen, isTrue);
    });

    testWidgets('K69: OK with an empty input adds nothing and the keyboard '
        'closes', (tester) async {
      final app = await pumpTrayPage(tester);
      expect(keyed('shopping_list_tray_input'), findsOneWidget);
      await tester.showKeyboard(keyed('shopping_list_tray_input'));
      expect(tester.testTextInput.isVisible, isTrue);

      await pressOkInTray(tester);

      expect(await app.stored(), isEmpty);
      expect(tester.testTextInput.isVisible, isFalse);
    });
  });

  group('K75: typing an item that is already on the list raises its '
      'quantity', () {
    testWidgets('K75: "Milch" with quantity 2: typing Milch and OK makes '
        '3; one entry; "Milchreis" is not on the list', (tester) async {
      final app = await pumpTrayPage(
        tester,
        stored: [
          storedEntry('Milch', quantity: 2, addedAt: hoursBefore(2)),
          storedFavoriteOff('Milchreis'),
        ],
      );

      await addInTray(tester, 'Milch');

      final milk = (await app.stored()).where((item) => item.name == 'Milch');
      expect(milk, hasLength(1));
      expect(milk.single.quantity, 3);
      expect((await app.storedNamed('Milchreis'))?.isOpen ?? false, isFalse);
    });

    testWidgets('K75: the same when the open entry has a brand', (
      tester,
    ) async {
      final app = await pumpTrayPage(
        tester,
        stored: [
          storedEntry(
            'Milch',
            brand: 'Weihenstephan',
            quantity: 2,
            addedAt: hoursBefore(2),
          ),
        ],
      );

      await addInTray(tester, 'Milch');

      final milk = (await app.stored()).where((item) => item.name == 'Milch');
      expect(milk, hasLength(1));
      expect(milk.single.quantity, 3);
    });
  });
}
