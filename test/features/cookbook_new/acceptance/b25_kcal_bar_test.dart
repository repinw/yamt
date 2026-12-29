// B25 (and the bar parts of B39, B40, B27, B35, B36): the kcal of one portion
// stands in the bar under the picture (AppKcalPicture.barKey inside the row or
// card), no longer in the value line under the name.
//
// The sizes of the criterion table (row: width at least 68, bar 20; card:
// width at least 100, bar 24) are asserted, because B25 names them.
//
// Red for the right reason today: the kcal stands in the value line and no
// row or card has a bar.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/widgets/app_kcal_picture.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'recipe_picture.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/look_text_checks.dart';
import 'acceptance_harness.dart';
import 'list_harness.dart';

DateTime _at(int day) => DateTime.utc(2026, 12, day, 12);

Finder _barIn(Finder owner) =>
    find.descendant(of: owner, matching: find.byKey(AppKcalPicture.barKey));

Finder _bar(String rowId) => _barIn(find.byKey(ListKeys.row(rowId)));

Finder _cardBar(String id) => _barIn(find.byKey(ListKeys.card(id)));

double _width(WidgetTester tester, Finder finder) =>
    tester.getSize(finder).width;

Future<CookbookAcceptance> _open(
  WidgetTester tester,
  List<PreparedMeal> recipes, {
  List<RecipeLastCook> cooks = const [],
  double textScale = 1,
}) async {
  final app = await CookbookAcceptance.open(recipes: recipes);
  app.listOptions(textScale: textScale);
  if (cooks.isNotEmpty) await app.seedLastCooks(tester, cooks);
  return app;
}

const _longName = 'Hack-Spitzkohl-Pfanne mit Reis und gerösteten Zwiebeln';

/// Fails if the name in [owner] breaks anywhere but between words or at a
/// syllable with its hyphen, or leaves a line with less than two letters.
void _expectNameReadable(WidgetTester tester, Finder owner) {
  // The name has hyphens of its own, so only its letters are compared.
  String letters(String words) => words.replaceAll(RegExp(r'[-\s]'), '');
  final render = tester.renderObject<RenderParagraph>(
    paragraphWhere(
      (words) => letters(words) == letters(_longName),
      within: owner,
    ),
  );
  final text = render.text.toPlainText();
  final lines = <int, List<int>>{};
  for (var i = 0; i < text.length; i++) {
    if (text[i] == ' ' || text[i] == '\n') continue;
    for (final box in render.getBoxesForSelection(
      TextSelection(baseOffset: i, extentOffset: i + 1),
    )) {
      (lines[((box.top + box.bottom) / 2).round()] ??= []).add(i);
    }
  }
  final shown = [
    for (final line in lines.values) line.map((i) => text[i]).join(),
  ];
  for (final line in shown) {
    expect(
      line.replaceAll('-', '').length,
      greaterThanOrEqualTo(2),
      reason: 'a line with a single letter: $shown',
    );
  }
  final ordered = lines.values.toList();
  for (var i = 0; i + 1 < ordered.length; i++) {
    final between = text.substring(ordered[i].last + 1, ordered[i + 1].first);
    expect(
      between.contains(RegExp(r'\s')) || text[ordered[i].last] == '-',
      isTrue,
      reason: 'a word breaks without a hyphen: $shown',
    );
  }
}

/// Fails unless the bar text stands whole inside [bar].
void _expectKcalInsideBar(WidgetTester tester, Finder bar) {
  final words = paragraphOf('≈ 3.480 kcal', within: bar);
  expectShownInFull(tester, words);
  final room = tester.getRect(bar);
  final drawn = tester.getRect(words);
  expect(drawn.left, greaterThanOrEqualTo(room.left));
  expect(drawn.right, lessThanOrEqualTo(room.right));
}

