// I1-I2: every recipe line shows the drawn icon of its food, else its letter,
// (I2 is tested on the new edit page, in i02_edit_page_icons_test.dart) (#967).
//
// Left out on purpose (question Q1 of #967 is open): the title of the recipe
// and of a meal. No test says anything about names other than the foods of
// the lines.
//
// Red for the right reason: no recipe row shows a drawn icon yet and the
// server is never asked. This file does not compile until the builder adds
// `AppItemPicture.iconKey` and `itemIconHttpClientProvider`.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/cookbook_new/presentation/cookbook_page.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_idea_sheet.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';

import '../../../helpers/fake_item_icon_server.dart';
import '../../../helpers/item_icon_finders.dart';
import 'assignment_harness.dart';

/// The six lines of I1.
const _lines = [
  '4 Eier',
  '400 g Rispentomaten',
  '1 rote Paprika',
  '1 Zwiebel',
  '2 EL Olivenöl',
  '1 TL Kreuzkümmel',
];

/// The food of each line: what may go to the server (core widgets G3; the
/// food of "1 rote Paprika" is "rote Paprika", derived from G3's rule that
/// amount and unit stay behind).
const _foods = [
  'Eier',
  'Rispentomaten',
  'rote Paprika',
  'Zwiebel',
  'Olivenöl',
  'Kreuzkümmel',
];
const _icons = ['ei', 'tomate', 'paprika', 'zwiebel', 'oel', 'gewuerz'];
const _letters = ['E', 'R', 'R', 'Z', 'O', 'K'];

FakeItemIconServer _server() => FakeItemIconServer(
  answers: {for (var i = 0; i < _foods.length; i++) _foods[i]: _icons[i]},
);

Finder _row(int index) =>
    find.byKey(ValueKey<String>('recipe-ingredient-$index'));

void _expectLetters(List<int> rows, [List<String> letters = _letters]) {
  for (final i in rows) {
    expect(letterIn(_row(i), letters[i]), findsOneWidget, reason: 'row $i');
    expect(anyIconIn(_row(i)), findsNothing, reason: 'row $i');
  }
}

void _expectDrawings() {
  for (var i = 0; i < _lines.length; i++) {
    expect(iconIn(_row(i), _icons[i]), findsOneWidget, reason: 'row $i');
  }
}

/// What went out: only the foods, each once, never an amount or a unit.
void _expectOnlyFoodsWentOut(FakeItemIconServer server) {
  final asked = server.askedNames;
  for (final food in _foods) {
    expect(
      asked.where((name) => name == food),
      hasLength(1),
      reason: '"$food" is asked exactly once.',
    );
  }
  for (final name in asked) {
    expect(
      _lines.contains(name),
      isFalse,
      reason: 'No whole line goes out: "$name".',
    );
    expect(
      RegExp(r'\d').hasMatch(name),
      isFalse,
      reason: 'No amount goes out: "$name".',
    );
    expect(
      RegExp(r'^(g|kg|ml|l|EL|TL)\b').hasMatch(name),
      isFalse,
      reason: 'No unit goes out: "$name".',
    );
  }
  expect(server.refusedPosts, isEmpty);
  expectOnlyNamesGoOut(server);
}

Future<AssignmentAcceptance> _open(
  FakeItemIconServer server, {
  List<PreparedMeal> recipes = const [],
  List<InventoryItem> stock = const [],
}) async {
  final z = await AssignmentAcceptance.open(recipes: recipes, stock: stock);
  z.app.extraOverrides = [...z.app.extraOverrides, iconServerOverride(server)];
  return z;
}

