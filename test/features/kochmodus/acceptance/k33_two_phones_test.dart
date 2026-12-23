import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_page.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import '../presentation/kochmodus_page_harness.dart';
import 'kochen_harness.dart';
import 'recipe_step_acceptance_harness.dart';

// K33, two members of the household with the same cooking open: Ben's page
// does not follow Anna when she goes back, and follows her when she goes on.
// Anna's writes arrive as writes of another device.
void main() {
  late KochmodusCookingHarness harness;
  late List<bool> wake;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
    wake = <bool>[];
  });

  // Ben's page on step 4.
  Future<void> openBen(WidgetTester tester) async {
    final recipe = kochenRecipe();
    addRecipe(harness, recipe);
    await harness.stock(tester, noodleStock());
    await harness.store(tester, kochenRun(recipe, at: 3));
    await openPage(
      tester,
      harness,
      const KochmodusPage.run(runId: kochenRunId),
      wake: wake,
      locale: const Locale('de'),
    );
  }

  Future<void> annaWrites(
    WidgetTester tester,
    CookRun Function(CookRun run) edit,
  ) async {
    await tester.runAsync(() => harness.cook.runs.mutate(kochenRunId, edit));
    await harness.idle(tester);
  }

  testWidgets('K33: Anna goes back to "Utensilien": Ben stays on step 4 and '
      'his screen stays on', (tester) async {
    await openBen(tester);
    expect(onStep(4), findsOneWidget);
    expect(wake, [true]);

    await annaWrites(tester, (run) => run.toStep(CookRunStep.pots));

    expect(onStep(4), findsOneWidget);
    expect(onUtensils, findsNothing);
    expect(wake, [true], reason: 'the screen never went off');
  });

  testWidgets('K33: Anna goes on to a later place: Ben follows', (
    tester,
  ) async {
    await openBen(tester);

    await annaWrites(tester, (run) => run.guideTo(5));

    expect(onStep(6), findsOneWidget);
  });
}
