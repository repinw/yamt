// B26, B27: three switch buttons choose the row; a card in the row.
// The kcal bar of B25 is left out: the kcal text stays in the value line of
// the card, as it is in the rows today.
//
// Red for the right reason today: the page has no switch buttons and no row
// of cards.
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/look_text_checks.dart';
import 'acceptance_harness.dart';
import 'list_harness.dart';

DateTime _at(int day, [int hour = 12]) => DateTime.utc(2026, 12, day, hour);

const _long = 'Hack-Spitzkohl-Pfanne mit Reis und gerösteten Zwiebeln';

Future<CookbookAcceptance> _kochbuch(WidgetTester tester) async {
  final app = await CookbookAcceptance.open(
    recipes: [
      listRecipe(
        'sha',
        'Shakshuka',
        kcal: 324,
        fat: 21,
        carbs: 16,
        protein: 19,
      ),
      listRecipe('lin', 'Linsensuppe', kcal: 466, pinned: true),
      listRecipe('oat', 'Overnight Oats', kcal: 403),
      listRecipe('han', _long, kcal: 520, pinned: true),
      listVorlage('por', 'Porridge'),
    ],
  );
  app.listOptions();
  await app.seedLastCooks(tester, [
    lastCookOf(
      'sha',
      cookedAt: _at(22, 18),
      kcal: 351,
      fat: 22,
      carbs: 17,
      protein: 22,
    ),
    lastCookOf('oat', cookedAt: _at(21), kcal: 403),
    lastCookOf('lin', cookedAt: _at(20), kcal: 466),
    lastCookOf('han', cookedAt: _at(19), kcal: 520),
  ]);
  return app;
}

