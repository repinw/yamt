import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import '../../../helpers/fake_item_icon_server.dart';
import 'icons_harness.dart';
import 'unified_look_harness.dart' show enterSelectionByLongPress;

// Source: K98, K99 and K100 in lib/features/inventory/CRITERIA.md (#967), with
// core widgets G1, G3 and G4. The fake icon server is the only server; its
// answers are part of the Given.
//
// Not driven here, because each needs a flow that belongs to another
// feature or to the product editor: K99 rows "created by hand",
// "barcode scan", "receipt line", "deleted item brought back",
// "Produkt wechseln" and "rest put back after eating"; K98 "an item without
// a name keeps the cutlery sign" and "a row in the Verlauf keeps its action
// sign" (the Verlauf row needs an event page); K100 "the name field of a
// new product". The row "a cooked meal, a Vorlage, AI estimate" waits for
// question Q1 of #967. Phone only: how the drawings look in rows and tiles.

final _answers = {
  'Basmatireis': 'reis',
  'Eier Freiland': 'ei',
  'Frischkäse': 'frischkaese',
};

List<InventoryItem> _threeFoods() => [
  food('reis', 'Basmatireis'),
  food('eier', 'Eier Freiland'),
  food('kaese', 'Frischkäse'),
];

void main() {
  group('K98: a Vorrat item without a picture shows the drawn icon', () {
    testWidgets('K98: its row in the list: the letter, then the icon of the '
        'answer, for all three foods', (tester) async {
      final server = FakeItemIconServer(answers: _answers)..hold();
      await pumpVorratWithIcons(tester, items: _threeFoods(), server: server);
      await pumpUntil(tester, () => server.askedNames.length >= 3);

      expectLetterOnly(rowOf('reis'), 'B');
      expectLetterOnly(rowOf('eier'), 'E');
      expectLetterOnly(rowOf('kaese'), 'F');

      server.release();
      await untilShown(tester, iconIn(rowOf('kaese'), 'frischkaese'));
      expectIconOnly(rowOf('reis'), 'reis');
      expectIconOnly(rowOf('eier'), 'ei');
      expectIconOnly(rowOf('kaese'), 'frischkaese');
    });

    testWidgets('K98: its tile in the Kacheln view', (tester) async {
      final server = FakeItemIconServer(answers: _answers);
      await pumpVorratWithIcons(tester, items: _threeFoods(), server: server);
      await switchViewMode(tester);
      expect(tileOf('reis'), findsOneWidget, reason: 'the Kacheln view');

      await untilShown(tester, iconIn(tileOf('reis'), 'reis'));
      expectIconOnly(tileOf('reis'), 'reis');
      expectIconOnly(tileOf('eier'), 'ei');
    });

    testWidgets('K98: the header of its eat page', (tester) async {
      final server = FakeItemIconServer(answers: _answers);
      await pumpVorratWithIcons(tester, items: _threeFoods(), server: server);
      await untilShown(tester, iconIn(rowOf('reis'), 'reis'));

      await tester.tap(rowOf('reis'));
      await settle(tester);

      expect(find.text('Basmatireis'), findsWidgets, reason: 'the eat page');
      expect(
        iconOnScreen('reis'),
        findsWidgets,
        reason: 'the header of the eat page shows the drawn icon',
      );
    });

    testWidgets('K98: its row among the ingredients of a combined meal', (
      tester,
    ) async {
      final server = FakeItemIconServer(answers: _answers);
      await pumpVorratWithIcons(tester, items: _threeFoods(), server: server);
      await untilShown(tester, iconIn(rowOf('reis'), 'reis'));

      await enterSelectionByLongPress(tester, 'reis');
      await tester.tap(rowOf('eier'));
      await settle(tester);
      await tester.tap(find.byIcon(Icons.check_rounded).first);
      await settle(tester);

      expect(find.text('Eier Freiland'), findsWidgets);
      expect(iconOnScreen('reis'), findsWidgets);
      expect(iconOnScreen('ei'), findsWidgets);
    });

    testWidgets('K98: an item with a product picture keeps the picture and '
        'is not asked', (tester) async {
      final server = FakeItemIconServer(answers: _answers);
      await pumpVorratWithIcons(
        tester,
        items: [
          food(
            'skyr',
            'Skyr',
            imageUrl: 'https://images.example.test/skyr.png',
          ),
          food('reis', 'Basmatireis'),
        ],
        server: server,
      );
      await untilShown(tester, iconIn(rowOf('reis'), 'reis'));
      await pumpForAsking(tester);

      expect(server.askedNames, ['Basmatireis']);
      expect(anyIconIn(rowOf('skyr')), findsNothing);
    });
  });

  group('K99: how a Vorrat item gets its icon', () {
    testWidgets('K99/G3: only the name of the product goes, not its brand, '
        'not its count', (tester) async {
      final milk = food(
        'milch',
        'Frische Bio-Alpenmilch 3,5 %',
      ).copyWith(brand: 'Berchtesgadener Land', quantity: 2);
      final server = FakeItemIconServer();
      await pumpVorratWithIcons(tester, items: [milk], server: server);
      await pumpUntil(tester, () => server.askedNames.isNotEmpty);

      expect(server.askedNames, ['Frische Bio-Alpenmilch 3,5 %']);
      expect(jsonDecode(server.posts.single.body), {
        'names': ['Frische Bio-Alpenmilch 3,5 %'],
      });
      expect(server.posts.single.url, FakeItemIconServer.address);
    });

    testWidgets('K99: a second "Hähnchenbrust" while the first one shows '
        '`haehnchen`: `haehnchen` at once, nothing is sent', (tester) async {
      final server = FakeItemIconServer(answers: {'Hähnchenbrust': 'hack'})
        ..hold();
      await pumpVorratWithIcons(
        tester,
        items: [
          withStoredIcon(food('a', 'Hähnchenbrust'), 'haehnchen'),
          food('b', 'Hähnchenbrust'),
        ],
        server: server,
      );

      expectIconOnly(rowOf('b'), 'haehnchen');
      await pumpForAsking(tester);
      expect(server.askedNames, isEmpty);
      server.release();
    });

    testWidgets('K99: items that existed before this version and have no '
        'icon are asked once, each name once', (tester) async {
      final server = FakeItemIconServer(answers: _answers);
      await pumpVorratWithIcons(
        tester,
        items: [..._threeFoods(), food('zwei', 'Basmatireis')],
        server: server,
      );
      await untilShown(tester, iconIn(rowOf('reis'), 'reis'));
      await pumpForAsking(tester);

      expect(server.askedNames.toSet(), _answers.keys.toSet());
      expect(server.askedNames, hasLength(3), reason: 'each name once');
    });
  });

  group('K100: an icon is never asked while I type', () {
    testWidgets('K100: typing "Joghurt" in the search of the Vorrat sends '
        'nothing', (tester) async {
      final server = FakeItemIconServer();
      await pumpVorratWithIcons(
        tester,
        items: [withStoredIcon(food('reis', 'Basmatireis'), 'reis')],
        server: server,
      );
      final field = find.byType(TextField);
      expect(field, findsWidgets, reason: 'the Vorrat page has its search');

      for (final text in ['J', 'Jo', 'Jogh', 'Joghurt']) {
        await tester.enterText(field.first, text);
        await settle(tester);
      }
      await pumpForAsking(tester);

      expect(server.askedNames, isEmpty);
    });
  });
}
