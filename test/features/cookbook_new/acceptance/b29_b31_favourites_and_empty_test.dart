// B29: "Favoriten" holds all favourites, A-Z. B31: an empty row shows one
// quiet line at the height of a card.
//
// Red for the right reason today: the page has no switch buttons, no row of
// cards and no empty line.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'acceptance_harness.dart';
import 'list_harness.dart';

const _favourites = [
  'Shakshuka',
  'Hähnchen-Spaghetti mit Zitrone',
  'Overnight Oats',
  'Ofengemüse mit Feta',
  'Äpfel im Schlafrock',
];

Future<CookbookAcceptance> _open(
  WidgetTester tester, {
  required List<String> favourites,
  List<String> others = const [],
}) async {
  final app = await CookbookAcceptance.open(
    recipes: [
      for (final (i, name) in favourites.indexed)
        listRecipe('f$i', name, kcal: 300, pinned: true),
      for (final (i, name) in others.indexed)
        listRecipe('o$i', name, kcal: 300),
      listVorlage('por', 'Porridge'),
    ],
  );
  app.listOptions();
  return app;
}

void main() {
  setUpAll(loadRealFonts);

  group('B29 favourites', () {
    testWidgets('B29: the five favourites as cards, A-Z; no Vorlage', (
      tester,
    ) async {
      final app = await _open(tester, favourites: _favourites);
      await app.start(tester);

      await app.chooseRow(tester, CardRow.favourites);

      // Äpfel, Hähnchen, Ofengemüse, Overnight, Shakshuka.
      expect(await app.cardIds(tester), ['f4', 'f1', 'f3', 'f2', 'f0']);
      expect(find.byKey(ListKeys.card('por')), findsNothing);
    });

    testWidgets('B29: 25 favourites: all 25, A-Z', (tester) async {
      final names = [
        for (var i = 0; i < 25; i++) 'Gericht ${'$i'.padLeft(2, '0')}',
      ];
      final app = await _open(tester, favourites: names.reversed.toList());
      await app.start(tester);

      await app.chooseRow(tester, CardRow.favourites);

      final ids = await app.cardIds(tester);
      expect(ids, hasLength(25));
      // The recipe with the id f24 is "Gericht 00", f0 is "Gericht 24".
      expect(ids, [for (var i = 24; i >= 0; i--) 'f$i']);
    });

    testWidgets('B29: one favourite: one card', (tester) async {
      final app = await _open(tester, favourites: ['Shakshuka']);
      await app.start(tester);

      await app.chooseRow(tester, CardRow.favourites);

      expect(await app.cardIds(tester), ['f0']);
    });

    testWidgets('B29: a recipe marked or unmarked joins or leaves the row at '
        'once; a favourite removed leaves it', (tester) async {
      final app = await _open(
        tester,
        favourites: ['Shakshuka'],
        others: ['Linsensuppe'],
      );
      await app.start(tester);
      await app.chooseRow(tester, CardRow.favourites);

      await app.tapRowHeart(tester, 'o0');

      // "Linsensuppe" before "Shakshuka".
      expect(await app.cardIds(tester), ['o0', 'f0']);
      await app.tapRowHeart(tester, 'f0');
      expect(await app.cardIds(tester), ['o0']);
    });
  });

  group('B31 the empty lines', () {
    testWidgets('B31: nothing cooked: "Was du kochst, zeigen wir dir hier."', (
      tester,
    ) async {
      final app = await _open(tester, favourites: const [], others: ['Suppe']);
      await app.start(tester);

      expect(find.text('Was du kochst, zeigen wir dir hier.'), findsOneWidget);
      expect(find.byKey(ListKeys.emptyLine), findsOneWidget);
    });

    testWidgets('B31: no favourite: the heart sentence', (tester) async {
      final app = await _open(tester, favourites: const [], others: ['Suppe']);
      await app.start(tester);

      await app.chooseRow(tester, CardRow.favourites);

      expect(
        find.text(
          'Tipp bei einem Rezept auf das Herz, dann zeigen wir es dir hier.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('B31: "Vorlagen" is never empty: the tile "Neue Vorlage", no '
        'empty line', (tester) async {
      final app = await CookbookAcceptance.open(
        recipes: [listRecipe('lin', 'Linsensuppe', kcal: 466)],
      );
      app.listOptions();
      await app.start(tester);

      await app.chooseRow(tester, CardRow.templates);

      expect(find.byKey(ListKeys.newTemplate), findsOneWidget);
      expect(find.byKey(ListKeys.emptyLine), findsNothing);
    });

    testWidgets('B31: the line is at the left margin, as high as a card, '
        'no button; "Alle Rezepte" stays where it is when I switch', (
      tester,
    ) async {
      final app = await CookbookAcceptance.open(
        recipes: [
          listRecipe('sha', 'Shakshuka', kcal: 324),
          listRecipe('lin', 'Linsensuppe', kcal: 466, pinned: true),
        ],
      );
      app.listOptions();
      await app.seedLastCooks(tester, [
        lastCookOf('sha', cookedAt: DateTime.utc(2026, 12, 22), kcal: 351),
      ]);
      await app.start(tester);
      final cardHeight = tester
          .getSize(find.byKey(ListKeys.card('sha')))
          .height;
      final headingAt = tester.getTopLeft(find.text('Alle Rezepte'));
      // Remove the one favourite, then look at the empty row.
      await app.chooseRow(tester, CardRow.favourites);
      await app.tapRowHeart(tester, 'lin');

      final line = find.byKey(ListKeys.emptyLine);
      expect(line, findsOneWidget);
      expect(
        tester.getTopLeft(line).dx,
        tester.getTopLeft(find.text('Alle Rezepte')).dx,
        reason: 'at the left margin',
      );
      expect(
        tester.getSize(line).height,
        greaterThanOrEqualTo(cardHeight - 1),
        reason: 'in a space as high as a card',
      );
      expect(
        tester.getTopLeft(find.text('Alle Rezepte')),
        headingAt,
        reason: 'the heading does not jump',
      );
      expect(
        find.ancestor(of: line, matching: find.byType(InkWell)),
        findsNothing,
        reason: 'no button',
      );
    });
  });
}
