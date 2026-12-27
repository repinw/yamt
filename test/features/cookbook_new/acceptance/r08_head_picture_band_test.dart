// R8, R13, BI1, BI2: in a head without a photo the four ingredients stand in
// one row, or the letter stands alone, in the picture's place; they never
// lie over a button, the name or the source, at 390 dp and at 320 dp with text
// size 2.0. A broken photo link shows no letter behind the name (the recipe
// has lines, so the picture is its photo, which failed).
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/core/widgets/app_syllable_text.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/recipe_line_icon.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/fake_item_icon_server.dart';
import '../../../helpers/item_icon_finders.dart';
import 'recipe_page_harness.dart';

const _name = 'Hack-Spitzkohl-Pfanne mit Reis';
const _link = 'https://www.chefkoch.de/rezepte/12345';
const _icons = ['hack', 'kohl', 'karotte', 'zwiebel'];

final Finder _hero = find.byKey(key('recipe-hero'));

PreparedMeal _recipe({
  bool withLines = true,
  String? imageUrl,
  String name = _name,
}) {
  final base = pageOriginal().copyWith(
    name: name,
    recipeUrl: _link,
    imageUrl: imageUrl,
  );
  if (!withLines) return base.copyWith(recipeIngredients: const []);
  return base.copyWith(
    recipeLineIcons: {
      for (var i = 0; i < _icons.length; i++)
        recipeLineIconKey(originalLines[i]): ItemIcon(
          name: _icons[i],
          generation: 1,
        ),
    },
  );
}

Future<void> _show(
  WidgetTester tester,
  PreparedMeal recipe, {
  required double width,
  double textScale = 1,
}) async {
  final app = (await tester.runAsync(
    () => ShownApp.open(
      recipes: [recipe],
      extraOverrides: <Override>[iconServerOverride(FakeItemIconServer())],
    ),
  ))!;
  await showPage(tester, app, width: width, textScale: textScale);
}

Rect _of(Finder finder, [String label = 'a part']) {
  expect(finder, findsWidgets, reason: label);
  return tester.getRect(finder.first);
}

late WidgetTester tester;

// A recipe without lines is a Vorlage on the page: it has no heart (B45).
List<Rect> _others({bool heart = true}) => [
  for (final (label, finder) in [
    ('Zurück', find.byTooltip('Zurück')),
    if (heart) ('heart', find.byKey(key('recipe-favorite'))),
    ('Planen', find.byKey(key('recipe-plan'))),
    ('menu', find.byKey(key('recipe-menu'))),
    (
      'name',
      find.descendant(
        of: _hero,
        matching: find.byWidgetPredicate(
          (w) => w is AppSyllableText && w.text == _name,
        ),
      ),
    ),
    ('source', find.descendant(of: _hero, matching: find.text('chefkoch.de'))),
  ])
    _of(finder, label),
];

void main() {
  setUpAll(loadRealFonts);

  for (final (width, scale) in const [(390.0, 1.0), (320.0, 2.0)]) {
    testWidgets('BI2, R8: the four ingredients stand in one row, over no '
        'button, no name and no source at $width dp / $scale', (t) async {
      tester = t;
      await _show(t, _recipe(), width: width, textScale: scale);
      await t.pump(const Duration(milliseconds: 200));

      final icons = [
        for (final e in anyIconIn(_hero).evaluate())
          t.getRect(find.byElementPredicate((x) => x == e)),
      ];
      expect(icons, hasLength(4));
      expect(icons.map((r) => r.top.round()).toSet(), hasLength(1));
      for (final icon in icons) {
        for (final other in _others()) {
          expect(
            icon.overlaps(other),
            isFalse,
            reason: '$icon lies over $other',
          );
        }
        expect(_of(_hero).contains(icon.center), isTrue);
      }
    });
  }

  testWidgets('BI1, R8: a recipe without lines shows its letter in the '
      'picture, over no button, no name and no source', (t) async {
    tester = t;
    await _show(t, _recipe(withLines: false), width: 390);

    final letter = letterIn(_hero, 'H');
    expect(letter, findsOneWidget);
    final rect = t.getRect(letter);
    for (final other in _others(heart: false)) {
      expect(rect.overlaps(other), isFalse, reason: '$rect lies over $other');
    }
  });

  testWidgets('BI1, R8: a photo link that does not load shows no letter '
      'behind the name', (t) async {
    tester = t;
    await _show(
      t,
      _recipe(imageUrl: 'https://example.invalid/none.jpg'),
      width: 390,
    );
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await t.pump(const Duration(milliseconds: 200));

    expect(letterIn(_hero, 'H'), findsNothing);
    expect(find.descendant(of: _hero, matching: find.text('H')), findsNothing);
  });
}