void main() {
  group('B26 three switch buttons', () {
    testWidgets('B26: the page starts with "Zuletzt gekocht" chosen; exactly '
        'one button is chosen at any time; the chosen one again changes '
        'nothing', (tester) async {
      final handle = tester.ensureSemantics();
      final app = await _kochbuch(tester);
      await app.start(tester);

      void expectChosen(CardRow chosen) {
        for (final row in CardRow.values) {
          expect(
            app.isChosen(tester, row),
            row == chosen,
            reason: '"${row.label}" chosen: ${row == chosen}',
          );
        }
      }

      expectChosen(CardRow.recent);
      final cards = await app.cardIds(tester);
      expect(cards, ['sha', 'oat', 'lin', 'han']);
      await app.chooseRow(tester, CardRow.favourites);
      expectChosen(CardRow.favourites);
      await app.chooseRow(tester, CardRow.templates);
      expectChosen(CardRow.templates);
      await app.chooseRow(tester, CardRow.recent);
      expectChosen(CardRow.recent);
      expect(await app.cardIds(tester), cards);

      await app.chooseRow(tester, CardRow.recent);

      expectChosen(CardRow.recent);
      expect(await app.cardIds(tester), cards, reason: 'the same row');
      handle.dispose();
    });

    testWidgets('B26: each button shows its row: "Favoriten" the favourites, '
        '"Vorlagen" the tile and the Vorlagen', (tester) async {
      final app = await _kochbuch(tester);
      await app.start(tester);

      await app.chooseRow(tester, CardRow.favourites);
      expect(await app.cardIds(tester), ['han', 'lin']);
      expect(find.byKey(ListKeys.newTemplate), findsNothing);

      await app.chooseRow(tester, CardRow.templates);
      expect(await app.cardIds(tester), ['por']);
      expect(find.byKey(ListKeys.newTemplate), findsOneWidget);
    });

    testWidgets('B26: switching does not change the list "Alle Rezepte"', (
      tester,
    ) async {
      final app = await _kochbuch(tester);
      await app.start(tester);
      const ids = ['sha', 'lin', 'oat', 'han'];
      final before = app.rowIds(tester, ids);
      final headingBefore = tester.getTopLeft(find.text('Alle Rezepte'));
      expect(before, hasLength(4));

      for (final row in [
        CardRow.favourites,
        CardRow.templates,
        CardRow.recent,
      ]) {
        await app.chooseRow(tester, row);
        expect(app.rowIds(tester, ids), before, reason: 'after "${row.label}"');
        expect(
          tester.getTopLeft(find.text('Alle Rezepte')),
          headingBefore,
          reason: 'the heading does not jump',
        );
      }
    });
  });

  group('B27 a card in the row', () {
    testWidgets('B27: a card has the picture at the left, the name at the '
        'right and the values under it; no heart', (tester) async {
      final app = await _kochbuch(tester);
      await app.start(tester);

      final card = find.byKey(ListKeys.card('sha'));
      final picture = find.descendant(
        of: card,
        matching: find.byKey(ListKeys.cardPicture('sha')),
      );
      final name = nameOf('Shakshuka', within: card);
      expect(picture, findsOneWidget);
      expect(name, findsOneWidget);
      expect(
        tester.getRect(picture).right,
        lessThanOrEqualTo(tester.getRect(name).left),
        reason: 'the picture stands left of the name',
      );
      final values = valuesIn(tester, card, 'the card of "Shakshuka"');
      expect(values.kcalText, '351 kcal', reason: 'last cooking, no "≈"');
      expect((values.fat, values.carbs, values.protein), ('22', '17', '22'));
      expect(
        find.descendant(
          of: card,
          matching: find.byKey(ListKeys.rowHeart('sha')),
        ),
        findsNothing,
        reason: 'a card has no heart',
      );
      expect(
        find.descendant(of: card, matching: find.textContaining('fehl')),
        findsNothing,
      );
      expect(
        find.descendant(of: card, matching: find.text('Alles da')),
        findsNothing,
      );
    });

    testWidgets('B27: a recipe card shows its name in full over as many '
        'lines as it needs', (tester) async {
      await loadRealFonts();
      final app = await _kochbuch(tester);
      await app.start(tester);
      await app.chooseRow(tester, CardRow.favourites);

      final name = nameOf(_long, within: find.byKey(ListKeys.card('han')));
      expectShownInFull(tester, name);
    });

    testWidgets('B27: the cards of one row are all as high as the highest; '
        'the first starts at the page margin; the next peeks in at the right '
        'edge', (tester) async {
      await loadRealFonts();
      final app = await _kochbuch(tester);
      // Four cards of 264 and more: the fourth reaches over the screen edge.
      await app.start(tester);
      await app.chooseRow(tester, CardRow.favourites);
      await app.chooseRow(tester, CardRow.recent);

      final heights = {
        for (final id in ['sha', 'oat', 'lin', 'han'])
          id: tester.getSize(find.byKey(ListKeys.card(id))).height,
      };
      expect(
        heights.values.toSet(),
        hasLength(1),
        reason: 'as high as the highest: $heights',
      );
      final first = tester.getRect(find.byKey(ListKeys.card('sha')));
      expect(
        first.left,
        tester.getTopLeft(find.text('Alle Rezepte')).dx,
        reason: 'the first card starts at the left margin',
      );
      final screen =
          tester.view.physicalSize.width / tester.view.devicePixelRatio;
      final peeking = [
        for (final id in ['oat', 'lin', 'han'])
          tester.getRect(find.byKey(ListKeys.card(id))),
      ].where((r) => r.left < screen && r.right > screen);
      expect(peeking, isNotEmpty, reason: 'the next card starts on screen');
    });

    testWidgets('B27: a long recipe name makes the cards of its row taller', (
      tester,
    ) async {
      await loadRealFonts();
      final app = await CookbookAcceptance.open(
        recipes: [
          listRecipe(
            'sha',
            'Hack-Spitzkohl-Pfanne mit Reis, gerösteten Zwiebeln, '
                'Joghurt-Minz-Soße und knusprigen Kichererbsen aus dem Ofen',
            kcal: 324,
          ),
        ],
      );
      app.listOptions();
      await app.seedLastCooks(tester, [
        lastCookOf('sha', cookedAt: _at(22, 18), kcal: 351),
      ]);
      await app.start(tester);
      final tall = tester.getSize(find.byKey(ListKeys.card('sha'))).height;
      final shortApp = await CookbookAcceptance.open(
        recipes: [listRecipe('sha', 'Shakshuka', kcal: 324)],
      );
      shortApp.listOptions();
      await shortApp.seedLastCooks(tester, [
        lastCookOf('sha', cookedAt: _at(22, 18), kcal: 351),
      ]);
      await shortApp.start(tester);
      final small = tester.getSize(find.byKey(ListKeys.card('sha'))).height;

      expect(tall, greaterThan(small));
    });

    // The height is that of the highest card of the three rows, at least the
    // picture's height (B27, B31: the heading stays where it is).
    testWidgets('B27: a very long name of a recipe that is in no row does '
        'not raise the cards', (tester) async {
      final app = await CookbookAcceptance.open(
        recipes: [
          listRecipe('sha', 'Shakshuka', kcal: 324),
          listRecipe('lin', 'Linsensuppe', kcal: 466),
        ],
      );
      app.listOptions();
      await app.seedLastCooks(tester, [
        lastCookOf('sha', cookedAt: _at(22, 18), kcal: 351),
      ]);
      await app.start(tester);
      final plain = tester.getSize(find.byKey(ListKeys.card('sha'))).height;
      final headingAt = tester.getTopLeft(find.text('Alle Rezepte')).dy;

      final withLong = await CookbookAcceptance.open(
        recipes: [
          listRecipe('sha', 'Shakshuka', kcal: 324),
          listRecipe('lin', 'Linsensuppe', kcal: 466),
          listRecipe('long', '$_long mit $_long und $_long', kcal: 500),
        ],
      );
      withLong.listOptions();
      await withLong.seedLastCooks(tester, [
        lastCookOf('sha', cookedAt: _at(22, 18), kcal: 351),
      ]);
      await withLong.start(tester);

      expect(
        tester.getSize(find.byKey(ListKeys.card('sha'))).height,
        plain,
        reason: 'the long name is in no row (never cooked, no heart)',
      );
      expect(find.byKey(ListKeys.card('long')), findsNothing);
      expect(
        tester.getTopLeft(find.text('Alle Rezepte')).dy,
        headingAt,
        reason: 'the list starts where it did',
      );
    });

    testWidgets('B27: the cards of every row are as high as the highest card '
        'of the three rows, so "Alle Rezepte" keeps its place', (tester) async {
      final app = await CookbookAcceptance.open(
        recipes: [
          listRecipe('sha', 'Shakshuka', kcal: 324),
          listRecipe('han', _long, kcal: 520, pinned: true),
          listVorlage('por', 'Porridge'),
        ],
      );
      app.listOptions();
      await app.seedLastCooks(tester, [
        lastCookOf('sha', cookedAt: _at(22, 18), kcal: 351),
      ]);
      await app.start(tester);
      final heading = tester.getTopLeft(find.text('Alle Rezepte'));
      final recent = tester.getSize(find.byKey(ListKeys.card('sha'))).height;

      await app.chooseRow(tester, CardRow.favourites);
      final favourite = tester.getSize(find.byKey(ListKeys.card('han'))).height;
      await app.chooseRow(tester, CardRow.templates);
      final vorlage = tester.getSize(find.byKey(ListKeys.card('por'))).height;

      final highest = [
        recent,
        favourite,
        vorlage,
      ].reduce((a, b) => a > b ? a : b);
      expect(
        [recent, favourite, vorlage],
        everyElement(highest),
        reason: 'recent $recent, favourite $favourite, Vorlage $vorlage',
      );
      for (final row in [
        CardRow.recent,
        CardRow.favourites,
        CardRow.templates,
      ]) {
        await app.chooseRow(tester, row);
        expect(
          tester.getTopLeft(find.text('Alle Rezepte')),
          heading,
          reason: 'after "${row.label}"',
        );
      }
    });

    testWidgets('B27: a card is at least as high as its picture', (
      tester,
    ) async {
      final app = await CookbookAcceptance.open(
        recipes: [listRecipe('sha', 'Shakshuka', kcal: 324)],
      );
      app.listOptions();
      await app.seedLastCooks(tester, [
        lastCookOf('sha', cookedAt: _at(22, 18), kcal: 351),
      ]);
      await app.start(tester);

      expect(
        tester.getSize(find.byKey(ListKeys.card('sha'))).height,
        greaterThanOrEqualTo(
          tester.getSize(find.byKey(ListKeys.cardPicture('sha'))).height,
        ),
      );
    });

    testWidgets('B27: a Vorlage card shows the picture, the name, F K E', (
      tester,
    ) async {
      final app = await _kochbuch(tester);
      await app.start(tester);
      await app.chooseRow(tester, CardRow.templates);

      final card = find.byKey(ListKeys.card('por'));
      expect(
        find.descendant(
          of: card,
          matching: find.byKey(ListKeys.cardPicture('por')),
        ),
        findsOneWidget,
      );
      final values = valuesIn(tester, card, 'the card of "Porridge"');
      expect(values.kcalText, '412 kcal');
      expect((values.fat, values.carbs, values.protein), ('11', '62', '15'));
    });
  });
}
