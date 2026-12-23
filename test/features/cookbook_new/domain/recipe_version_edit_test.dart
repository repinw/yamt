import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_version_edit.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/recipe_ai_assignment.dart';

import '../acceptance/version_harness.dart';

// What a Fassung carries over from the Fassung it starts from (Z7, F9). The
// factor of a line is its new amount divided by its old amount.
void main() {
  final idea = originalRecipe();
  final hand = originalRecipe(hasLineValues: false);
  final sumKcal = lineKcal.fold<double>(0, (a, b) => a + b);

  group('nothing changed', () {
    test('Z7: every carried value is the same and nothing is asked', () {
      final content = contentOf(idea, keepAll(idea));

      expect(content.portions, 4);
      expect(content.ingredients, originalLines);
      expect(content.steps, originalSteps);
      expect(content.lineWeights, idea.recipeLineWeights);
      expect(content.amountConversions, idea.recipeIngredientAmountConversions);
      expect(content.estimate, idea.recipeEstimate);
      expect(content.assignment, idea.recipeAiAssignment);
      expect(content.needsEstimate, isFalse);
      expect(content.needsAssignment, isFalse);
    });
  });

  group("one line's amount, a Rezeptidee (values per line)", () {
    final content = contentOf(
      idea,
      editLines(idea, amount: {3: ('2 Zwiebeln', 2)}),
    );
    final lines = [...originalLines]..[3] = '2 Zwiebeln';

    test(
      'Z7: the line values scale by the factor and the sum is recomputed',
      () {
        final estimate = content.estimate!;
        expect(estimate.isFor(lines, 4), isTrue);
        expect(estimate.lines, hasLength(5));
        expect(estimate.lines![3].kcal, closeTo(80, 0.001));
        expect(estimate.lines![0].kcal, closeTo(1000, 0.001));
        expect(estimate.kcal, closeTo((sumKcal + 40) / 4, 0.001));
        expect(content.needsEstimate, isFalse);
      },
    );

    test('Z7: the weight scales and moves to the new text', () {
      expect(content.lineWeights['2 Zwiebeln'], aiWeight(300));
      expect(content.lineWeights.containsKey(lineZwiebel), isFalse);
      expect(content.lineWeights[lineHack], aiWeight(500));
    });

    test('Z7: the amount conversion moves to the new text', () {
      expect(
        content.amountConversions['2 Zwiebeln'],
        const RecipeIngredientAmountConversion(
          amountPerPiece: 150,
          unit: InventoryAmountUnit.gram,
        ),
      );
      expect(content.amountConversions.containsKey(lineZwiebel), isFalse);
    });

    test('Z7: the step assignment is the same, made for the new texts', () {
      final assignment = content.assignment!;
      expect(assignment.isFor(lines, originalSteps), isTrue);
      expect(assignment.steps, idea.recipeAiAssignment!.steps);
      expect(content.needsAssignment, isFalse);
    });
  });

  test('Z7: a weight the cook typed scales too and stays typed', () {
    final content = contentOf(
      idea,
      editLines(idea, amount: {4: ('2 TL Kümmel', 2)}),
    );

    expect(content.lineWeights['2 TL Kümmel'], typedWeight(6));
  });

  group("one line's amount, a recipe typed by hand (values per portion)", () {
    final content = contentOf(
      hand,
      editLines(hand, amount: {0: ('400 g Rinderhack', 0.8)}),
    );

    test('Z7: the estimate must be asked, the old one is not carried', () {
      expect(content.needsEstimate, isTrue);
      expect(content.estimate, isNull);
    });

    test(
      'Z7: the steps and weights are carried, the assignment is not asked',
      () {
        expect(content.needsAssignment, isFalse);
        expect(
          content.assignment!.isFor([
            '400 g Rinderhack',
            ...originalLines.skip(1),
          ], originalSteps),
          isTrue,
        );
        expect(content.lineWeights['400 g Rinderhack'], aiWeight(400));
      },
    );
  });

  group('a line removed', () {
    final lines = [...originalLines]..removeAt(1);

    test('Z7: a Rezeptidee recomputes without the line and asks nothing', () {
      final content = contentOf(idea, editLines(idea, remove: {1}));

      expect(content.needsEstimate, isFalse);
      expect(content.needsAssignment, isFalse);
      expect(content.estimate!.isFor(lines, 4), isTrue);
      expect(content.estimate!.lines, hasLength(4));
      expect(content.estimate!.kcal, closeTo((sumKcal - 200) / 4, 0.001));
    });

    test('Z7: the line leaves the steps that used it and the later indexes '
        'shift', () {
      final assignment = contentOf(
        idea,
        editLines(idea, remove: {1}),
      ).assignment!;

      expect(assignment.isFor(lines, originalSteps), isTrue);
      expect(assignment.steps[0].lines, const [
        RecipeStepLine(line: 0, mention: 'Hack'),
      ]);
      expect(assignment.steps[1].lines, const [
        RecipeStepLine(line: 1, mention: 'Möhren'),
      ]);
      expect(assignment.steps[2].lines, const [
        RecipeStepLine(line: 3, mention: 'Kümmel'),
      ]);
    });

    test('Z7: a step that used only that line keeps no line', () {
      final assignment = contentOf(
        idea,
        editLines(idea, remove: {0}),
      ).assignment!;

      expect(assignment.steps[0].lines, isEmpty);
    });

    test('Z7: its weight and amount conversion go with it', () {
      final content = contentOf(idea, editLines(idea, remove: {0, 3}));

      expect(content.lineWeights.containsKey(lineHack), isFalse);
      expect(content.lineWeights.containsKey(lineZwiebel), isFalse);
      expect(content.amountConversions, isEmpty);
    });

    test('Z7: typed by hand, the estimate must be asked', () {
      final content = contentOf(hand, editLines(hand, remove: {1}));

      expect(content.needsEstimate, isTrue);
      expect(content.estimate, isNull);
      expect(content.needsAssignment, isFalse);
    });
  });

  group('a line swapped or added', () {
    test(
      'Z7: a swapped line asks estimate and assignment, loses its weight',
      () {
        final content = contentOf(
          idea,
          editLines(idea, swap: {0: '400 g Hähnchenhack'}),
        );

        expect(content.needsEstimate, isTrue);
        expect(content.needsAssignment, isTrue);
        expect(content.estimate, isNull);
        expect(content.assignment, isNull);
        expect(content.lineWeights.containsKey(lineHack), isFalse);
        expect(content.lineWeights.containsKey('400 g Hähnchenhack'), isFalse);
        expect(content.lineWeights[lineZwiebel], aiWeight(150));
      },
    );

    test('Z7: an added line asks estimate and assignment', () {
      final content = contentOf(idea, editLines(idea, add: ['50 g Sahne']));

      expect(content.ingredients.last, '50 g Sahne');
      expect(content.needsEstimate, isTrue);
      expect(content.needsAssignment, isTrue);
    });
  });

  group('only the portions (every amount grows with them)', () {
    const grown = [
      '750 g Rinderhack',
      '1200 g Spitzkohl',
      '300 g Möhren',
      '1,5 Zwiebeln',
      '1,5 TL Kümmel',
    ];

    List<RecipeVersionLineEdit> grow(PreparedMeal base) => [
      for (final (i, text) in grown.indexed)
        RecipeVersionLineEdit(text: text, baseIndex: i, factor: 1.5),
    ];

    test('Z7: the values per portion stay and the AI is not asked', () {
      for (final base in [idea, hand]) {
        final content = contentOf(base, grow(base), portions: 6);

        expect(content.portions, 6);
        expect(content.needsEstimate, isFalse);
        expect(content.needsAssignment, isFalse);
        expect(
          content.estimate!.kcal,
          closeTo(base.recipeEstimate!.kcal, 0.001),
        );
        expect(content.estimate!.isFor(grown, 6), isTrue);
        expect(content.assignment!.isFor(grown, originalSteps), isTrue);
      }
    });

    test('F9: the line values scale with the portions', () {
      final content = contentOf(idea, grow(idea), portions: 6);

      expect(content.estimate!.lines![0].kcal, closeTo(1500, 0.001));
      expect(content.lineWeights['750 g Rinderhack'], aiWeight(750));
    });
  });

  group('the steps', () {
    test('Z7: a changed step asks the assignment and keeps the values', () {
      final content = contentOf(
        idea,
        keepAll(idea),
        steps: ['Das Hack scharf anbraten.', ...originalSteps.skip(1)],
      );

      expect(content.needsAssignment, isTrue);
      expect(content.assignment, isNull);
      expect(content.needsEstimate, isFalse);
      expect(content.estimate, idea.recipeEstimate);
    });

    test('Z7: a step added or removed asks the assignment', () {
      for (final steps in [
        [...originalSteps, 'Servieren.'],
        originalSteps.take(2).toList(),
      ]) {
        final content = contentOf(idea, keepAll(idea), steps: steps);

        expect(content.needsAssignment, isTrue);
        expect(content.needsEstimate, isFalse);
      }
    });

    test('Z7: the last step removed leaves no assignment and asks none', () {
      final one = originalRecipe(stepCount: 1);
      final content = contentOf(one, keepAll(one), steps: const []);

      expect(content.needsAssignment, isFalse);
      expect(content.assignment, isNull);
      expect(content.needsEstimate, isFalse);
    });

    test('Z7: the first step added to a recipe without steps asks the '
        'assignment', () {
      final none = originalRecipe(stepCount: 0);
      final content = contentOf(none, keepAll(none), steps: ['Alles braten.']);

      expect(content.needsAssignment, isTrue);
      expect(content.needsEstimate, isFalse);
    });
  });
}
