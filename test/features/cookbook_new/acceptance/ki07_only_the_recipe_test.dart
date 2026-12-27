// KI7: only the recipe goes to the AI: its lines and its steps, nothing about
// the person or the household, and not the recipe's name.
//
// Not testable here: "the request asks for a picture without writing" (the
// criterion names no wording; see the report). Red for the right reason
// today: no request is made, `ai.prompts` is empty.
import 'package:flutter_test/flutter_test.dart';

import 'ki_harness.dart';

void main() {
  testWidgets('KI7: the request holds the lines and the steps and nothing '
      'else of the person, the household or the name', (tester) async {
    final stage = await PictureStage.open(
      recipes: [
        pictureRecipe('r1', name: 'Shakshuka von davidzeff').copyWith(
          recipeIngredients: ['3 Eier', '400 g Tomaten'],
          recipeInstructions: ['Zwiebeln anbraten', 'Eier stocken lassen'],
        ),
      ],
    );
    stage
      ..displayName = 'Wanda Zufallsname'
      ..email = 'wanda.zufall@example.test'
      ..uid = 'uid-geheim-4711';
    await stage.start(tester);

    expect(stage.ai.calls, 1);
    final request = stage.ai.prompts.single;
    for (final dish in ['3 Eier', '400 g Tomaten', 'Zwiebeln anbraten']) {
      expect(request, contains(dish), reason: 'the dish: $dish');
    }
    expect(request, contains('Eier stocken lassen'));
    for (final secret in [
      'davidzeff',
      'Shakshuka',
      'Wanda',
      'Zufallsname',
      'wanda.zufall',
      'example.test',
      'uid-geheim',
      '4711',
    ]) {
      expect(
        request.toLowerCase(),
        isNot(contains(secret.toLowerCase())),
        reason: 'the request must not hold "$secret"',
      );
    }
    await stage.finish(tester);
  });
}
