// R1: ingredient rows show the drawn icon of their food (else its letter) and
// claim nothing without an own assignment.
//
// Changed 2026-12-22 (#967): the symbol of a row is the drawn icon of the
// line's food, found as core widgets G1 says; the AI no longer gives it.
//
// Red for the right reason: no row shows a drawn icon today (the key
// `AppItemPicture.iconKey` and `itemIconHttpClientProvider` do not exist
// yet, so this file does not compile until the builder adds them).
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_cached_network_image.dart';

import '../../../helpers/fake_item_icon_server.dart';
import '../../../helpers/item_icon_finders.dart';
import '../../../helpers/recipe_ingredient_harness.dart';
import '../../kochmodus/kochmodus_fixtures.dart';
import '../../recipes/cook_run_fixtures.dart';
import 'acceptance_harness.dart';

const _lines = ['1 kg Kartoffeln', '1 l Gemüsebrühe', '2 Zwiebeln'];
const _foods = ['Kartoffeln', 'Gemüsebrühe', 'Zwiebeln'];
const _icons = ['kartoffel', 'bruehe', 'zwiebel'];
const _letters = ['K', 'G', 'Z'];

Finder _row(int index) =>
    find.byKey(ValueKey<String>('recipe-ingredient-$index'));

FakeItemIconServer _server() => FakeItemIconServer(
  answers: {for (var i = 0; i < _foods.length; i++) _foods[i]: _icons[i]},
);

void _expectIconRow(WidgetTester tester, int index) {
  final row = _row(index);
  expect(row, findsOneWidget, reason: 'Row $index of the recipe page.');
  expect(
    iconIn(row, _icons[index]),
    findsOneWidget,
    reason: 'Row $index shows the drawing ${_icons[index]}.',
  );
  expect(
    find.descendant(of: row, matching: find.byType(AppCachedNetworkImage)),
    findsNothing,
    reason: 'No photo without an own assignment.',
  );
  expect(
    find.descendant(of: row, matching: find.byIcon(Icons.check_rounded)),
    findsNothing,
  );
  for (final text in textsIn(tester, row)) {
    expect(
      RegExp(r'\b(da|fehlt)\b').hasMatch(text),
      isFalse,
      reason: 'Row $index claims "da" or "fehlt": "$text".',
    );
  }
}