void main() {
  group('B25 the text in the bar', () {
    testWidgets('B25: "≈ 324 kcal", "351 kcal", "410 kcal" (version), '
        '"3.480 kcal"', (tester) async {
      final app = await _open(
        tester,
        [
          listRecipe('est', 'Shakshuka', kcal: 324),
          listRecipe('cook', 'Linsensuppe', kcal: 466),
          listRecipe('ver', 'Koshari', kcal: 733),
          listRecipe('big', 'Festessen', kcal: 900),
        ],
        cooks: [
          lastCookOf('cook', cookedAt: _at(22), kcal: 351),
          lastCookOf('ver', cookedAt: _at(21), versionId: 'scharf', kcal: 410),
          lastCookOf('big', cookedAt: _at(20), kcal: 3480),
        ],
      );
      await app.start(tester);

      expect(valuesOfRow(tester, 'est').kcalText, '≈ 324 kcal');
      expect(valuesOfRow(tester, 'cook').kcalText, '351 kcal');
      expect(valuesOfRow(tester, 'ver').kcalText, '410 kcal');
      expect(valuesOfRow(tester, 'big').kcalText, '3.480 kcal');
    });

    testWidgets('B25: a Vorlage card with 412 kcal reads "412 kcal"; one '
        'without kcal has no bar', (tester) async {
      final app = await _open(tester, [
        listVorlage('por', 'Porridge'),
        listVorlage('leer', 'Leere Vorlage', kcal: 0),
      ]);
      await app.start(tester);
      await app.chooseRow(tester, CardRow.templates);

      expect(
        valuesIn(tester, find.byKey(ListKeys.card('por')), 'Porridge').kcalText,
        '412 kcal',
      );
      expect(_cardBar('leer'), findsNothing, reason: 'no kcal: no bar (L2)');
    });

    testWidgets('B25: no kcal known: no bar, "kcal offen" stays in the line, '
        'no "0 kcal"', (tester) async {
      final app = await CookbookAcceptance.open(
        recipes: [listRecipe('r1', 'Pandan-Kuchen')],
      );
      app.estimate.failure = Exception('no estimate');
      app.listOptions();
      await app.start(tester);

      expect(_bar('r1'), findsNothing);
      expect(
        find.descendant(
          of: find.byKey(ListKeys.row('r1')),
          matching: find.text('kcal offen'),
        ),
        findsOneWidget,
      );
      expect(
        valuesOfRow(tester, 'r1').allWords.join(' '),
        isNot(contains('0 kcal')),
      );
    });

    testWidgets('B39/B25: the line under the name of a row and a card shows '
        'F, K, E and no kcal text', (tester) async {
      final app = await _open(
        tester,
        [listRecipe('sha', 'Shakshuka', kcal: 324)],
        cooks: [
          lastCookOf(
            'sha',
            cookedAt: _at(22),
            kcal: 351,
            fat: 22,
            carbs: 17,
            protein: 22,
          ),
        ],
      );
      await app.start(tester);

      final row = valuesOfRow(tester, 'sha');
      final card = valuesIn(
        tester,
        find.byKey(ListKeys.card('sha')),
        'the card of "Shakshuka"',
      );
      for (final values in [row, card]) {
        expect(values.kcalText, '351 kcal');
        expect(values.lineKcalText, isNull);
        expect(values.allWords.join(' '), isNot(contains('kcal')));
        expect((values.fat, values.carbs, values.protein), ('22', '17', '22'));
      }
    });
  });

  group('B25 sizes and one width', () {
    testWidgets(
      'B25, B53: rows: the bar is at least 68 wide and 20 high, all rows '
      'of the list have one width',
      (tester) async {
        final app = await _open(tester, [
          listRecipe('a', 'Shakshuka', kcal: 324),
          listRecipe('b', 'Linsensuppe', kcal: 466),
        ]);
        await app.start(tester);

        expect(_width(tester, _bar('a')), greaterThanOrEqualTo(68));
        expect(tester.getSize(_bar('a')).height, 20);
        expect(_width(tester, _bar('a')), _width(tester, _bar('b')));
      },
    );

    testWidgets('B25: one long value "≈ 3.480 kcal" widens every row of the '
        'list', (tester) async {
      final app = await _open(tester, [
        listRecipe('a', 'Shakshuka', kcal: 324),
        listRecipe('b', 'Linsensuppe', kcal: 466),
      ]);
      await app.start(tester);
      final narrow = _width(tester, _bar('a'));

      final wide = await _open(tester, [
        listRecipe('a', 'Shakshuka', kcal: 324),
        listRecipe('b', 'Linsensuppe', kcal: 466),
        listRecipe('big', 'Festessen', kcal: 3480),
      ]);
      await wide.start(tester);

      expect(_width(tester, _bar('big')), greaterThan(narrow));
      expect(_width(tester, _bar('a')), _width(tester, _bar('big')));
      expect(_width(tester, _bar('b')), _width(tester, _bar('big')));
    });

    testWidgets('B25, B53: cards: at least 100 wide and 24 high; one width for '
        'the row; a long value widens all cards of the row', (tester) async {
      final app = await _open(tester, [
        listRecipe('a', 'Shakshuka', kcal: 324, pinned: true),
        listRecipe('b', 'Linsensuppe', kcal: 466, pinned: true),
      ]);
      await app.start(tester);
      await app.chooseRow(tester, CardRow.favourites);
      final narrow = _width(tester, _cardBar('a'));
      expect(narrow, greaterThanOrEqualTo(100));
      expect(tester.getSize(_cardBar('a')).height, 24);
      expect(_width(tester, _cardBar('b')), narrow);

      final wide = await _open(tester, [
        listRecipe('a', 'Shakshuka', kcal: 324, pinned: true),
        listRecipe('b', 'Linsensuppe', kcal: 466, pinned: true),
        listRecipe('big', 'Festessen', kcal: 3480, pinned: true),
      ]);
      await wide.start(tester);
      await wide.chooseRow(tester, CardRow.favourites);

      expect(_width(tester, _cardBar('big')), greaterThan(narrow));
      expect(_width(tester, _cardBar('a')), _width(tester, _cardBar('big')));
      expect(_width(tester, _cardBar('b')), _width(tester, _cardBar('big')));
    });
  });

  group('B25 no bar keeps the height (L2)', () {
    testWidgets('B25: the picture of a row without kcal is as high as one '
        'with a bar', (tester) async {
      final app = await CookbookAcceptance.open(
        recipes: [
          listRecipe('with', 'Shakshuka', kcal: 324),
          listRecipe('none', 'Pandan-Kuchen'),
        ],
      );
      app.estimate.failure = Exception('no estimate');
      app.listOptions();
      await app.start(tester);

      expect(_bar('with'), findsOneWidget);
      expect(_bar('none'), findsNothing);
      expect(
        tester.getSize(find.byKey(ListKeys.row('none'))).height,
        tester.getSize(find.byKey(ListKeys.row('with'))).height,
        reason: 'the row does not jump without the bar',
      );
    });

    testWidgets('B25: a card without kcal is as high as one with a bar', (
      tester,
    ) async {
      final app = await _open(
        tester,
        [
          listRecipe('with', 'Shakshuka', kcal: 324),
          listRecipe('none', 'Linsensuppe', kcal: 466),
        ],
        cooks: [
          lastCookOf('with', cookedAt: _at(22), kcal: 351),
          lastCookOf('none', cookedAt: _at(21)),
        ],
      );
      await app.start(tester);

      expect(_cardBar('with'), findsOneWidget);
      expect(_cardBar('none'), findsNothing);
      expect(
        tester.getSize(find.byKey(ListKeys.card('none'))).height,
        tester.getSize(find.byKey(ListKeys.card('with'))).height,
      );
    });
  });

  testWidgets('B36/B25: on a card taller than 106 the bar sits at the bottom '
      'edge and the picture above it fills the rest', (tester) async {
    final app = await _open(
      tester,
      [
        listRecipe(
          'long',
          'Hack-Spitzkohl-Pfanne mit Reis und gerösteten Zwiebeln',
          kcal: 520,
        ),
      ],
      cooks: [lastCookOf('long', cookedAt: _at(22), kcal: 520)],
    );
    await app.start(tester);

    final card = tester.getRect(find.byKey(ListKeys.card('long')));
    expect(card.height, greaterThan(106));
    final bar = tester.getRect(_cardBar('long'));
    // The key spans picture and bar; the picture above the bar is the icons.
    final picture = tester.getRect(
      find.descendant(
        of: find.byKey(ListKeys.card('long')),
        matching: find.byType(RecipePicture),
      ),
    );
    expect(bar.bottom, closeTo(card.bottom, 2), reason: 'bar at the bottom');
    expect(picture.top, closeTo(card.top, 2), reason: 'picture from the top');
    expect(picture.bottom, closeTo(bar.top, 1), reason: 'no gap above the bar');
  });

  testWidgets('B35: the screen reader reads the kcal of a card and a row '
      'once, as "351 kcal pro Portion"', (tester) async {
    final handle = tester.ensureSemantics();
    final app = await _open(
      tester,
      [listRecipe('sha', 'Shakshuka', kcal: 324)],
      cooks: [lastCookOf('sha', cookedAt: _at(22), kcal: 351)],
    );
    await app.start(tester);

    for (final key in [ListKeys.card('sha'), ListKeys.row('sha')]) {
      final label = tester.getSemantics(find.byKey(key)).label;
      expect(
        RegExp(r'351\skcal\spro\sPortion').allMatches(label).length,
        1,
        reason: 'kcal once in "$label"',
      );
      expect('kcal'.allMatches(label), hasLength(1));
    }
    handle.dispose();
  });

  for (final width in [320.0, 360.0, 390.0]) {
    testWidgets('B35/B37: at text size 2.0 on $width wide nothing overflows, '
        'the bar text stays whole on one line and a long name breaks only '
        'between words or at syllables', (tester) async {
      await loadRealFonts();
      final app = await _open(
        tester,
        [
          listRecipe('big', _longName, kcal: 3480, pinned: true),
          listRecipe('sha', 'Shakshuka', kcal: 324),
        ],
        cooks: [lastCookOf('sha', cookedAt: _at(22), kcal: 351)],
        textScale: 2,
      );
      await app.start(tester);
      tester.view
        ..physicalSize = Size(width, 2400)
        ..devicePixelRatio = 1;
      await app.settle(tester);

      expect(tester.takeException(), isNull, reason: 'no overflow (rows)');
      _expectKcalInsideBar(tester, _bar('big'));
      _expectNameReadable(tester, find.byKey(ListKeys.row('big')));
      await app.chooseRow(tester, CardRow.favourites);
      expect(tester.takeException(), isNull, reason: 'no overflow (cards)');
      _expectKcalInsideBar(tester, _cardBar('big'));
      _expectNameReadable(tester, find.byKey(ListKeys.card('big')));
    });
  }
}
