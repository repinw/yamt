import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import '../presentation/kochmodus_page_harness.dart';
import 'recipe_step_acceptance_harness.dart';

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  Future<void> close(WidgetTester tester) =>
      tester.pumpWidget(const SizedBox.shrink());

  void expectState(WidgetTester tester, Finder tile, String state) {
    expect(
      find.descendant(of: tile, matching: textExactly(state)),
      findsOneWidget,
      reason: 'state $state',
    );
  }

  testWidgets('K17: "1 Dose Mais" shows "≈ 285 g" and "wiegen" for the '
      'recipe own portions', (tester) async {
    await openGuide(tester, harness, assignedRecipe(), 1);

    final tile = find.byKey(tileKey('line-3'));
    expect(joined(tester, tile), contains('≈ 285 g'));
    expect(joined(tester, tile), isNot(contains('Gewicht fehlt')));
    expectState(tester, tile, 'wiegen');
    await close(tester);
  });

  testWidgets('K17: the same for "1 Dose Thunfisch" (≈ 150 g)', (tester) async {
    await openGuide(tester, harness, assignedRecipe(), 1);

    final tile = find.byKey(tileKey('line-2'));
    expect(joined(tester, tile), contains('≈ 150 g'));
    expectState(tester, tile, 'wiegen');
    await close(tester);
  });

  testWidgets('K17: cooked for twice the portions "Mais" shows "≈ 570 g"', (
    tester,
  ) async {
    final recipe = assignedRecipe();
    addRecipe(harness, recipe);
    await harness.stock(tester, noodleStock());
    final run = guideRun(recipe, 1).copyWith(portions: 8);
    await harness.store(tester, run);
    await harness.pumpRun(tester, run.id, locale: const Locale('de'));

    final tile = find.byKey(tileKey('line-3'));
    expect(joined(tester, tile), contains('≈ 570 g'));
    expectState(tester, tile, 'wiegen');
    await close(tester);
  });

  testWidgets('K17: with no estimate for the line "Mais" shows "Gewicht '
      'fehlt" and "wiegen"', (tester) async {
    await openGuide(tester, harness, assignedRecipe(lineWeights: {}), 1);

    final tile = find.byKey(tileKey('line-3'));
    expect(joined(tester, tile), contains('Gewicht fehlt'));
    expect(joined(tester, tile), isNot(contains('≈')));
    expectState(tester, tile, 'wiegen');
    await close(tester);
  });
}
