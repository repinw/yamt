import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/features/inventory/presentation/models/recipe_food_pick.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_page.dart';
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

  Future<void> open(WidgetTester tester) async {
    final recipe = assignedRecipe(
      ingredients: const ['Salz'],
      steps: const ['Salz zugeben.'],
      stepLines: const [
        [(0, 'Salz')],
      ],
      lineWeights: const {},
    );
    addRecipe(harness, recipe);
    await harness.stock(tester, const []);
    final run = buildCookRun(
      step: CookRunStep.cook,
      pots: CookPotsChosen(pots: const [pan], inCans: false),
      steps: recipe.recipeInstructions,
      lines: [textLine('line-0', 'Salz', settlement: const LineIgnored())],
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
    answer = () => newPackFood(namedStock('salt', 'Salz', 500), amount: 500);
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
}