void main() {
  final recipe = savedRecipe(
    id: 'soup',
    name: 'Kartoffelsuppe',
    portions: 4,
    lines: _lines,
  );

  testWidgets('R1: each row shows the drawing of its food, its amount '
      'and the food', (tester) async {
    final server = _server();
    final app = await CookbookAcceptance.open(recipes: [recipe]);
    app.extraOverrides = [iconServerOverride(server)];
    await app.start(tester);
    await app.openRecipe(tester, 'soup');
    await app.settle(tester);

    for (var i = 0; i < _lines.length; i++) {
      _expectIconRow(tester, i);
    }
    expect(recipeRowAmount(tester), '1 kg');
    expect(
      find.textContaining('Kartoffeln', findRichText: true),
      findsOneWidget,
    );
    expectOnlyNamesGoOut(server);
  });

  testWidgets('R1: without an answer of the server each row shows its '
      'letter', (tester) async {
    final server = _server()..postFault = IconServerFault.unreachable;
    final app = await CookbookAcceptance.open(recipes: [recipe]);
    app.extraOverrides = [iconServerOverride(server)];
    await app.start(tester);
    await app.openRecipe(tester, 'soup');
    await app.settle(tester);

    for (var i = 0; i < _lines.length; i++) {
      expect(letterIn(_row(i), _letters[i]), findsOneWidget, reason: 'row $i');
      expect(anyIconIn(_row(i)), findsNothing, reason: 'row $i');
    }
  });

  testWidgets('R1: the Vorrat holds "Kartoffeln", not chosen for the line', (
    tester,
  ) async {
    final server = _server();
    final app = await CookbookAcceptance.open(
      recipes: [recipe],
      stock: [stockNamed('k', 'Kartoffeln')],
    );
    app.extraOverrides = [iconServerOverride(server)];
    await app.start(tester);
    await app.openRecipe(tester, 'soup');
    await app.settle(tester);

    _expectIconRow(tester, 0);
  });

  testWidgets('R1: the Vorrat holds "Kartoffeln" with a photo, not chosen: '
      'the row never shows the photo', (tester) async {
    final server = _server();
    final app = await CookbookAcceptance.open(
      recipes: [recipe],
      stock: [
        stockNamed(
          'k',
          'Kartoffeln',
          imageUrl: 'https://example.test/kartoffeln.jpg',
        ),
      ],
    );
    app.extraOverrides = [iconServerOverride(server)];
    await app.start(tester);
    await app.openRecipe(tester, 'soup');
    await app.settle(tester);

    _expectIconRow(tester, 0);
    await app.drainImageCache(tester);
  });

  testWidgets('R1: the Vorrat holds no potatoes', (tester) async {
    final server = _server();
    final app = await CookbookAcceptance.open(
      recipes: [recipe],
      stock: [stockNamed('b', 'Butter')],
    );
    app.extraOverrides = [iconServerOverride(server)];
    await app.start(tester);
    await app.openRecipe(tester, 'soup');
    await app.settle(tester);

    _expectIconRow(tester, 0);
  });

  testWidgets('R1: the Vorrat is empty', (tester) async {
    final server = _server();
    final app = await CookbookAcceptance.open(recipes: [recipe]);
    app.extraOverrides = [iconServerOverride(server)];
    await app.start(tester);
    await app.openRecipe(tester, 'soup');
    await app.settle(tester);

    _expectIconRow(tester, 0);
  });

  testWidgets(
    'R1: a cook run holds a Vorrat item with a photo chosen in "Vorbereiten"',
    (tester) async {
      final server = _server();
      final app = await CookbookAcceptance.open(
        recipes: [recipe],
        stock: [
          stockNamed(
            'k',
            'Kartoffeln',
            imageUrl: 'https://example.test/kartoffeln.jpg',
          ),
        ],
      );
      app.extraOverrides = [iconServerOverride(server)];
      await tester.runAsync(
        () => app.kitchen.start(
          buildCookRun(
            id: 'recipe-soup',
            recipeId: 'soup',
            lines: [
              textLine(
                'line-0',
                '1 kg Kartoffeln',
                settlement: assigned({'k': 1000}),
              ),
              textLine('line-1', '1 l Gemüsebrühe'),
              textLine('line-2', '2 Zwiebeln'),
            ],
          ),
        ),
      );
      await app.start(tester);
      await app.openRecipe(tester, 'soup');
      await app.settle(tester);

      final row = _row(0);
      expect(row, findsOneWidget);
      // The photo cannot load in a widget test and then falls back to the
      // icon (G1, G15), so the test looks at the photo widget and its
      // address, not at the absence of a drawing.
      final photo = find.descendant(
        of: row,
        matching: find.byType(AppCachedNetworkImage),
      );
      expect(photo, findsOneWidget, reason: "The item's product photo.");
      expect(
        tester.widget<AppCachedNetworkImage>(photo).imageUrl,
        'https://example.test/kartoffeln.jpg',
      );
      // R1 (changed 2026-12-23): the state word, no "Aus deinem Vorrat
      // gewählt".
      expect(find.text('Aus deinem Vorrat gewählt'), findsNothing);
      expect(
        find.descendant(of: row, matching: find.text('bereit')),
        findsOneWidget,
      );
      await app.drainImageCache(tester);
    },
  );

  testWidgets(
    'R1: a cook run holds a Vorrat item without a photo chosen for the '
    "line: the row shows that item's icon, not the server's answer",
    (tester) async {
      // The server would answer `reis` for the food of the line; only the
      // chosen item, which carries `kartoffel`, can give `kartoffel`.
      final server = FakeItemIconServer(answers: {'Kartoffeln': 'reis'});
      final app = await CookbookAcceptance.open(
        recipes: [recipe],
        stock: [
          withStoredIcon(stockNamed('k', 'Rote Kartoffeln'), 'kartoffel'),
        ],
      );
      app.extraOverrides = [iconServerOverride(server)];
      await tester.runAsync(
        () => app.kitchen.start(
          buildCookRun(
            id: 'recipe-soup',
            recipeId: 'soup',
            lines: [
              textLine(
                'line-0',
                '1 kg Kartoffeln',
                settlement: assigned({'k': 1000}),
              ),
              textLine('line-1', '1 l Gemüsebrühe'),
              textLine('line-2', '2 Zwiebeln'),
            ],
          ),
        ),
      );
      await app.start(tester);
      await app.openRecipe(tester, 'soup');
      await app.settle(tester);

      final row = _row(0);
      expect(iconIn(row, 'kartoffel'), findsOneWidget);
      expect(iconIn(row, 'reis'), findsNothing);
      expect(
        find.descendant(of: row, matching: find.byType(AppCachedNetworkImage)),
        findsNothing,
        reason: 'The item has no photo.',
      );
    },
  );

  testWidgets(
    'R1: a cook run whose line is not answered yet shows the drawing',
    (tester) async {
      final server = _server();
      final app = await CookbookAcceptance.open(
        recipes: [recipe],
        stock: [stockNamed('k', 'Kartoffeln')],
      );
      app.extraOverrides = [iconServerOverride(server)];
      await tester.runAsync(
        () => app.kitchen.start(
          buildCookRun(
            id: 'recipe-soup',
            recipeId: 'soup',
            lines: [
              textLine('line-0', '1 kg Kartoffeln'),
              textLine('line-1', '1 l Gemüsebrühe'),
              textLine('line-2', '2 Zwiebeln'),
            ],
          ),
        ),
      );
      await app.start(tester);
      await app.openRecipe(tester, 'soup');
      await app.settle(tester);

      _expectIconRow(tester, 0);
    },
  );
}
