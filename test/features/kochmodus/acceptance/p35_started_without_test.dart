// P35: a line the cooking started without (the recipe ignores it) shows as
// "+" once the cook has taken it.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';

import '../kochmodus_fixtures.dart' show assigned;
import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_harness.dart';
import 'p33_harness.dart';

PreparedMeal _recipe() =>
    kochenRecipe().copyWith(ignoredRecipeIngredients: const ['1 TL Kümmel']);

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  Future<void> cooked(WidgetTester tester, CookRun run) async {
    await openEnd(tester, harness, run, recipe: _recipe());
    await finishCooking(tester, harness);
  }

  CookRun run({required bool taken}) => endRun(
    change: (run) {
      final weighed = run.weigh(lineId(hack), 400);
      return weighed.settle(
        lineId(kuemmel),
        taken ? assigned({'cream': 5}) : const LineOpen(),
      );
    },
  );

  testWidgets('P35: Kümmel taken: the card says "+ Kümmel"', (tester) async {
    await cooked(tester, run(taken: true));

    expect(inCard('Hack 400 statt 500 g · + Kümmel'), findsOneWidget);
  });
}
