// K81: the sheet "Wiegen" of a line has the button "Optionen": it opens the
// menu of K80 without "Menge ändern". Not on the sheets that weigh a pot,
// change an estimate or set the time of a timer.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_estimates_sheet.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_line_menu_sheet.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_meal_box.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_step_lines.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_weigh_sheet.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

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

  Future<void> openWiegen(WidgetTester tester) async {
    await openPrep(tester, harness, mise: false);
    await tester.tap(find.byKey(tileKey('line-4')));
    await harness.idle(tester);
  }

  Future<void> type(WidgetTester tester, String digits) async {
    for (final digit in digits.split('')) {
      await tester.tap(
        find.byKey(KochmodusWeighSheet.digitKey(int.parse(digit))),
      );
      await tester.pump();
    }
  }

  testWidgets('K81: a tap on the tile opens "Wiegen" with the title and '
      'the button "Optionen"', (tester) async {
    await openWiegen(tester);

    expect(
      find.descendant(
        of: find.byType(KochmodusWeighSheet),
        matching: find.text('300 g Paprikaschote(n), rote'),
      ),
      findsOneWidget,
    );
    expect(weighOptions, findsOneWidget);
    expect(find.text('Optionen'), findsOneWidget);
  });

  testWidgets('K81: "Optionen" opens the menu of K80 without "Menge ändern"', (
    tester,
  ) async {
    await openWiegen(tester);

    await openWeighOptions(tester, harness);

    expect(offers('Menge ändern'), isFalse);
    expect(offers('Nicht wiegen'), isTrue);
    expect(offers('Weglassen'), isTrue);
  });

  testWidgets('K81: under the keypad no "Weglassen", "Doch dazugeben" or '
      '"Nicht wiegen"', (tester) async {
    await openWiegen(tester);

    expectOptionsBehindButton();
  });

  testWidgets('K81: an entry acts as in K80 and the sheet closes with it', (
    tester,
  ) async {
    await openWiegen(tester);

    await tapLineEntry(tester, harness, 'Weglassen');

    expect(find.byType(KochmodusWeighSheet), findsNothing);
    expect(lineMenu, findsNothing);
    final tile = find.byKey(tileKey('line-4'));
    expect(joined(tester, tile), contains('weggelassen'));
  });

  testWidgets('K81: a number typed before is not taken over', (tester) async {
    await openWiegen(tester);
    final before = (await stored(tester, harness)).lineOf('line-4')!.weighed;

    await type(tester, '12');
    await tapLineEntry(tester, harness, 'Nicht wiegen');

    expect((await stored(tester, harness)).lineOf('line-4')!.weighed, before);
  });

  testWidgets('K81: "×" of the menu leaves "Wiegen" open with what was '
      'typed', (tester) async {
    await openWiegen(tester);
    await type(tester, '12');

    await openWeighOptions(tester, harness);
    await tester.tap(find.byKey(KochmodusLineMenuSheet.closeKey));
    await harness.idle(tester);

    expect(lineMenu, findsNothing);
    expect(find.byKey(KochmodusWeighSheet.confirmKey), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(KochmodusWeighSheet),
        matching: find.textContaining('12'),
      ),
      findsWidgets,
    );
  });

  testWidgets('K81: the head of the menu from "Optionen" is the head of K80: '
      'the title as the tile says it, "Im Rezept 500 g" only when it differs', (
    tester,
  ) async {
    await openPrep(tester, harness, mise: false);
    await tester.tap(find.byKey(tileKey('line-0')));
    await harness.idle(tester);

    await openWeighOptions(tester, harness);

    expect(inLineMenu(textExactly('400 g Rinderhackfleisch')), findsOneWidget);
    expect(inLineMenu(textExactly('Im Rezept 500 g')), findsOneWidget);
  });

  testWidgets('K81: a line as in the recipe has no "Im Rezept" in the menu '
      'from "Optionen"', (tester) async {
    await openWiegen(tester);

    await openWeighOptions(tester, harness);

    expect(
      inLineMenu(textExactly('300 g Paprikaschote(n), rote')),
      findsOneWidget,
    );
    expect(inLineMenu(find.textContaining('Im Rezept')), findsNothing);
  });

  testWidgets('K81: from "Zutaten" the sheet has "Optionen" too', (
    tester,
  ) async {
    await openPrep(tester, harness, mise: false);
    await tapText(tester, harness, 'Zutaten');

    await tester.tap(find.byKey(KochmodusStepLines.weighKey('line-6')));
    await harness.idle(tester);

    expect(weighOptions, findsOneWidget);
  });

  testWidgets('K81: weighing a pot on "Fertig gekocht" has no "Optionen"', (
    tester,
  ) async {
    await openLines(
      tester,
      harness,
      lines: const ['1000 g Mehl'],
      foods: const ['Mehl'],
      settlements: [
        assigned({'flour': 1000}),
      ],
      stock: [stockItem('flour', 5000).copyWith(name: 'Mehl')],
      at: CookRunStep.portion,
      meals: const [
        CookMealDraft(
          potId: 'pan',
          name: 'Eintopf',
          count: 2,
          inPieces: false,
          grossWeight: 1477,
        ),
      ],
    );

    await tester.tap(find.byKey(KochmodusMealBox.weighKey('pan')));
    await harness.idle(tester);

    expect(find.byKey(KochmodusWeighSheet.confirmKey), findsOneWidget);
    expect(weighOptions, findsNothing);
  });

  testWidgets('K81: "Schätzung ändern" has no "Optionen"', (tester) async {
    await openPrep(tester, harness, mise: false);
    await tapPlace(tester, harness, 'Portionen');
    await tapText(tester, harness, 'Ansehen');

    await tester.tap(find.byKey(KochmodusEstimatesSheet.changeKey('line-6')));
    await harness.idle(tester);

    expect(find.text('Schätzung ändern'), findsOneWidget);
    expect(find.byKey(KochmodusWeighSheet.confirmKey), findsOneWidget);
    expect(weighOptions, findsNothing);
  });

  testWidgets('K81: "Andere Zeit" of a timer has no "Optionen"', (
    tester,
  ) async {
    await openExample(tester, harness);
    await tester.tap(find.byKey(const Key('kochmodus-free-timer')));
    await harness.idle(tester);
    await tester.tap(find.text('Andere Zeit'));
    await harness.idle(tester);

    expect(find.byKey(KochmodusWeighSheet.confirmKey), findsOneWidget);
    expect(weighOptions, findsNothing);
  });
}