void main() {
  testWidgets(
    'I1: Selbst tippen: the letters first, then the six drawings; only the '
    'foods go out',
    (tester) async {
      final server = _server()..hold();
      final z = await _open(server);
      await z.app.start(tester);
      await z.app.typeWholeRecipe(tester, lines: _lines);
      await z.app.tapText(tester, 'Ohne Anleitung speichern');
      await z.app.openRecipe(tester, z.app.saved('Nudelsalat')!.id);
      await z.app.settle(tester);

      _expectLetters([0, 1, 2, 3, 4, 5]);

      server.release();
      await z.app.settle(tester);

      _expectDrawings();
      _expectOnlyFoodsWentOut(server);
    },
  );

  testWidgets('I1: Rezeptidee "Im Kochbuch speichern": the six drawings', (
    tester,
  ) async {
    final server = _server();
    final z = await _open(server);
    await z.app.start(tester);
    RecipeIdeaSheet.show(
      tester.element(find.byType(CookbookPage)),
      idea: (
        recipe: savedRecipe(id: 'idea', lines: _lines),
        imagePrompt: 'Ein Nudelsalat',
      ),
      onSaving: (_) {},
    ).ignore();
    await z.app.settle(tester);
    await z.app.tapText(tester, 'Im Kochbuch speichern');
    await z.app.openRecipe(tester, z.app.saved('Nudelsalat')!.id);
    await z.app.settle(tester);

    _expectDrawings();
    _expectOnlyFoodsWentOut(server);
  });

  testWidgets(
    'I1: a recipe that was already in the Kochbuch (scan, list, link, share) '
    'shows the six drawings on its page',
    (tester) async {
      final server = _server();
      final z = await _open(
        server,
        recipes: [savedRecipe(id: 'old', name: 'Alt', lines: _lines)],
      );
      await z.app.start(tester);
      await z.app.openRecipe(tester, 'old');
      await z.app.settle(tester);

      _expectDrawings();
      _expectOnlyFoodsWentOut(server);
    },
  );

  testWidgets(
    'I1: the server cannot be reached: the letters stay, no message, asked '
    'again at the next start',
    (tester) async {
      final server = _server()..postFault = IconServerFault.unreachable;
      final z = await _open(
        server,
        recipes: [savedRecipe(id: 'old', name: 'Alt', lines: _lines)],
      );
      await z.app.start(tester);
      await z.app.openRecipe(tester, 'old');
      await z.app.settle(tester);

      _expectLetters([0, 1, 2, 3, 4, 5]);
      expect(find.byType(SnackBar), findsNothing);
      expect(find.byType(MaterialBanner), findsNothing);

      server
        ..postFault = null
        ..requests.clear();
      await z.app.start(tester);
      await z.app.openRecipe(tester, 'old');
      await z.app.settle(tester);

      _expectDrawings();
      expect(
        server.askedNames,
        containsAll(_foods),
        reason: 'The next start asks again.',
      );
    },
  );

  testWidgets(
    'I1: the Vorrat holds "Zwiebel" with the icon `zwiebel`: "1 Zwiebel" '
    'shows it at once, "Zwiebel" is not sent',
    (tester) async {
      // The server would give `kartoffel` for "Zwiebel": only the Vorrat
      // item can give `zwiebel`. Held, so that nothing but the Vorrat can
      // answer.
      final server = _server()
        ..answers['Zwiebel'] = 'kartoffel'
        ..hold();
      final z = await _open(
        server,
        recipes: [savedRecipe(id: 'old', name: 'Alt', lines: _lines)],
        stock: [withStoredIcon(stockNamed('z', 'Zwiebel'), 'zwiebel')],
      );
      await z.app.start(tester);
      await z.app.openRecipe(tester, 'old');
      await z.app.settle(tester);

      expect(iconIn(_row(3), 'zwiebel'), findsOneWidget, reason: 'at once');
      _expectLetters([0, 1, 2, 4, 5]);

      server.release();
      await z.app.settle(tester);

      expect(iconIn(_row(3), 'zwiebel'), findsOneWidget);
      expect(iconIn(_row(3), 'kartoffel'), findsNothing);
      expect(
        server.askedNames.where((name) => name.toLowerCase() == 'zwiebel'),
        isEmpty,
        reason: '"Zwiebel" is known from the Vorrat and is not sent.',
      );
    },
  );

  // G3 / E58: a recipe line sends its food without any number and without a
  // unit directly after a number.
  testWidgets(
    'G3: "500 g Weizenmehl Type 405", "ca. 500 g Hackfleisch" and "200 g": '
    'what is sent, the letter first, the drawings stay after a restart '
    'without asking again',
    (tester) async {
      const lines = [
        '500 g Weizenmehl Type 405',
        'ca. 500 g Hackfleisch',
        '200 g',
      ];
      final server = FakeItemIconServer(
        answers: {'Weizenmehl Type': 'muesli', 'ca. Hackfleisch': 'hack'},
      )..hold();
      final z = await _open(
        server,
        recipes: [savedRecipe(id: 'mehl', name: 'Mehl', lines: lines)],
      );
      await z.app.start(tester);
      await z.app.openRecipe(tester, 'mehl');
      await z.app.settle(tester);

      expect(
        letterIn(_row(0), 'W'),
        findsOneWidget,
        reason: 'The letter first.',
      );

      server.release();
      await z.app.settle(tester);

      expect(iconIn(_row(0), 'muesli'), findsOneWidget);
      expect(iconIn(_row(1), 'hack'), findsOneWidget);
      expect(anyIconIn(_row(2)), findsNothing, reason: '"200 g" has no food.');
      expect(
        server.askedNames,
        unorderedEquals(['Weizenmehl Type', 'ca. Hackfleisch']),
        reason: 'No number and no unit goes out; "200 g" sends nothing.',
      );
      expect(server.refusedPosts, isEmpty);
      expectOnlyNamesGoOut(server);

      // After a restart the stored icons show without asking again.
      server
        ..requests.clear()
        ..hold();
      await z.app.start(tester);
      await z.app.openRecipe(tester, 'mehl');
      await z.app.settle(tester);

      expect(iconIn(_row(0), 'muesli'), findsOneWidget);
      expect(iconIn(_row(1), 'hack'), findsOneWidget);
      expect(server.askedNames, isEmpty, reason: 'Not asked again.');
      server.release();
    },
  );
}
