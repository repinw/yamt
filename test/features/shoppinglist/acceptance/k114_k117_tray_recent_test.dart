// Source: K114 to K117 of lib/features/shoppinglist/CRITERIA.md (issue #1068):
// the tray at the foot of "Zuhause" and its word "Zuletzt verwendet".
// Not tested (phone only): the look of the tray, the handle and the picked
// word (K114); how pale the names of the tiles look (K115).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'acceptance_harness.dart';
import 'tray_harness.dart';

void main() {
  setUpAll(loadAppFonts);

  group('K114: the tray at the foot of "Zuhause"', () {
    testWidgets('K114: handle, input with its hint, import button, the three '
        'words and the tiles', (tester) async {
      await pumpTrayPage(
        tester,
        stored: [
          storedEntry('Eier', addedAt: hoursBefore(5)),
          storedTicked('Brot', at: hoursBefore(3)),
          storedTicked('Milch', at: hoursBefore(2)),
        ],
      );

      expect(keyed('shopping_list_tray'), findsOneWidget);
      expect(keyed('shopping_list_tray_handle'), findsOneWidget);
      expect(keyed('shopping_list_tray_input'), findsOneWidget);
      expect(
        find.descendant(
          of: keyed('shopping_list_tray'),
          matching: find.text('Was fehlt? z. B. Hack 500 g'),
        ),
        findsOneWidget,
        reason: 'the input has its hint',
      );
      expect(keyed('shopping_list_import_button'), findsOneWidget);
      expect(
        paragraphTexts(tester, keyed('shopping_list_tray_recent')).join(),
        'Zuletzt verwendet',
      );
      expect(
        paragraphTexts(tester, keyed('shopping_list_tray_favorites')).join(),
        'Favoriten',
      );
      expect(
        paragraphTexts(tester, keyed('shopping_list_tray_stock')).join(),
        'Geht aus',
      );
      expect(trayNames(tester), [
        'Milch',
        'Brot',
      ], reason: '"Zuletzt verwendet" is picked and shows its tiles');
      expect(find.text('Artikel hinzufügen'), findsNothing);
      expect(
        textWords('Import'),
        findsNothing,
        reason: 'no Import in the head',
      );
    });

    testWidgets('K114: the import button opens "Liste importieren"', (
      tester,
    ) async {
      await pumpTrayPage(tester);

      await tapAndSettle(tester, keyed('shopping_list_import_button'));

      expect(textWords('Liste importieren'), findsWidgets);
    });

    testWidgets('K114: typing a letter turns the button into the send button '
        'and the words into the hint line', (tester) async {
      await pumpTrayPage(tester);

      await typeInTray(tester, 'M');

      expect(keyed('shopping_list_tray_send'), findsOneWidget);
      expect(keyed('shopping_list_import_button'), findsNothing);
      expect(keyed('shopping_list_tray_recent'), findsNothing);
      expect(keyed('shopping_list_tray_favorites'), findsNothing);
      expect(keyed('shopping_list_tray_stock'), findsNothing);
      expect(keyed('shopping_list_tray_hint'), findsOneWidget);
    });

    testWidgets('K114: on "Im Laden" there is no tray', (tester) async {
      await pumpTrayPage(tester, stored: [storedEntry('Eier')]);

      await showShop(tester);

      expect(shopRow('Eier'), findsOneWidget, reason: 'the side "Im Laden"');
      expect(keyed('shopping_list_tray'), findsNothing);
      expect(keyed('shopping_list_tray_input'), findsNothing);
    });
  });

  group('K115: "Zuletzt verwendet"', () {
    final suggestions = AsyncData([
      nearlyEmpty('Butter'),
      usedUp('Skyr'),
      usedUp('Quark'),
      usedUp('Eier'),
    ]);

    // "Brot", then "Milch" were ticked; "Quark" earlier; "Eier" is open.
    List<Map<String, dynamic>> stored() => [
      storedEntry('Eier', addedAt: hoursBefore(10)),
      storedTicked(
        'Quark',
        at: acceptanceNow.subtract(const Duration(days: 250)),
      ),
      storedTicked('Brot', at: hoursBefore(3), quantity: 3, note: '500 g'),
      storedTicked('Milch', at: hoursBefore(2)),
    ];

    testWidgets('K115: the tiles stand Milch, Brot, Quark, Skyr, Butter', (
      tester,
    ) async {
      await pumpTrayPage(tester, stored: stored(), suggestions: suggestions);

      expect(trayNames(tester), ['Milch', 'Brot', 'Quark', 'Skyr', 'Butter']);
    });

    testWidgets('K115: used up Vorrat items say "Leer", nearly empty ones '
        '"Fast leer"', (tester) async {
      await pumpTrayPage(tester, stored: stored(), suggestions: suggestions);

      expect(trayLines(tester, 'Skyr'), ['Leer']);
      expect(trayLines(tester, 'Butter'), ['Fast leer']);
    });

    testWidgets('K115: a name that is ticked and runs out shows once, as a '
        'ticked entry, without "Leer"', (tester) async {
      await pumpTrayPage(tester, stored: stored(), suggestions: suggestions);

      expect(trayTile('Quark'), findsOneWidget);
      expect(trayLines(tester, 'Quark'), isEmpty);
    });

    testWidgets('K115: a name that is on the list shows not at all', (
      tester,
    ) async {
      await pumpTrayPage(tester, stored: stored(), suggestions: suggestions);

      expect(trayTile('Milch'), findsOneWidget);
      expect(trayTile('Eier'), findsNothing);
    });

    testWidgets('K115: an entry ticked many months ago still shows', (
      tester,
    ) async {
      await pumpTrayPage(tester, stored: stored(), suggestions: suggestions);

      expect(trayTile('Quark'), findsOneWidget);
    });

    testWidgets('K115: ticked entries show no amount and no note', (
      tester,
    ) async {
      await pumpTrayPage(tester, stored: stored(), suggestions: suggestions);

      expect(trayLines(tester, 'Brot'), isEmpty, reason: '3 × 500 g is gone');
    });

    testWidgets('K115: the pictures of the tiles show in full color, ticked '
        'entries and Vorrat items alike', (tester) async {
      await pumpTrayPage(tester, stored: stored(), suggestions: suggestions);

      for (final name in ['Milch', 'Brot', 'Quark', 'Skyr', 'Butter']) {
        expect(trayPictureInFullColor(tester, name), isTrue, reason: name);
      }
    });

    testWidgets('K118: the pictures of the tiles under "Geht aus" show in '
        'full color', (tester) async {
      await pumpTrayPage(tester, stored: stored(), suggestions: suggestions);

      await pickTrayWord(tester, TrayWord.stock);

      for (final name in ['Skyr', 'Butter']) {
        expect(trayPictureInFullColor(tester, name), isTrue, reason: name);
      }
    });

    testWidgets('K115: a tile reads "Leer" without "Aufgebraucht"', (
      tester,
    ) async {
      await pumpTrayPage(tester, stored: stored(), suggestions: suggestions);

      expect(trayTile('Skyr'), findsOneWidget);
      expect(find.textContaining('Aufgebraucht'), findsNothing);
    });

    testWidgets('K115: with nothing there the text says so', (tester) async {
      await pumpTrayPage(tester, stored: [storedEntry('Eier')]);

      expect(find.text('Was du abhakst, liegt danach hier.'), findsOneWidget);
    });

    testWidgets('K115: a ticked entry with a standing order stays under '
        '"Zuletzt verwendet" until its date, then it is back on the list as '
        'the newest with the amount of the standing order', (tester) async {
      final due = acceptanceNow.add(const Duration(days: 3));
      final app = await pumpTrayPage(
        tester,
        stored: [
          storedEntry('Milch', addedAt: hoursBefore(5)),
          storedTicked(
            'Butter',
            at: hoursBefore(2),
            repeatEveryDays: 7,
            repeatQuantity: 2,
            nextDueDate: due,
          ),
        ],
      );
      expect(trayTile('Butter'), findsOneWidget);
      expect(homeNames(tester), ['Milch']);

      app.clock.advance(const Duration(days: 4));
      await app.leaveAndReopen(tester);

      expect(homeNames(tester), ['Milch', 'Butter']);
      expect(trayTile('Butter'), findsNothing);
      expect((await app.storedNamed('Butter'))!.quantity, 2);
    });
  });

  group('K116: the tray shows 40 tiles until I unfold it', () {
    List<Map<String, dynamic>> ticked(int count) => [
      for (var i = 1; i <= count; i++)
        storedTicked(
          'Zutat ${i.toString().padLeft(3, '0')}',
          at: hoursBefore(1000 - i),
        ),
    ];

    testWidgets('K116: 116 tiles: 40 show with "Alle 116"; a tap shows all '
        'and the word reads "Weniger"; a tap folds again', (tester) async {
      await pumpTrayPage(tester, stored: ticked(116));
      expect(trayMoreWord(tester), 'Alle 116');
      expect(await collectTrayNames(tester), hasLength(40));

      await tapAndSettle(tester, keyed('shopping_list_tray_more'));
      expect(trayMoreWord(tester), 'Weniger');
      expect(await collectTrayNames(tester), hasLength(116));

      await tester.ensureVisible(keyed('shopping_list_tray_more'));
      await tapAndSettle(tester, keyed('shopping_list_tray_more'));
      expect(trayMoreWord(tester), 'Alle 116');
      expect(await collectTrayNames(tester), hasLength(40));
    });

    testWidgets('K116: 40 tiles show 40 tiles and no "Alle"', (tester) async {
      await pumpTrayPage(tester, stored: ticked(40));

      expect(trayMoreWord(tester), isNull);
      expect(await collectTrayNames(tester), hasLength(40));
    });

    testWidgets('K116: 41 tiles show 40 tiles and "Alle 41"', (tester) async {
      await pumpTrayPage(tester, stored: ticked(41));

      expect(trayMoreWord(tester), 'Alle 41');
      expect(await collectTrayNames(tester), hasLength(40));
    });

    testWidgets('K116: the same for "Favoriten"', (tester) async {
      await pumpTrayPage(
        tester,
        stored: [
          for (var i = 1; i <= 41; i++)
            storedFavoriteOff('Fav ${i.toString().padLeft(3, '0')}'),
        ],
      );
      await pickTrayWord(tester, TrayWord.favorites);

      expect(trayMoreWord(tester), 'Alle 41');
      expect(await collectTrayNames(tester), hasLength(40));
    });

    testWidgets('K116: the same for "Geht aus"', (tester) async {
      await pumpTrayPage(
        tester,
        suggestions: AsyncData([
          for (var i = 1; i <= 41; i++)
            usedUp('Vorrat ${i.toString().padLeft(3, '0')}'),
        ]),
      );
      await pickTrayWord(tester, TrayWord.stock);

      expect(trayMoreWord(tester), 'Alle 41');
      expect(await collectTrayNames(tester), hasLength(40));
    });

    testWidgets('K116: picking another word folds the tray again', (
      tester,
    ) async {
      await pumpTrayPage(
        tester,
        stored: [
          ...ticked(45),
          for (var i = 1; i <= 45; i++)
            storedFavoriteOff('Fav ${i.toString().padLeft(3, '0')}'),
        ],
      );
      await tapAndSettle(tester, keyed('shopping_list_tray_more'));
      expect(trayMoreWord(tester), 'Weniger');

      await pickTrayWord(tester, TrayWord.favorites);

      expect(trayMoreWord(tester), 'Alle 45');
      expect(await collectTrayNames(tester), hasLength(40));
    });

    testWidgets('K116: while something is typed all hits show and there is '
        'no "Alle"', (tester) async {
      await pumpTrayPage(tester, stored: ticked(45));

      await typeInTray(tester, 'Zutat');

      expect(trayMoreWord(tester), isNull);
      final names = await collectTrayNames(tester);
      expect(names.where((name) => name.startsWith('Zutat ')), hasLength(45));
    });
  });

  group('K117: a tap under "Zuletzt verwendet" puts the entry back, fresh', () {
    const url = 'https://images.example.test/kidneybohnen.jpg';

    List<Map<String, dynamic>> stored() => [
      storedEntry('Milch', addedAt: hoursBefore(8)),
      storedTicked(
        'Kidneybohnen',
        at: hoursBefore(2),
        brand: 'Kaufland',
        quantity: 2,
        note: '400 g',
        recipes: ['Chili con Carne'],
        plannedFor: fridayDinner,
        stockItemId: 'beans',
        imageUrl: url,
      ),
    ];

    testWidgets('K117: it is open as the newest entry with quantity 1, no '
        'note, no plan, no recipe, the brand and the same image', (
      tester,
    ) async {
      final app = await pumpTrayPage(tester, stored: stored());

      await tapAndSettle(tester, trayTile('Kidneybohnen'));

      expect(homeNames(tester), ['Milch', 'Kidneybohnen']);
      final beans = (await app.storedNamed('Kidneybohnen'))!;
      expect(beans.isOpen, isTrue);
      expect(beans.quantity, 1);
      expect(beans.note, isNull);
      expect(beans.plannedFor, isNull);
      expect(beans.brand, 'Kaufland');
      expect(beans.stock?.imageUrl, url);
      expect(
        (beans.toJson()['recipes'] as List<Object?>?) ?? const [],
        isEmpty,
      );
      expect(imageIn(homeTile('Kidneybohnen'), url), findsWidgets);
      expect(homeLines(tester, 'Kidneybohnen'), isEmpty);
    });

    testWidgets('K117: its tile is gone from "Zuletzt verwendet"', (
      tester,
    ) async {
      await pumpTrayPage(tester, stored: stored());

      await tapAndSettle(tester, trayTile('Kidneybohnen'));

      expect(trayTile('Kidneybohnen'), findsNothing);
    });

    testWidgets('K117: it lands on the list it was on before (private)', (
      tester,
    ) async {
      final app = await pumpTrayPage(
        tester,
        members: 2,
        privateStored: [storedTicked('Deo', at: hoursBefore(2))],
      );
      await tapAndSettle(tester, keyed('shopping_list_scope_private'));

      await tapAndSettle(tester, trayTile('Deo'));

      final deo = (await app.storedNamed('Deo'))!;
      expect(deo.isOpen, isTrue);
      expect(deo.isPrivate, isTrue);
    });

    testWidgets('K117: ticked again later it stands first under "Zuletzt '
        'verwendet" again', (tester) async {
      final app = await pumpTrayPage(tester, stored: stored());
      await tapAndSettle(tester, trayTile('Kidneybohnen'));
      app.clock.advance(const Duration(hours: 1));

      await showShop(tester);
      await tickOff(tester, 'Kidneybohnen');
      await showHome(tester);

      expect(trayNames(tester).first, 'Kidneybohnen');
    });
  });
}
