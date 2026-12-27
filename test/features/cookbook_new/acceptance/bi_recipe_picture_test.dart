// BI1 (without the AI rows), BI2 and BI3 (only: the row, the card of the row
// and the head of the recipe page show the same picture; the plan sheet shows
// no picture, tested in p01_plan_sheet_test.dart). Not tested here: every
// row that needs an AI picture, the "Icon ändern" choice (core widgets G11,
// G12), and the order of the four ingredients inside the picture (the
// criteria name no screen position; see the report).
//
// Red for the right reason today: the card picture is the stored photo, else
// the image of the components, else a same-named icon or the letter of the
// recipe name; it never shows the drawn icons of the heaviest lines.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/core/widgets/app_cached_network_image.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/recipe_estimate.dart';
import 'package:yamt/features/inventory/domain/recipe_line_icon.dart';

import '../../../helpers/fake_item_icon_server.dart';
import '../../../helpers/item_icon_finders.dart';
import '../../kochmodus/kochmodus_fixtures.dart';
import '../../recipes/cook_run_fixtures.dart';
import 'acceptance_harness.dart';
import 'list_harness.dart';

/// A line with its drawn icon and, for lines whose amount is no weight, the
/// weight the estimate gave.
typedef _Line = (String text, String icon, int? estimatedGrams);

PreparedMeal _recipe(
  List<_Line> lines, {
  String? imageUrl,
  bool favourite = false,
}) {
  final base = listRecipe(
    'r1',
    'Hack-Spitzkohl-Pfanne mit Reis',
    kcal: 403,
    lines: [for (final l in lines) l.$1],
    imageUrl: imageUrl,
    pinned: favourite,
  );
  return base.copyWith(
    recipeLineIcons: {
      for (final l in lines)
        recipeLineIconKey(l.$1): ItemIcon(name: l.$2, generation: 1),
    },
    recipeLineWeights: {
      for (final l in lines)
        if (l.$3 != null)
          l.$1: RecipeLineWeight(
            amount: l.$3!,
            unit: RecipeLineWeightUnit.gram,
            source: RecipeLineWeightSource.ai,
          ),
    },
  );
}

Future<CookbookAcceptance> _open(PreparedMeal recipe) async {
  final app = await CookbookAcceptance.open(recipes: [recipe]);
  app.listOptions(more: [iconServerOverride(FakeItemIconServer())]);
  return app;
}

Finder get _rowPicture => find.byKey(ListKeys.rowPicture('r1'));

/// The icons of the picture, in no particular order.
Set<String> _shownIcons(Finder picture) {
  final names = <String>{};
  for (final element in anyIconIn(picture).evaluate()) {
    final key = element.widget.key! as ValueKey<String>;
    names.add(key.value.replaceFirst('item-icon-', ''));
  }
  return names;
}

Finder _photo(Finder scope, String url) => find.descendant(
  of: scope,
  matching: find.byWidgetPredicate(
    (w) => w is AppCachedNetworkImage && w.imageUrl == url,
  ),
);

const _table = <(String, List<_Line>, Set<String>)>[
  (
    'five lines, the salt is the lightest',
    [
      ('500 g Hackfleisch', 'hack', null),
      ('1 Spitzkohl', 'kohl', 800),
      ('200 g Reis', 'reis', null),
      ('2 Karotten', 'karotte', 150),
      ('1 TL Salz', 'salz', 5),
    ],
    {'kohl', 'hack', 'reis', 'karotte'},
  ),
  (
    'a small amount never goes before a heavier line',
    [
      ('1 l Gemüsebrühe', 'bruehe', null),
      ('500 g Kartoffeln', 'kartoffel', null),
      ('1 Zwiebel', 'zwiebel', 80),
      ('20 g Maggi', 'gewuerz', null),
      ('1 Lorbeerblatt', 'salz', null),
    ],
    {'bruehe', 'kartoffel', 'zwiebel', 'gewuerz'},
  ),
  (
    'equal weights keep the recipe order',
    [
      ('200 g Reis', 'reis', null),
      ('200 g Nudeln', 'nudeln', null),
      ('100 g Linsen', 'linsen', null),
      ('50 g Zwiebeln', 'zwiebel', null),
      ('30 g Öl', 'oel', null),
    ],
    {'reis', 'nudeln', 'linsen', 'zwiebel'},
  ),
  (
    'only three lines: only three ingredients',
    [
      ('4 Eier', 'ei', 240),
      ('400 g Tomaten', 'tomate', null),
      ('1 Paprika', 'paprika', 150),
    ],
    {'tomate', 'ei', 'paprika'},
  ),
  (
    'lines without any weight after all lines with one',
    [('1 Prise Salz', 'salz', null), ('1 Ei', 'ei', null)],
    {'salz', 'ei'},
  ),
];

