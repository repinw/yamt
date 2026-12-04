// Z3-Z4: the AI is asked once per recipe, and old recipes get their
// assignment once, without the cook.
//
// Red because the types of the AI assignment do not exist yet: this file
// does not compile until the builder adds the plan's names (allowed for Z
// files). Once they exist, Z4 is red for behaviour (old recipes get nothing)
// and Z3 guards against asking twice.
import 'package:flutter_test/flutter_test.dart';

import 'assignment_harness.dart';

void main() {
  const lines = ['200 g Nudeln', '1 Dose Mais'];
  const steps = ['Nudeln kochen.'];

  testWidgets(
    'Z3: a recipe with its assignment is not asked again on the recipe page, '
    'in "Vorbereiten", or after a second start',
    (tester) async {
      final z = await AssignmentAcceptance.open(
        recipes: [
          savedRecipe(
            lines: lines,
            steps: steps,
            assignment: assignmentOf(
              lines,
              steps,
              symbols: ['pasta', 'can'],
              stepLines: [
                [(0, 'Nudeln')],
              ],
            ),
          ),
        ],
      );
      await z.app.start(tester);
      expect(z.ai.calls, 0, reason: 'At the first start.');

      await z.app.openRecipe(tester, 'recipe-1');
      await z.app.tapText(tester, 'Vorbereiten');
      expect(z.ai.calls, 0, reason: 'After preparing it.');

      await z.app.start(tester);
      expect(z.ai.calls, 0, reason: 'After opening the app again.');
    },
  );

  testWidgets('Z4: old recipes get their assignment once, on their own', (
    tester,
  ) async {
    final z = await AssignmentAcceptance.open(
      recipes: [
        savedRecipe(id: 'alt-1', name: 'Alt eins', lines: lines, steps: steps),
        savedRecipe(
          id: 'alt-2',
          name: 'Alt zwei',
          lines: ['500 g Reis'],
          steps: ['Kochen.', 'Servieren.'],
        ),
        savedRecipe(
          id: 'neu',
          name: 'Schon fertig',
          lines: lines,
          steps: steps,
          assignment: assignmentOf(lines, steps, symbols: ['pasta', 'can']),
        ),
      ],
    );

    await z.app.start(tester);

    expect(z.ai.calls, 2, reason: 'Two recipes lacked their assignment.');
    expect(
      z.ai.inputs.map((input) => input['name']),
      unorderedEquals(['Alt eins', 'Alt zwei']),
      reason: 'The recipe that had its assignment is not asked.',
    );
    expect(z.assignment('alt-1')!.lines, hasLength(2));
    expect(z.assignment('alt-1')!.steps, hasLength(1));
    expect(z.assignment('alt-2')!.lines, hasLength(1));
    expect(z.assignment('alt-2')!.steps, hasLength(2));

    await z.app.start(tester);

    expect(z.ai.calls, 2, reason: 'A second start fills in nothing again.');
  });
}
