import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_version_edit.dart';

import '../acceptance/version_harness.dart';

// F4: every line of a version knows the text of the Original's line it comes
// from, `null` for an added line. The text, not the index, because app 3.11.1
// may still change the Original.
void main() {
  final idea = originalRecipe();

  group('the base is the Original', () {
    test('F4: nothing changed: every line comes from the same line', () {
      expect(contentOf(idea, keepAll(idea)).originals, originalLines);
    });

    test('F4: a changed amount keeps the Original line', () {
      final content = contentOf(
        idea,
        editLines(idea, amount: {3: ('2 Zwiebeln', 2)}),
      );

      expect(content.ingredients[3], '2 Zwiebeln');
      expect(content.originals, originalLines);
    });

    test('F4: other portions keep it', () {
      final content = contentOf(idea, [
        for (final (i, line) in originalLines.indexed)
          RecipeVersionLineEdit(text: '$line x2', baseIndex: i, factor: 2),
      ], portions: 8);

      expect(content.originals, originalLines);
    });

    test('F4: a swapped line keeps the line it replaced', () {
      final content = contentOf(
        idea,
        editLines(idea, swap: {1: '800 g Chinakohl'}),
      );

      expect(content.ingredients[1], '800 g Chinakohl');
      expect(content.originals[1], lineKohl);
      expect(content.originals[0], lineHack);
    });

    test('F4: an added line has none', () {
      final content = contentOf(idea, editLines(idea, add: ['50 g Sahne']));

      expect(content.originals, [...originalLines, null]);
    });

    test(
      'F4: a removed line is gone, and the list is as long as the lines',
      () {
        final content = contentOf(idea, editLines(idea, remove: {1}));

        expect(content.originals, [...originalLines]..removeAt(1));
        expect(content.originals, hasLength(content.ingredients.length));
      },
    );
  });

  group('the base is an own version', () {
    // "400 g Hähnchenhack" replaced the Rinderhack, "50 g Sahne" was added.
    final lines = [
      '400 g Hähnchenhack',
      lineKohl,
      lineMoehren,
      lineZwiebel,
      '50 g Sahne',
    ];
    final baseOriginals = <String?>[
      lineHack,
      lineKohl,
      lineMoehren,
      lineZwiebel,
      null,
    ];
    final base = idea.copyWith(
      recipeIngredients: lines,
      recipeInstructions: const [],
      recipeEstimate: null,
      recipeAiAssignment: null,
    );

    test('F4: a version made from it still points to the Original', () {
      final content = contentOf(
        base,
        editLines(
          base,
          amount: {0: ('300 g Hähnchenhack', 0.75)},
          swap: {1: '800 g Chinakohl'},
        ),
        baseOriginals: baseOriginals,
      );

      expect(content.ingredients[0], '300 g Hähnchenhack');
      expect(content.originals[0], lineHack);
      expect(content.originals[1], lineKohl);
      expect(content.originals.sublist(2), [lineMoehren, lineZwiebel, null]);
    });

    test('F4: a line that had none keeps none, also with a new amount', () {
      final content = contentOf(
        base,
        editLines(base, amount: {4: ('100 g Sahne', 2)}, add: ['1 Ei']),
        baseOriginals: baseOriginals,
      );

      expect(content.originals[4], isNull);
      expect(content.originals[5], isNull);
    });

    test('F4: a removed line is gone from the originals too', () {
      final content = contentOf(
        base,
        editLines(base, remove: {0}),
        baseOriginals: baseOriginals,
      );

      expect(content.originals, baseOriginals.skip(1));
    });
  });
}