void main() {
  group('BI2 the four heaviest ingredients', () {
    for (final (title, lines, icons) in _table) {
      testWidgets('BI2: $title', (tester) async {
        final app = await _open(_recipe(lines));
        await app.start(tester);

        expect(_rowPicture, findsOneWidget, reason: 'the row picture');
        expect(_shownIcons(_rowPicture), icons);
      });
    }

    testWidgets('BI2: a Vorrat item of the same name, not chosen, shows no '
        'photo; the one the cook chose shows its photo', (tester) async {
      final lines = _table.first.$2;
      final app = await CookbookAcceptance.open(
        recipes: [_recipe(lines)],
        stock: [
          stockNamed(
            's1',
            'Hackfleisch',
            imageUrl: 'https://example.test/h.jpg',
          ),
          stockNamed('s2', 'Reis', imageUrl: 'https://example.test/r.jpg'),
        ],
      );
      app.listOptions(more: [iconServerOverride(FakeItemIconServer())]);
      await tester.runAsync(
        () => app.kitchen.start(
          withoutPicture(
            buildCookRun(
              id: 'recipe-r1',
              recipeId: 'r1',
              portions: 1,
              lines: [
                textLine(
                  'line-0',
                  '500 g Hackfleisch',
                  settlement: assigned({'s1': 500}),
                ),
                textLine('line-1', '1 Spitzkohl'),
                textLine('line-2', '200 g Reis'),
                textLine('line-3', '2 Karotten'),
                textLine('line-4', '1 TL Salz'),
              ],
            ),
          ),
        ),
      );
      await app.start(tester);

      expect(
        _photo(_rowPicture, 'https://example.test/h.jpg'),
        findsOneWidget,
        reason: 'the chosen item shows its photo',
      );
      expect(
        _photo(_rowPicture, 'https://example.test/r.jpg'),
        findsNothing,
        reason: 'an item found by name shows no photo',
      );
      expect(
        _shownIcons(_rowPicture),
        containsAll(['kohl', 'reis', 'karotte']),
      );
      await app.drainImageCache(tester);
    });
  });

  group('BI1 which picture a recipe shows', () {
    testWidgets('BI1: an own photo, no AI picture: the own photo, not the '
        'ingredients', (tester) async {
      const url = 'https://example.test/own.jpg';
      final app = await _open(_recipe(_table.first.$2, imageUrl: url));
      await app.start(tester);

      expect(_photo(_rowPicture, url), findsOneWidget);
      expect(anyIconIn(_rowPicture), findsNothing);
      await app.drainImageCache(tester);
    });

    testWidgets('BI1: neither yet: the four heaviest ingredients', (
      tester,
    ) async {
      final app = await _open(_recipe(_table.first.$2));
      await app.start(tester);

      expect(_shownIcons(_rowPicture), hasLength(4));
    });
  });

  group('BI3 the same picture in the row, the card and the head', () {
    testWidgets('BI3: the card in "Favoriten" shows the picture of the row', (
      tester,
    ) async {
      final app = await _open(_recipe(_table.first.$2, favourite: true));
      await app.start(tester);
      final inRow = _shownIcons(_rowPicture);
      await app.chooseRow(tester, CardRow.favourites);

      final card = find.byKey(ListKeys.cardPicture('r1'));
      expect(card, findsOneWidget, reason: 'the picture of the card');
      expect(_shownIcons(card), inRow);
      expect(inRow, isNotEmpty);
    });

    testWidgets('BI3: the own photo on the card too', (tester) async {
      const url = 'https://example.test/own.jpg';
      final app = await _open(
        _recipe(_table.first.$2, imageUrl: url, favourite: true),
      );
      await app.start(tester);
      await app.chooseRow(tester, CardRow.favourites);

      expect(
        _photo(find.byKey(ListKeys.cardPicture('r1')), url),
        findsOneWidget,
      );
      await app.drainImageCache(tester);
    });

    testWidgets('BI3: four ingredients in both places', (tester) async {
      final app = await _open(_recipe(_table.first.$2));
      await app.start(tester);
      final inRow = _shownIcons(_rowPicture);
      await app.openRecipe(tester, 'r1');

      expect(_shownIcons(find.byKey(ListKeys.headPicture)), inRow);
      expect(inRow, isNotEmpty);
    });

    testWidgets('BI3: the own photo in both places', (tester) async {
      const url = 'https://example.test/own.jpg';
      final app = await _open(_recipe(_table.first.$2, imageUrl: url));
      await app.start(tester);
      await app.openRecipe(tester, 'r1');

      expect(_photo(find.byKey(ListKeys.headPicture), url), findsOneWidget);
      await app.drainImageCache(tester);
    });
  });
}
