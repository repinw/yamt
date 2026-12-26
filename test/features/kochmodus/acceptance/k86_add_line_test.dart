// K86: "Zutat dazu" in the view "Zutaten" opens the typing, which understands
// what "Schreiben" understood before (K13, K51, K44).
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_step_lines.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_type_sheet.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_harness.dart';
import 'recipe_step_acceptance_harness.dart';

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  Future<void> type(WidgetTester tester, String text) async {
    await tester.enterText(find.byKey(KochmodusTypeSheet.fieldKey), text);
    // The button is on from the frame after the typing (K75).
    await tester.pump();
    await tester.tap(find.byKey(KochmodusTypeSheet.addKey));
    await harness.idle(tester);
  }

  final row = find.text('Zutat dazu');

  testWidgets('K86: the first row of the list is "Zutat dazu" with a plus, '
      'above the ingredients', (tester) async {
    await openExample(tester, harness, at: 3);

    await tapText(tester, harness, 'Zutaten');

    expect(row, findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(KochmodusStepLines.addLineKey),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Icon &&
              const [
                Icons.add,
                Icons.add_rounded,
                Icons.add_circle,
                Icons.add_circle_outline,
                Icons.add_circle_outline_rounded,
              ].contains(widget.icon),
        ),
      ),
      findsOneWidget,
      reason: 'a plus beside the words',
    );
    expect(
      tester.getTopLeft(row).dy,
      lessThan(
        tester
            .getTopLeft(find.textContaining('Reis', findRichText: true).first)
            .dy,
      ),
      reason: 'above the ingredients',
    );
  });

  testWidgets('K86: "Zutat dazu" is not on the step itself', (tester) async {
    await openExample(tester, harness, at: 3);

    expect(row, findsNothing);
  });

  testWidgets('K86: a tap opens the typing with its examples, one sheet only', (
    tester,
  ) async {
    await openExample(tester, harness, at: 3);
    await tapText(tester, harness, 'Zutaten');

    await tapText(tester, harness, 'Zutat dazu');

    expect(
      find.text('Schreib zum Beispiel „200 g Reis“ oder „3 EL Öl“.'),
      findsOneWidget,
    );
    expect(find.byType(KochmodusTypeSheet), findsOneWidget);
  });

  testWidgets('K86: a screen reader reads "Zutat dazu" as a button', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    try {
      await openExample(tester, harness, at: 3);
      await tapText(tester, harness, 'Zutaten');

      final node = tester.getSemantics(
        find.byKey(KochmodusStepLines.addLineKey),
      );
      expect(node.label, contains('Zutat dazu'));
      expect(node.flagsCollection.isButton, isTrue);
    } finally {
      handle.dispose();
    }
  });

  testWidgets('K86: "3 EL Mayo" for "2 EL Mayonnaise": "3 EL Mayonnaise", '
      '"statt 2 EL", no new line', (tester) async {
    await openGuide(tester, harness, assignedRecipe(), 1);
    await openTypingAtStep(tester, harness);

    await type(tester, '3 EL Mayo');
    await tapText(tester, harness, 'Schritt');

    final tile = find.byKey(tileKey('line-4'));
    expectTitle(tester, tile, '3 EL Mayonnaise');
    expect(joined(tester, tile), contains('statt 2 EL'));
    final run = await harness.storedRun(tester, 'recipe-t1');
    expect(run.lines, hasLength(5));
  });

  testWidgets('K86: "100 g Erbsen", no line of that name: a new line', (
    tester,
  ) async {
    await openExample(tester, harness, at: 3);
    await openTypingAtStep(tester, harness);

    await type(tester, '100 g Erbsen');

    final run = await stored(tester, harness);
    expect(run.lines, hasLength(kochenLines.length + 1));
    final added = run.lines.last;
    expect(added.origin, CookLineOrigin.cooking);
    expect(added.text, contains('Erbsen'));
  });

  for (final (typed, step) in [('weiter', 4), ('zurück', 2)]) {
    testWidgets('K86: "$typed" typed goes to step ${step + 1}', (tester) async {
      await openExample(tester, harness, at: 3);
      await openTypingAtStep(tester, harness);

      await type(tester, typed);

      expect((await stored(tester, harness)).guideStep, step);
    });
  }

  testWidgets('K86: "Timer 5 Minuten" typed starts a timer', (tester) async {
    await openExample(tester, harness, at: 3);
    await openTypingAtStep(tester, harness);

    await type(tester, 'Timer 5 Minuten');

    expect((await stored(tester, harness)).timers, hasLength(1));
  });

  testWidgets('K86: another member moves the step on while the sheet is '
      'open: "200 g Reis" still lands and shows', (tester) async {
    await openExample(tester, harness, at: 3);
    await openTypingAtStep(tester, harness);

    // The store moves on: the step goes from 4 to 5.
    await harness.store(
      tester,
      (await stored(tester, harness)).copyWith(guideStep: 4),
    );
    await harness.idle(tester);
    await type(tester, '200 g Reis');

    final run = await stored(tester, harness);
    expect(run.lineOf('line-0')!.weighed, 200, reason: 'the text is not lost');
    expect(run.guideStep, 4, reason: 'the other member stays at step 5');
    final shown =
        find.text('Geschrieben: 200 g Reis').evaluate().isNotEmpty ||
        find.textContaining('200 g', findRichText: true).evaluate().isNotEmpty;
    expect(shown, isTrue, reason: '"Geschrieben: ..." or the changed line');
  });
}
