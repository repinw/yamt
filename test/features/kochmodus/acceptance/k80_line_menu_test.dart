// K80: a tap on the text of a tile on "Bereitlegen" opens the menu of the
// line: the head, the entries by the state of the line, the small lines, and
// no "Kaufen" and no "Auswahl zurücknehmen".
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Icons;
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_line_menu_sheet.dart';

import '../kochmodus_fixtures.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_harness.dart';
import 'kochen_lines_harness.dart';
import 'line_menu_harness.dart';
import 'prep_tiles_harness.dart';
import 'recipe_step_acceptance_harness.dart';

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  Future<void> open(WidgetTester tester, int line) async {
    await openPrep(tester, harness);
    await openLineMenuOnMise(tester, harness, 'line-$line');
  }

  // The menu entries in the order they stand, top to bottom.
  List<String> entries(WidgetTester tester) {
    const all = [
      'Menge ändern',
      'Austauschen',
      'Nicht wiegen',
      'Doch wiegen',
      'Weglassen',
      'Doch dazugeben',
    ];
    final found =
        [
          for (final text in all)
            if (offers(text)) text,
        ]..sort(
          (a, b) => tester
              .getTopLeft(inLineMenu(find.text(a)))
              .dy
              .compareTo(tester.getTopLeft(inLineMenu(find.text(b))).dy),
        );
    return found;
  }

  testWidgets('K80: the amount and the name carry a small "›"', (tester) async {
    await openPrep(tester, harness);

    final arrow = find.descendant(
      of: prepText(1),
      matching: find.byIcon(Icons.chevron_right_rounded),
    );
    expect(arrow, findsOneWidget);
  });

  testWidgets('K80: the head shows the text without the bracket, the recipe '
      'amount and a close button', (tester) async {
    await open(tester, 1);

    expect(inLineMenu(textExactly('250 g Hörnchennudeln')), findsOneWidget);
    // The recipe says the same as the title: no small line (K80).
    expect(inLineMenu(find.textContaining('Im Rezept')), findsNothing);
    expect(find.byKey(KochmodusLineMenuSheet.closeKey), findsOneWidget);
  });

  testWidgets('K80: "Rinderhackfleisch" set to 400 g: the head says "400 g '
      'Rinderhackfleisch" and "Im Rezept 500 g"', (tester) async {
    await open(tester, 0);

    expect(inLineMenu(textExactly('400 g Rinderhackfleisch')), findsOneWidget);
    expect(inLineMenu(textExactly('Im Rezept 500 g')), findsOneWidget);
  });

  testWidgets('K80: a line as in the recipe has no "Im Rezept", also with a '
      'unit that is no weight ("1 Stange/n Lauch")', (tester) async {
    await open(tester, 3);

    expect(inLineMenu(textExactly('1 Stange/n Lauch')), findsOneWidget);
    expect(inLineMenu(find.textContaining('Im Rezept')), findsNothing);
  });

  testWidgets('K80: the head names the line without its bracket', (
    tester,
  ) async {
    await open(tester, 3);

    expect(inLineMenu(textExactly('1 Stange/n Lauch')), findsOneWidget);
    expect(inLineMenu(find.textContaining('feine Streifen')), findsNothing);
  });

  testWidgets('K80: a line without an amount shows nothing for "Im Rezept"', (
    tester,
  ) async {
    await open(tester, 11);

    expect(inLineMenu(find.textContaining('Im Rezept')), findsNothing);
  });

  testWidgets('K80: a normal line: "Menge ändern", "Nicht wiegen", '
      '"Weglassen" in this order', (tester) async {
    await open(tester, 1);

    expect(entries(tester), [
      'Menge ändern',
      'Austauschen',
      'Nicht wiegen',
      'Weglassen',
    ]);
  });

  testWidgets('K80: a left-out line: "Menge ändern", "Nicht wiegen", "Doch '
      'dazugeben"', (tester) async {
    await open(tester, 9);

    expect(entries(tester), [
      'Menge ändern',
      'Austauschen',
      'Nicht wiegen',
      'Doch dazugeben',
    ]);
  });

  testWidgets('K80: a line on "Nicht wiegen" (P43: "nicht gewogen"): "Menge '
      'ändern", "Austauschen", "Weglassen"', (tester) async {
    await open(tester, 7);

    expect(entries(tester), [
      'Menge ändern',
      'Austauschen',
      'Doch wiegen',
      'Weglassen',
    ]);
  });

  testWidgets('K80: a line "Wiegen" cannot open: "Nicht wiegen", "Weglassen"', (
    tester,
  ) async {
    await open(tester, 11);

    expect(entries(tester), ['Austauschen', 'Nicht wiegen', 'Weglassen']);
  });

  testWidgets('K80: no "Kaufen" and no "Auswahl zurücknehmen"', (tester) async {
    await open(tester, 1);

    for (final text in ['Kaufen', 'Auswahl zurücknehmen']) {
      expect(find.text(text), findsNothing, reason: text);
    }
  });

  testWidgets('K80: the small lines under the entries', (tester) async {
    await open(tester, 1);
    expect(
      inLineMenu(find.text('Auf der Waage oder eintippen')),
      findsOneWidget,
    );
    expect(inLineMenu(find.text('Etwas anderes nehmen')), findsOneWidget);
    expect(inLineMenu(find.text('Wir schätzen das Gewicht')), findsOneWidget);
    expect(inLineMenu(find.text('Kommt nicht rein')), findsOneWidget);
    await tester.tap(find.byKey(KochmodusLineMenuSheet.closeKey));
    await harness.idle(tester);

    await openLineMenuOnMise(tester, harness, 'line-9');
    expect(inLineMenu(find.text('Kommt wieder rein')), findsOneWidget);
    expect(inLineMenu(find.text('Doch wiegen')), findsNothing);
    await tester.tap(find.byKey(KochmodusLineMenuSheet.closeKey));
    await harness.idle(tester);

    await openLineMenuOnMise(tester, harness, 'line-7');
    expect(inLineMenu(find.text('Wieder wie vorher')), findsOneWidget);
    expect(inLineMenu(find.text('Wir schätzen das Gewicht')), findsNothing);
  });

  testWidgets('K80: "Menge ändern" closes the menu and opens "Wiegen"', (
    tester,
  ) async {
    await open(tester, 1);

    await tapLineEntry(tester, harness, 'Menge ändern');

    expect(lineMenu, findsNothing);
    expect(find.text('Wiegen'), findsOneWidget);
  });

  testWidgets('K80: "Weglassen" shows "weggelassen" on the tile, "Doch '
      'dazugeben" takes it back', (tester) async {
    await open(tester, 1);

    await tapLineEntry(tester, harness, 'Weglassen');
    expect(joined(tester, prepTile(1)), contains('weggelassen'));

    await openLineMenuOnMise(tester, harness, 'line-1');
    await tapLineEntry(tester, harness, 'Doch dazugeben');
    expect(joined(tester, prepTile(1)), isNot(contains('weggelassen')));
  });

  testWidgets('K80: "Nicht wiegen" gives "nicht gewogen" at the step', (
    tester,
  ) async {
    await open(tester, 1);

    await tapLineEntry(tester, harness, 'Nicht wiegen');
    await tapPlace(tester, harness, '1');

    final tile = find.byKey(tileKey('line-1'));
    expect(joined(tester, tile), contains('nicht gewogen'));
  });

  testWidgets('K80: a tap on the text of a left-out line opens its menu', (
    tester,
  ) async {
    await open(tester, 9);

    expect(lineMenu, findsOneWidget);
  });

  testWidgets('K80: a screen reader says "250 g Hörnchennudeln, Optionen"', (
    tester,
  ) async {
    await openPrep(tester, harness);

    expect(
      find.bySemanticsLabel('250 g Hörnchennudeln, Optionen'),
      findsOneWidget,
    );
  });

  testWidgets('K80: "Nicht wiegen" takes itself out of the menu, which then '
      'offers "Menge ändern", "Austauschen", "Doch wiegen" and "Weglassen"', (
    tester,
  ) async {
    await open(tester, 1);
    await tapLineEntry(tester, harness, 'Nicht wiegen');
    expect(lineMenu, findsNothing);

    await openLineMenuOnMise(tester, harness, 'line-1');

    expect(entries(tester), [
      'Menge ändern',
      'Austauschen',
      'Doch wiegen',
      'Weglassen',
    ]);
  });

  testWidgets('K80: "Weglassen" closes the menu', (tester) async {
    await open(tester, 1);

    await tapLineEntry(tester, harness, 'Weglassen');

    expect(lineMenu, findsNothing);
  });

  testWidgets('K80: "×" closes the menu and changes nothing', (tester) async {
    await open(tester, 1);
    final before = await stored(tester, harness);

    await tester.tap(find.byKey(KochmodusLineMenuSheet.closeKey));
    await harness.idle(tester);

    expect(lineMenu, findsNothing);
    expect(await stored(tester, harness), before);
  });

  // A line weighed in grams whose recipe amount is no weight: the title says
  // the weight, the small line the recipe's amount with its unit and food.
  for (final (line, food, weighed, title, recipe) in [
    (
      '1 Stange/n Lauch (in feine Streifen geschnitten)',
      'Lauch',
      120,
      '120 g Stange/n Lauch',
      'Im Rezept 1 Stange/n Lauch',
    ),
    ('2 Zwiebeln', 'Zwiebeln', 150, '150 g Zwiebeln', 'Im Rezept 2 Zwiebeln'),
  ]) {
    testWidgets('K80: "$line" weighed $weighed g: the head says "$title" and '
        '"$recipe", never "Im Rezept ${line.split(' ').first}"', (
      tester,
    ) async {
      await openLines(
        tester,
        harness,
        lines: [line],
        foods: [food],
        settlements: [
          assigned({'item': 500}),
        ],
        stock: [stockItem('item', 5000).copyWith(name: food)],
        edits: {0: (each) => each.copyWith(weighed: () => weighed)},
        mise: true,
      );

      await openLineMenuOnMise(tester, harness, 'line-0');

      expect(inLineMenu(textExactly(title)), findsOneWidget);
      expect(inLineMenu(textExactly(recipe)), findsOneWidget);
      expect(
        inLineMenu(textExactly('Im Rezept ${line.split(' ').first}')),
        findsNothing,
      );
    });
  }
}
