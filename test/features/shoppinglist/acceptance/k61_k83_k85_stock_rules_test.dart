// Source: K61, K83 and K85 of lib/features/shoppinglist/CRITERIA.md as changed
// on 2026-12-22 (issue #1068): "Geht aus" and "Zuletzt verwendet" in place of
// the tab "Vorschläge" and the menu of the empty add line.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'acceptance_harness.dart';
import 'tray_harness.dart';

void main() {
  setUpAll(loadAppFonts);

  Future<void> expectNoTile(WidgetTester tester, String name) async {
    for (final word in [TrayWord.stock, TrayWord.recent]) {
      await pickTrayWord(tester, word);
      expect(
        trayTile(name),
        findsNothing,
        reason: 'no tile "$name" under ${word.name}',
      );
    }
  }

  group('K61: the app never puts a Vorrat item on the list by itself', () {
    testWidgets('K61: "Skyr" stands under "Geht aus" and "Zuletzt '
        'verwendet", not on the list', (tester) async {
      final app = await pumpTrayPage(
        tester,
        stored: [storedEntry('Milch', addedAt: hoursBefore(2))],
        suggestions: AsyncData([usedUp('Skyr')]),
      );
      await settle(tester);

      expect(await app.storedNamed('Skyr'), isNull);
      expect(homeTile('Skyr'), findsNothing);
      expect(trayTile('Skyr'), findsOneWidget, reason: '"Zuletzt verwendet"');
      await pickTrayWord(tester, TrayWord.stock);
      expect(trayTile('Skyr'), findsOneWidget);
      expect(await app.storedNamed('Skyr'), isNull);
    });
  });

  group('K83: the tray leaves out what is on the list in any brand', () {
    // 40 other used up items, so that a tile counted by mistake shows as
    // "Alle 41".
    final others = [
      for (var i = 1; i <= 40; i++)
        usedUp('Vorrat ${i.toString().padLeft(2, '0')}'),
    ];

    testWidgets('K83: "Räucherlachs" of two brands is used up, a third brand '
        'is open on the list: no tile, no count', (tester) async {
      await pumpTrayPage(
        tester,
        stored: [
          storedEntry(
            'Räucherlachs',
            brand: 'Marke C',
            addedAt: hoursBefore(2),
          ),
        ],
        suggestions: AsyncData([
          usedUp('Räucherlachs', brand: 'Marke A'),
          usedUp('Räucherlachs', brand: 'Marke B'),
          ...others,
        ]),
      );

      await expectNoTile(tester, 'Räucherlachs');
      expect(trayMoreWord(tester), isNull, reason: 'it counts 40, not 41');
    });

    testWidgets('K83: "Räucherlachs" without a brand is on the list: the '
        'same', (tester) async {
      await pumpTrayPage(
        tester,
        stored: [storedEntry('Räucherlachs', addedAt: hoursBefore(2))],
        suggestions: AsyncData([
          usedUp('Räucherlachs', brand: 'Marke A'),
          usedUp('Räucherlachs', brand: 'Marke B'),
          ...others,
        ]),
      );

      await expectNoTile(tester, 'Räucherlachs');
      expect(trayMoreWord(tester), isNull);
    });

    testWidgets('K83: a planned meal needs "Räucherlachs" too: no plan need '
        'under "Geht aus"', (tester) async {
      await pumpTrayPage(
        tester,
        stored: [storedEntry('Räucherlachs', addedAt: hoursBefore(2))],
        suggestions: AsyncData([
          planNeed('Räucherlachs', wednesdayBreakfast),
          usedUp('Räucherlachs', brand: 'Marke A'),
        ]),
      );

      await pickTrayWord(tester, TrayWord.stock);

      expect(trayTile('Räucherlachs'), findsNothing);
    });

    testWidgets('K83: "Favoriten" is the exception: a favorite on the list '
        'stays there with a check', (tester) async {
      await pumpTrayPage(
        tester,
        stored: [
          storedEntry(
            'Räucherlachs',
            isFavorite: true,
            addedAt: hoursBefore(2),
          ),
        ],
      );

      await pickTrayWord(tester, TrayWord.favorites);

      expect(trayTile('Räucherlachs'), findsOneWidget);
      expect(trayCheck('Räucherlachs'), findsOneWidget);
    });
  });

  group('K85: typed hits and the tray decide "on the list" by the name', () {
    final suggestions = AsyncData([
      usedUp('Milch', brand: 'Weihenstephan'),
      usedUp('Skyr', brand: 'Ehrmann'),
    ]);

    testWidgets('K85: "Milch" by Alpro is open: tile "Skyr" shows, no tile '
        '"Milch" in any brand', (tester) async {
      await pumpTrayPage(
        tester,
        stored: [storedEntry('Milch', brand: 'Alpro', addedAt: hoursBefore(2))],
        suggestions: suggestions,
      );

      await pickTrayWord(tester, TrayWord.recent);
      expect(trayTile('Skyr'), findsOneWidget);
      await pickTrayWord(tester, TrayWord.stock);
      expect(trayTile('Skyr'), findsOneWidget);
      await expectNoTile(tester, 'Milch');
    });

    testWidgets('K85: "Milch" without a brand is open: the same', (
      tester,
    ) async {
      await pumpTrayPage(
        tester,
        stored: [storedEntry('Milch', addedAt: hoursBefore(2))],
        suggestions: suggestions,
      );

      await pickTrayWord(tester, TrayWord.recent);
      expect(trayTile('Skyr'), findsOneWidget);
      await pickTrayWord(tester, TrayWord.stock);
      expect(trayTile('Skyr'), findsOneWidget);
      await expectNoTile(tester, 'Milch');
    });
  });
}
