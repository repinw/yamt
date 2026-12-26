import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_to_weigh.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_weigh_sheet.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';

import '../../../helpers/item_icon_finders.dart';
import '../acceptance/line_menu_harness.dart';
import '../acceptance/recipe_step_acceptance_harness.dart';
import 'kochmodus_cooking_harness.dart';
import 'kochmodus_page_harness.dart';

// The step with four lines: line-1 Zwiebel (a piece, its weight a guess),
// line-2 Thunfisch and line-3 Mais (cans, no weight), line-4 "2 EL
// Mayonnaise" (spoons, its weight a guess).
const _mixStep = 1;

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  Future<void> open(
    WidgetTester tester, {
    CookRun Function(CookRun run)? change,
    int step = _mixStep,
    Map<String, int> lineWeights = noodleEstimates,
  }) async {
    final recipe = assignedRecipe(lineWeights: lineWeights);
    addRecipe(harness, recipe);
    await harness.stock(tester, noodleStock());
    final run = change?.call(guideRun(recipe, step)) ?? guideRun(recipe, step);
    await harness.store(tester, run);
    await harness.pumpRun(tester, run.id, locale: const Locale('de'));
  }

  Future<void> close(WidgetTester tester) =>
      tester.pumpWidget(const SizedBox.shrink());

  Finder tile(String id) => find.byKey(tileKey(id));

  testWidgets('a tile per assigned line, with the letter of its food, the '
      'amount with the food name and a tip under all of them', (tester) async {
    await open(tester);

    expect(allTiles, findsNWidgets(4));
    for (final (id, name, letter) in [
      ('line-1', '1 Zwiebel', 'Z'),
      ('line-2', '1 Dose Thunfisch', 'T'),
      ('line-3', '1 Dose Mais', 'M'),
      ('line-4', '2 EL Mayonnaise', 'M'),
    ]) {
      expect(letterIn(tile(id), letter), findsOneWidget, reason: id);
      expectTitle(tester, tile(id), name, reason: id);
    }
    expect(find.textContaining('Tipp auf eine Zutat'), findsNothing);
    await close(tester);
  });

  testWidgets('a guessed weight reads "≈" and "wiegen"', (tester) async {
    await open(tester);

    final onion = joined(tester, tile('line-1'));
    expect(onion, contains('≈'));
    expect(onion, contains('wiegen'));
    await close(tester);
  });

  testWidgets('a weighed line reads its weight without "≈" and without a '
      'state', (tester) async {
    await open(tester, change: (run) => run.weigh('line-1', 90));

    final text = joined(tester, tile('line-1'));
    expect(text, matches(RegExp(r'90\s*g\b')));
    expect(text, isNot(contains('≈')));
    expect(text, isNot(contains('wiegen')));
    expect(text, isNot(contains('statt')));
    await close(tester);
  });

  testWidgets('an amount the cook said reads "statt" and the recipe\'s '
      'amount', (tester) async {
    await open(tester, change: (run) => run.withAmount('line-4', 3));

    final text = joined(tester, tile('line-4'));
    expect(text, contains('statt 2 EL'));
    expect(text, isNot(contains('wiegen')));
    await close(tester);
  });

  testWidgets('K41: a left-out line reads that, and its tile opens the sheet '
      'with "Doch dazugeben"', (tester) async {
    await open(
      tester,
      change: (run) => run.settle('line-3', const LineIgnored()),
    );

    final text = joined(tester, tile('line-3'));
    expect(text, anyOf(contains('weggelassen'), contains('nicht gewogen')));
    expect(text, isNot(contains('wiegen')));

    await tester.tap(tile('line-3'));
    await harness.idle(tester);

    expect(find.byKey(KochmodusWeighSheet.confirmKey), findsOneWidget);
    // K81: the entries stand behind "Optionen", "Doch dazugeben" in the place
    // of "Weglassen".
    expectOptionsBehindButton();
    await openWeighOptions(tester, harness);
    expect(offers('Doch dazugeben'), isTrue);
    expect(offers('Weglassen'), isFalse);
    await close(tester);
  });

  testWidgets('a tap on a weighable tile opens "Wiegen" of that line', (
    tester,
  ) async {
    await open(tester);

    await tester.tap(tile('line-1'));
    await harness.idle(tester);

    expect(find.byKey(KochmodusWeighSheet.confirmKey), findsOneWidget);
    expect(
      joined(tester, find.byType(KochmodusWeighSheet)),
      contains('Zwiebel'),
    );
    await close(tester);
  });

  testWidgets('"Noch zu wiegen" leaves out the lines that have a tile in '
      'the step', (tester) async {
    await open(tester);

    for (final id in ['line-1', 'line-2', 'line-3', 'line-4']) {
      expect(
        find.byKey(KochmodusToWeigh.chipKey(id)),
        findsNothing,
        reason: '$id has its tile',
      );
    }
    await close(tester);
  });

  testWidgets('K39: a step has no "Noch zu wiegen", also for a line that has '
      'no tile in it', (tester) async {
    // Step 0 names no line, so no tile stands; the spoon line, whose weight
    // is a guess, used to wait in "Noch zu wiegen" on the step. Since K39
    // only the cooking list and "Ansehen" on Portionen name it.
    await open(tester, step: 0);

    expect(allTiles, findsNothing);
    expect(find.byKey(KochmodusToWeigh.chipKey('line-4')), findsNothing);
    expect(find.byType(KochmodusToWeigh), findsNothing);
    await close(tester);
  });

  group('"Wiegen" of a line whose weight is missing', () {
    // line-2 is a can of tuna: no weight, the recipe says 150 g.
    String sheetText(WidgetTester tester) => joined(
      tester,
      find.byType(KochmodusWeighSheet),
    ).replaceAll(RegExp(r'\s+'), ' ');

    testWidgets("K41: says the recipe's estimate in the second line, no key "
        'takes it', (tester) async {
      await open(tester);

      await tester.tap(tile('line-2'));
      await harness.idle(tester);

      expect(
        sheetText(tester),
        contains('Wiegen ist freiwillig. Sonst rechnen wir mit ≈ 150 g.'),
      );
      expect(sheetText(tester), isNot(contains('Etwa')));
      expect(find.text('150 g'), findsNothing);
      await close(tester);
    });

    testWidgets('K41: without an estimate it asks "Wie viel hast du '
        'genommen?"', (tester) async {
      await open(tester, lineWeights: const {});

      await tester.tap(tile('line-2'));
      await harness.idle(tester);

      expect(sheetText(tester), contains('Wie viel hast du genommen?'));
      expect(sheetText(tester), isNot(contains('Sonst rechnen wir')));
      await close(tester);
    });
  });
}
