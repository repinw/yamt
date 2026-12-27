// FF2 and K48 at the eat page: the meal that "Jetzt essen" opens straight
// from the end of its cooking shows no photo card (the end page asked
// already); the same meal opened from the Vorrat shows it. The cooking ends
// through the real finish service, so the last cooking links meal and recipe.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/features/kochmodus/application/cook_run_finish_service.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import '../../kochmodus/application/cook_services_harness.dart';
import '../../kochmodus/kochmodus_fixtures.dart';
import '../../recipes/cook_run_fixtures.dart';
import 'acceptance_harness.dart';
import 'ff_card_harness.dart';
import 'list_harness.dart';

const _pot = CookMealDraft(
  potId: 'pot-a',
  name: 'Eintopf',
  count: 4,
  inPieces: false,
  grossWeight: 1200,
);

// The id of the meal that a real "Fertig" of "Eintopf" stored; the app runs.
Future<String> _cooked(WidgetTester tester, CookbookAcceptance app) async {
  final run = withoutPicture(
    buildCookRun(
      step: CookRunStep.portion,
      pots: CookPotsChosen(pots: const [cookPotA], inCans: false),
      steps: const [],
      meals: const [_pot],
      lines: [
        textLine('l-flour', '200 g Mehl', settlement: assigned({'flour': 200})),
      ],
    ),
  );
  await tester.runAsync(() => app.kitchen.stock([stockItem('flour', 1000)]));
  await app.kitchen.createRunAndWait(tester, run);
  final summary = await CookHarness.inApp(
    tester,
    app.container.read(cookRunFinishServiceProvider).finish(run.id),
  );
  await app.settle(tester);
  return summary.meals.single.id;
}

Future<CookbookAcceptance> _open(WidgetTester tester) async {
  final app = await CookbookAcceptance.open(
    recipes: [
      listRecipe('t1', 'Eintopf', lines: const ['200 g Mehl']),
    ],
  );
  await app.start(tester);
  return app;
}

void main() {
  testWidgets('FF2: the eat page opened right after cooking ("Jetzt essen") '
      'shows no card', (tester) async {
    final app = await _open(tester);
    final mealId = await _cooked(tester, app);

    app.router.go(AppRoutes.homeInventoryMealPath(mealId, afterCooking: true));
    await app.settle(tester);

    expect(find.text('Eintopf'), findsWidgets, reason: 'the eat page is open');
    expect(photoCard, findsNothing);
    await app.drainImageCache(tester);
  });

  testWidgets('FF2: the same meal opened from the Vorrat shows the card', (
    tester,
  ) async {
    final app = await _open(tester);
    final mealId = await _cooked(tester, app);

    app.router.go(AppRoutes.homeInventoryMealPath(mealId));
    await app.settle(tester);

    expect(find.text('Eintopf'), findsWidgets, reason: 'the eat page is open');
    expect(photoCard, findsOneWidget);
    await app.drainImageCache(tester);
  });
}
