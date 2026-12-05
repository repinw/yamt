import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_voice_bar.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';

import '../acceptance/recipe_step_acceptance_harness.dart';
import 'kochmodus_cooking_harness.dart';
import 'kochmodus_page_harness.dart';

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  testWidgets('with the guide step past the end the voice bar uses the lines '
      'of the last step: "3 EL Mayo" replaces the amount', (tester) async {
    const lines = ['1 Zwiebel', '2 EL Mayonnaise'];
    final recipe = assignedRecipe(
      ingredients: lines,
      steps: ['Zwiebel würfeln.', 'Mayonnaise unterrühren.'],
      symbols: [for (final _ in lines) noodleSymbols.first],
      stepLines: [
        [(0, 'Zwiebel')],
        [(1, 'Mayonnaise')],
      ],
      lineWeights: const {},
    );
    addRecipe(harness, recipe);
    await harness.stock(tester, noodleStock());
    final run = guideRun(recipe, 1).copyWith(guideStep: 5);
    await harness.store(tester, run);
    await harness.pumpRun(tester, run.id, locale: const Locale('de'));

    await tester.tap(find.byKey(KochmodusVoiceBar.speakKey));
    await harness.idle(tester);
    harness.voice.say('3 EL Mayo');
    await harness.idle(tester);

    final stored = await harness.storedRun(tester, 'recipe-t1');
    expect(stored.lineOf('line-1')!.amount, 3);
    expect(stored.lineOf('line-0')!.amount, isNull);
    expect(
      stored.lines.where((line) => line.origin == CookLineOrigin.cooking),
      isEmpty,
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
