import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/features/inventory/presentation/models/recipe_food_pick.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_page.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_item_picker_sheet.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_portion_line.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import '../../recipes/cook_run_fixtures.dart';
import '../kochmodus_fixtures.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import '../presentation/kochmodus_held_support.dart';
import '../presentation/kochmodus_page_harness.dart';
import 'kochen_harness.dart';
import 'recipe_step_acceptance_harness.dart';

// K41: 5 g typed on "Salz" with an empty Vorrat: the product search opens
// instead of the picker, and the typed grams arrive with the found food.
const _pickKey = Key('pick-food');

void main() {
  late KochmodusCookingHarness harness;
  RecipeFoodPick Function()? answer;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
    answer = null;
  });

  Future<void> open(
    WidgetTester tester, {
    List<CookMealDraft> meals = const [],
    String food = 'Salz',
  }) async {
    final recipe = assignedRecipe(
      ingredients: [food],
      steps: ['$food zugeben.'],
      stepLines: [
        [(0, food)],
      ],
      lineWeights: const {},
    );
    addRecipe(harness, recipe);
    await harness.stock(tester, const []);
    final run = buildCookRun(
      step: CookRunStep.cook,
      pots: CookPotsChosen(pots: const [pan], inCans: false),
      steps: recipe.recipeInstructions,
      meals: meals,
      lines: [textLine('line-0', food, settlement: const LineIgnored())],
    ).useGuide(on: true).guideTo(0);
    await harness.store(tester, run);
    await openPage(
      tester,
      harness,
      const KochmodusPage.run(runId: kochenRunId),
      locale: const Locale('de'),
      routes: [
        GoRoute(
          path: AppRoutes.homeFoodPick,
          builder: (context, state) => Scaffold(
            body: TextButton(
              key: _pickKey,
              onPressed: () => context.pop<RecipeFoodPick>(answer!()),
              child: const Text('pick'),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> typeFive(WidgetTester tester) async {
    await tester.tap(find.byKey(tileKey('line-0')));
    await harness.idle(tester);
    final sheet = find.byType(BottomSheet);
    await tester.tap(find.descendant(of: sheet, matching: find.text('5')));
    await tester.pump();
    await tester.tap(
      find.descendant(of: sheet, matching: find.text('5 g übernehmen')),
    );
    await harness.idle(tester);
  }

  testWidgets('K41: the product search opens instead of the picker', (
    tester,
  ) async {
    await open(tester);

    await typeFive(tester);

    expect(find.byKey(_pickKey), findsOneWidget);
    expect(find.text('Welches nimmst du?'), findsNothing);
  });

  testWidgets('K41: the typed 5 g arrive with the found food', (tester) async {
    answer = () => newPackFood(
      namedStock('salt', 'Salz', 500).copyWith(weight: '500 g'),
      amount: 500,
    );
    await open(tester);

    await typeFive(tester);
    await tester.tap(find.byKey(_pickKey));
    await harness.idle(tester);

    final line = (await stored(tester, harness)).lineOf('line-0')!;
    expect(line.settlement, isA<LineAssigned>());
    final take = (line.settlement as LineAssigned).takes.single;
    expect(take.itemId, isNot(isEmpty));
    expect(take.amount, 5);
    expect(line.weighed, 5);
  });

  // The found food has no size (counted in packs): nobody knows how much of
  // the pack 5 g are, so the line takes nothing and the end waits for it
  // (`CookLineWithoutTake`). Whatever the line is called.
  Future<void> foundWithoutSize(
    WidgetTester tester, {
    required String food,
  }) async {
    answer = () => newPackFood(namedStock('pack', food, 500), amount: 500);
    await open(
      tester,
      food: food,
      meals: const [
        CookMealDraft(
          potId: 'pan',
          name: 'Eintopf',
          count: 2,
          inPieces: false,
          grossWeight: 1077 + 400,
        ),
      ],
    );
    await typeFive(tester);
    await tester.tap(find.byKey(_pickKey));
    await harness.idle(tester);
    // The pot holds another food (it came in after the search), so the pot is
    // not empty and the page can name the line that holds the end.
    await harness.stock(tester, [stockItem('flour', 1000)]);
    await tester.runAsync(
      () => harness.cook.inventory.replaceItems(harness.cook.inventory.items),
    );
    await tester.runAsync(
      () => harness.cook.runs.mutate(
        kochenRunId,
        (run) => run.addLine(
          cookedLine(
            'line-flour',
            '200 g Mehl',
            settlement: assigned({'flour': 200}),
          ),
        ),
      ),
    );
    await harness.idle(tester);
  }

  Finder toStock() => find.ancestor(
    of: find.text('In den Vorrat legen'),
    matching: find.bySubtype<ButtonStyleButton>(),
  );

  String waits(String food) =>
      '$food: anderes Lebensmittel wählen oder entfernen';

  void expectFinishes(WidgetTester tester, String food) {
    expect(toStock(), findsOneWidget);
    expect(tester.widget<ButtonStyleButton>(toStock()).onPressed, isNotNull);
    expect(find.text(waits(food)), findsNothing);
  }

  for (final food in ['Salz', 'Petersilie']) {
    testWidgets('K41: a found food without a size: the line "$food" weighs '
        '5 g, the end waits and the page names this line', (tester) async {
      await foundWithoutSize(tester, food: food);

      expect((await stored(tester, harness)).lineOf('line-0')!.weighed, 5);
      await tapPlace(tester, harness, 'Portionen');
      expect(toStock(), findsOneWidget);
      expect(tester.widget<ButtonStyleButton>(toStock()).onPressed, isNull);
      expect(find.text(waits(food)), findsOneWidget);
    });

    for (final way in ['Nicht wiegen', 'Weglassen']) {
      testWidgets('K41: "$way" on the line "$food" lets the cooking '
          'finish', (tester) async {
        await foundWithoutSize(tester, food: food);
        await tapPlace(tester, harness, '1');
        await tester.tap(find.byKey(tileKey('line-0')));
        await harness.idle(tester);
        final sheet = find.byType(BottomSheet);
        expect(
          find.descendant(of: sheet, matching: find.text(way)),
          findsOneWidget,
          reason: 'a way out: "$way"',
        );
        await tester.tap(find.descendant(of: sheet, matching: find.text(way)));
        await harness.idle(tester);

        await tapPlace(tester, harness, 'Portionen');

        expectFinishes(tester, food);
      });
    }

    testWidgets('K41: removing the line "$food" lets the cooking finish', (
      tester,
    ) async {
      await foundWithoutSize(tester, food: food);
      await tapPlace(tester, harness, 'Portionen');
      final remove = find.byKey(KochmodusPortionLine.removeKey('line-0'));
      await tester.ensureVisible(remove);
      await harness.idle(tester);
      await tester.tap(remove);
      await harness.idle(tester);

      expectFinishes(tester, food);
    });

    testWidgets('K41: another food, kept in g, for the line "$food" lets '
        'the cooking finish and the 5 g stay', (tester) async {
      await foundWithoutSize(tester, food: food);
      await harness.stock(tester, [
        stockItem('sized', 1000).copyWith(name: food),
      ]);
      await tester.runAsync(
        () => harness.cook.inventory.replaceItems(harness.cook.inventory.items),
      );
      await tapPlace(tester, harness, 'Portionen');
      final edit = find.byKey(KochmodusPortionLine.editKey('line-0'));
      await tester.ensureVisible(edit);
      await harness.idle(tester);
      await tester.tap(edit);
      await harness.idle(tester);

      expect(find.text('Zutat ändern'), findsOneWidget);
      expect(find.text('Was hast du da?'), findsNothing, reason: 'no keypad');
      await tester.tap(find.text('Hab ich'));
      await harness.idle(tester);
      expect(find.text('Welches nimmst du?'), findsOneWidget);
      await tester.tap(find.byKey(KochmodusItemPickerSheet.rowKey('sized')));
      await harness.idle(tester);

      final line = (await stored(tester, harness)).lineOf('line-0')!;
      expect(line.weighed, 5, reason: 'the 5 g stay');
      expect(line.settlement, isA<LineAssigned>());
      final takes = (line.settlement as LineAssigned).takes;
      expect(takes.single.itemId, 'sized');
      expect(takes.single.amount, 5);
      await tapPlace(tester, harness, 'Portionen');
      expectFinishes(tester, food);
    });
  }
}
