// Source: K122 and K123 of lib/features/shoppinglist/CRITERIA.md (issue #1068):
// typing in the tray and what a typed text becomes.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'acceptance_harness.dart';
import 'tray_harness.dart';

void main() {
  setUpAll(loadAppFonts);

  group('K122: typing in the tray', () {
    // The catalog has "Milch"; "Milchreis" is a favorite of the household.
    List<Map<String, dynamic>> stored() => [storedFavoriteOff('Milchreis')];

    testWidgets('K122: "Milch 2": the hits show as tiles in place of the '
        'three words, "Milch" first with a frame, "Milchreis" after it, '
        'without', (tester) async {
      await pumpTrayPage(tester, stored: stored());

      await typeInTray(tester, 'Milch 2');

      expect(keyed('shopping_list_tray_recent'), findsNothing);
      final names = await collectTrayNames(tester);
      expect(names.first, 'Milch');
      expect(names, contains('Milchreis'));
      expect(trayTileIsFramed('Milch'), isTrue);
      expect(trayTileIsFramed('Milchreis'), isFalse);
      expect(trayHintLine(tester), 'Mit OK auf die Liste: 2× Milch');
    });

    testWidgets('K122: OK puts "Milch" on the list with quantity 2, empties '
        'the input and keeps the keyboard open', (tester) async {
      final app = await pumpTrayPage(tester, stored: stored());
      await typeInTray(tester, 'Milch 2');

      await pressOkInTray(tester);

      final milk = (await app.storedNamed('Milch'))!;
      expect(milk.isOpen, isTrue);
      expect(milk.quantity, 2);
      expect((await app.storedNamed('Milchreis'))?.isOpen ?? false, isFalse);
      expect(trayInputText(tester), isEmpty);
      expect(tester.testTextInput.isVisible, isTrue);
      expect(
        keyed('shopping_list_tray_recent'),
        findsOneWidget,
        reason: 'when a hit is taken the tray shows its three words again',
      );
    });

    testWidgets('K122: a brand too long for its tile stands on one line and '
        'ends in "…" after a letter; a screen reader gets all of it', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpTrayPage(
        tester,
        stored: [
          storedEntry(
            'Toast',
            brand: 'Mestemacher',
            isFavorite: true,
            isArchived: true,
          ),
        ],
        width: 360,
        height: 780,
      );

      await typeInTray(tester, 'Toast');

      final brand = find.descendant(
        of: trayTile('Toast'),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is RichText && widget.text.toPlainText().startsWith('Me'),
        ),
      );
      final lines = paintedLines(tester, brand);
      expect(lines, hasLength(1), reason: '$lines');
      expect(lines.single, matches(RegExp(r'^Mest[a-z]*…$')));
      expect(find.bySemanticsLabel(RegExp('Mestemacher')), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('K122: the send button does the same as OK', (tester) async {
      final app = await pumpTrayPage(tester, stored: stored());
      await typeInTray(tester, 'Milch 2');

      await tapAndSettle(tester, keyed('shopping_list_tray_send'));

      expect((await app.storedNamed('Milch'))!.quantity, 2);
      expect(trayInputText(tester), isEmpty);
    });

    testWidgets('K122: a tap on the tile "Milchreis" puts it on the list with '
        'quantity 1 and empties the input', (tester) async {
      final app = await pumpTrayPage(tester, stored: stored());
      await typeInTray(tester, 'Milch');

      await tapAndSettle(tester, trayTile('Milchreis'));

      final rice = (await app.storedNamed('Milchreis'))!;
      expect(rice.isOpen, isTrue);
      expect(rice.quantity, 1);
      expect(trayInputText(tester), isEmpty);
    });

    group('the hint line names the framed tile', () {
      final rows = <(String, String)>[
        ('Milch', 'Mit OK auf die Liste: Milch'),
        ('Milch 2', 'Mit OK auf die Liste: 2× Milch'),
        ('Hackfleisch 500 g', 'Mit OK auf die Liste: Hackfleisch · 500 g'),
        ('Zaubertrank', 'Mit OK auf die Liste: Zaubertrank'),
      ];
      for (final (typed, hint) in rows) {
        testWidgets('K122: typed "$typed": "$hint"', (tester) async {
          await pumpTrayPage(tester);

          await typeInTray(tester, typed);

          expect(trayHintLine(tester), hint);
          expect(find.textContaining('Umrandet'), findsNothing);
        });
      }

      testWidgets('K122: "Zaubertrank" (no hit): the tile "neu" is framed', (
        tester,
      ) async {
        await pumpTrayPage(tester);

        await typeInTray(tester, 'Zaubertrank');

        expect(trayTile('new'), findsOneWidget);
        expect(trayTileIsFramed('new'), isTrue);
        expect(trayLines(tester, 'new'), contains('neu'));
      });
    });

    testWidgets('K122: a hint line too long for one line is cut with "…"', (
      tester,
    ) async {
      await pumpTrayPage(tester);

      await typeInTray(
        tester,
        'Zaubertrankmitsehrvielenzutatenundeinemsehrlangenfantasienamen 500 g',
      );

      final paragraph = find.descendant(
        of: keyed('shopping_list_tray_hint'),
        matching: find.byType(RichText),
      );
      expect(paintedLineCount(tester, paragraph.first), 1);
      expect(paintedLines(tester, paragraph.first).last, endsWith('…'));
    });

    testWidgets('K122: a hit that the frame does not mark is not taken by '
        'OK', (tester) async {
      final app = await pumpTrayPage(tester, stored: stored());
      await typeInTray(tester, 'Milch');

      await pressOkInTray(tester);

      expect((await app.storedNamed('Milchreis'))?.isOpen ?? false, isFalse);
      expect(await app.storedNamed('Milch'), isNotNull);
    });
  });

  group('K123: what a typed text becomes', () {
    // The catalog has "Bananen", "Gurke", "Milch", "Hackfleisch"; "Test"
    // stands under "Zuletzt verwendet".
    final stored = [
      storedTicked('Test', at: hoursBefore(30), isFavorite: true),
    ];

    final rows = <(String, String, int, String?)>[
      ('Milch', 'Milch', 1, null),
      ('2 Milch', 'Milch', 2, null),
      ('Milch 2', 'Milch', 2, null),
      ('3x Milch', 'Milch', 3, null),
      ('Hackfleisch 500 g', 'Hackfleisch', 1, '500 g'),
      ('500 g Hackfleisch', 'Hackfleisch', 1, '500 g'),
      ('Banane', 'Bananen', 1, null),
      ('Zaubertrank', 'Zaubertrank', 1, null),
      ('Qqtest 500 g', 'Qqtest', 1, '500 g'),
      // Changed 2026-12-23: an amount typed without a space. The last two are
      // guards that must stay green ("up" and "%" are no amount words).
      ('200g Hackfleisch', 'Hackfleisch', 1, '200 g'),
      ('Hackfleisch 200g', 'Hackfleisch', 1, '200 g'),
      ('Milch 1,5l', 'Milch', 1, '1,5 l'),
      ('2 Milch 500ml', 'Milch', 2, '500 ml'),
      ('7up', '7up', 1, null),
      ('Milch 3,5%', 'Milch 3,5%', 1, null),
    ];
    for (final (typed, name, quantity, note) in rows) {
      testWidgets('K123: "$typed", then OK: $name, $quantity'
          '${note == null ? '' : ', note "$note"'}', (tester) async {
        final app = await pumpTrayPage(tester, stored: stored);

        await addInTray(tester, typed);

        final entries = (await app.stored()).where((item) => item.isOpen);
        expect(entries, hasLength(1), reason: 'one entry on the list');
        expect(entries.single.name, name);
        expect(entries.single.quantity, quantity);
        expect(entries.single.note, note);
        expect(await app.storedNamed('Banane'), isNull);
      });
    }

    testWidgets('K123: "Banane, Gurke": Bananen, 1, and Gurke, 1', (
      tester,
    ) async {
      final app = await pumpTrayPage(tester, stored: stored);

      await addInTray(tester, 'Banane, Gurke');

      final open = [
        for (final item in await app.stored())
          if (item.isOpen) (item.name, item.quantity),
      ];
      expect(open, unorderedEquals([('Bananen', 1), ('Gurke', 1)]));
    });

    testWidgets('K123: typed "Qqtest 500 g": "Test" is no hit, only the tile '
        '"neu" shows, framed', (tester) async {
      await pumpTrayPage(
        tester,
        stored: [storedTicked('Test', at: hoursBefore(30), isFavorite: true)],
      );

      await typeInTray(tester, 'Qqtest 500 g');

      expect(await collectTrayNames(tester), ['new']);
      expect(trayTileIsFramed('new'), isTrue);
      expect(trayLines(tester, 'new'), contains('neu'));
    });

    testWidgets('K123: "Qqtest 500 g": "Test" stays under "Zuletzt verwendet" '
        'and is not on the list', (tester) async {
      final app = await pumpTrayPage(tester, stored: stored);

      await addInTray(tester, 'Qqtest 500 g');

      expect((await app.storedNamed('Test'))!.isOpen, isFalse);
      expect(homeNames(tester), ['Qqtest']);
      expect(trayTile('Test'), findsOneWidget);
    });

    group('another form of a catalog name is no new name', () {
      // The catalog has "Äpfel", "Apfelsaft", "Bananen".
      testWidgets('K123: "Apfel": "Äpfel" framed, "Apfelsaft"; no tile '
          '"Apfel" with "neu"; OK puts Äpfel, 1', (tester) async {
        final app = await pumpTrayPage(tester);

        await typeInTray(tester, 'Apfel');

        final names = await collectTrayNames(tester);
        expect(names.first, 'Äpfel');
        expect(trayTileIsFramed('Äpfel'), isTrue);
        expect(names, contains('Apfelsaft'));
        expect(names, isNot(contains('Apfel')));
        expect(names, isNot(contains('new')));
        await pressOkInTray(tester);
        final apples = (await app.storedNamed('Äpfel'))!;
        expect((apples.isOpen, apples.quantity), (true, 1));
      });

      testWidgets('K123: "Banane": "Bananen" framed; no tile "Banane" with '
          '"neu"; OK puts Bananen, 1', (tester) async {
        final app = await pumpTrayPage(tester);

        await typeInTray(tester, 'Banane');

        final names = await collectTrayNames(tester);
        expect(names.first, 'Bananen');
        expect(trayTileIsFramed('Bananen'), isTrue);
        expect(names, isNot(contains('Banane')));
        expect(names, isNot(contains('new')));
        await pressOkInTray(tester);
        expect((await app.storedNamed('Bananen'))!.quantity, 1);
      });

      testWidgets('K123: "Apfe": "Apfelsaft" is framed (word start, K27), '
          'last the tile "neu"', (tester) async {
        await pumpTrayPage(tester);

        await typeInTray(tester, 'Apfe');

        expect(trayTileIsFramed('Apfelsaft'), isTrue);
      });

      testWidgets('K123: "Äpfelmus": no hit ("Äpfel" is three letters off), '
          'only the tile "neu", framed; OK puts Äpfelmus, 1', (tester) async {
        final app = await pumpTrayPage(tester);

        await typeInTray(tester, 'Äpfelmus');

        expect(await collectTrayNames(tester), ['new']);
        expect(trayTileIsFramed('new'), isTrue);
        await pressOkInTray(tester);
        final mus = (await app.storedNamed('Äpfelmus'))!;
        expect((mus.isOpen, mus.quantity), (true, 1));
        expect(await app.storedNamed('Äpfel'), isNull);
      });

      for (final typed in ['Apfe', 'Äpfelmus']) {
        testWidgets('K123: "$typed": the hits, and last the tile "neu"', (
          tester,
        ) async {
          await pumpTrayPage(tester);

          await typeInTray(tester, typed);

          final names = await collectTrayNames(tester);
          expect(names.last, 'new');
          expect(trayLines(tester, 'new'), contains('neu'));
        });
      }
    });
  });
}
