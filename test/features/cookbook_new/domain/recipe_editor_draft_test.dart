import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_editor_draft.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_ingredient_lines.dart';
import 'package:yamt/features/cookbook_new/domain/scanned_ingredient_list.dart';

final _now = DateTime.utc(2026, 11, 7, 12);

// A draft with two ingredient lines and two steps.
RecipeEditorDraft _opened() => const RecipeEditorDraft()
    .withAddedLines(.ingredients, ['1 Zwiebel', '200 g Mehl'])
    .withAddedLines(.steps, ['Kneten', 'Backen']);

ScannedIngredientList _scanned({
  String? title,
  int? servings,
  List<String> ingredients = const [],
  List<String> steps = const [],
}) => ScannedIngredientList(
  title: title,
  servings: servings,
  ingredients: ingredients,
  steps: steps,
);

List<String> _texts(List<RecipeEditorLine> lines) => [
  for (final line in lines) line.text,
];

void main() {
  group('RecipeEditorDraft', () {
    test('starts empty for two portions and cannot be saved', () {
      const draft = RecipeEditorDraft();

      expect(draft.name, '');
      expect(draft.portions, 2);
      expect(draft.isEmpty, isTrue);
      expect(draft.canSave, isFalse);
    });

    test('canSave needs a name and an ingredient', () {
      final ready = const RecipeEditorDraft().copyWith(name: 'Suppe');
      final withLine = ready.withAddedLines(.ingredients, ['Salz']);

      expect(ready.canSave, isFalse);
      expect(withLine.canSave, isTrue);
      expect(withLine.copyWith(name: '  ').canSave, isFalse);
      // Steps alone are no recipe.
      expect(ready.withAddedLines(.steps, ['Kochen']).canSave, isFalse);
    });

    group('portionsSetFrom', () {
      test('is null while an editor without a count stays at the default', () {
        expect(const RecipeEditorDraft().portionsSetFrom(null), isNull);
      });

      test('is the count the cook stepped to', () {
        expect(const RecipeEditorDraft(portions: 3).portionsSetFrom(null), 3);
        expect(const RecipeEditorDraft(portions: 7).portionsSetFrom(6), 7);
        expect(const RecipeEditorDraft().portionsSetFrom(6), 2);
      });

      test('is the count the editor opened with while it stays there', () {
        expect(const RecipeEditorDraft(portions: 6).portionsSetFrom(6), 6);
      });
    });

    group('hasChanges', () {
      final photo = Uint8List.fromList([1, 2, 3]);

      test('a new draft has none until something is entered', () {
        const draft = RecipeEditorDraft();

        expect(draft.hasChanges, isFalse);
        expect(draft.copyWith(name: 'Suppe').hasChanges, isTrue);
        expect(draft.copyWith(portions: 4).hasChanges, isTrue);
        expect(draft.copyWith(photo: photo).hasChanges, isTrue);
        expect(draft.withAddedLines(.ingredients, ['Salz']).hasChanges, isTrue);
        expect(draft.withAddedLines(.steps, ['Kochen']).hasChanges, isTrue);
      });

      test('spaces in the name and the kept link are nothing to lose', () {
        const draft = RecipeEditorDraft();

        expect(draft.copyWith(name: '  ').hasChanges, isFalse);
        expect(
          draft.copyWith(recipeUrl: 'https://example.com/suppe').hasChanges,
          isFalse,
        );
      });
    });

    test('isEmpty looks at both lists', () {
      const draft = RecipeEditorDraft();

      expect(draft.withAddedLines(.steps, ['Kochen']).isEmpty, isFalse);
      expect(draft.withAddedLines(.ingredients, ['Salz']).isEmpty, isFalse);
    });

    group('lines', () {
      test('withAddedLines trims and leaves empty texts out', () {
        final draft = const RecipeEditorDraft()
            .withAddedLines(.ingredients, [' Mehl ', '', '   '])
            .withAddedLines(.ingredients, ['Salz']);

        expect(_texts(draft.ingredients), ['Mehl', 'Salz']);
        expect(draft.steps, isEmpty);
      });

      test('withLine with an empty text removes the line', () {
        final draft = _opened().withLine(.steps, 0, '  ');

        expect(_texts(draft.steps), ['Backen']);
      });

      test('withoutLine removes the line of that section only', () {
        final draft = _opened().withoutLine(.ingredients, 1);

        expect(_texts(draft.ingredients), ['1 Zwiebel']);
        expect(_texts(draft.steps), ['Kneten', 'Backen']);
      });

      test('withRestoredLine goes last when the list is shorter by now', () {
        final opened = _opened();
        final removed = opened.steps.last;

        final restored = opened
            .withoutLine(.steps, 1)
            .withoutLine(.steps, 0)
            .withRestoredLine(.steps, 1, removed);

        expect(_texts(restored.steps), ['Backen']);
        expect(_texts(restored.ingredients), ['1 Zwiebel', '200 g Mehl']);
      });
    });

    group('withScan', () {
      test('fills an empty or blank name and takes the servings', () {
        final draft = const RecipeEditorDraft()
            .copyWith(name: '  ')
            .withScan(
              _scanned(title: 'Brot', servings: 6, ingredients: ['Mehl']),
            );

        expect(draft.name, 'Brot');
        expect(draft.portions, 6);
        expect(_texts(draft.ingredients), ['Mehl']);
      });

      test('keeps a typed name and the portions without servings', () {
        final draft = const RecipeEditorDraft()
            .copyWith(name: 'Mein Brot', portions: 3)
            .withScan(_scanned(title: 'Brot', servings: 0));

        expect(draft.name, 'Mein Brot');
        expect(draft.portions, 3);
      });

      test('a scan without a title leaves the name empty', () {
        expect(const RecipeEditorDraft().withScan(_scanned()).name, '');
      });

      test('appends ingredients and steps after the lines there are', () {
        final draft = const RecipeEditorDraft()
            .withAddedLines(.ingredients, ['Salz'])
            .withAddedLines(.steps, ['Rühren'])
            .withScan(
              _scanned(ingredients: ['Mehl', 'Eier'], steps: ['Backen']),
            );

        expect(_texts(draft.ingredients), ['Salz', 'Mehl', 'Eier']);
        expect(_texts(draft.steps), ['Rühren', 'Backen']);
      });
    });

    group('withPastedText', () {
      test(
        'lines up to the first empty line are ingredients, the rest steps',
        () {
          final draft = const RecipeEditorDraft().withPastedText(
            '200 g Mehl\nSalz\n\nMischen\nBacken\n',
          );

          expect(_texts(draft.ingredients), ['200 g Mehl', 'Salz']);
          expect(_texts(draft.steps), ['Mischen', 'Backen']);
        },
      );

      test('text without an empty line is all ingredients', () {
        final draft = const RecipeEditorDraft().withPastedText('Mehl\nSalz');

        expect(_texts(draft.ingredients), ['Mehl', 'Salz']);
        expect(draft.steps, isEmpty);
      });

      test('a step loses its number or bullet and windows lines work', () {
        final draft = const RecipeEditorDraft().withPastedText(
          'Mehl\r\n\r\n1. Mischen\r\n2) Kneten\r\n- Backen\r\n• Essen\r\n'
          '* Fertig\r\n10. Aufräumen',
        );

        expect(_texts(draft.ingredients), ['Mehl']);
        expect(_texts(draft.steps), [
          'Mischen',
          'Kneten',
          'Backen',
          'Essen',
          'Fertig',
          'Aufräumen',
        ]);
      });

      test('the title becomes the name and the servings the portions', () {
        final draft = const RecipeEditorDraft().withPastedText(
          'Rezept: Brot – 6 Portionen\n\nZutaten\n- Mehl\n\nSchritte\n'
          '1. Backen',
        );

        expect(draft.name, 'Brot');
        expect(draft.portions, 6);
        expect(_texts(draft.ingredients), ['Mehl']);
        expect(_texts(draft.steps), ['Backen']);
      });

      test('keeps a name that is there and the portions without servings', () {
        final draft = const RecipeEditorDraft()
            .copyWith(name: 'Mein Brot', portions: 3)
            .withPastedText('Brot\n\nMehl\n\nBacken\nEssen');

        expect(draft.name, 'Mein Brot');
        expect(draft.portions, 3);
        expect(_texts(draft.ingredients), ['Mehl']);
      });

      test('adds after what is there', () {
        final draft = const RecipeEditorDraft()
            .withAddedLines(.ingredients, ['Salz'])
            .withPastedText('Mehl');

        expect(_texts(draft.ingredients), ['Salz', 'Mehl']);
      });
    });

    group('newRecipe', () {
      test('is the draft without id, made now, with the photo id and link', () {
        final draft = const RecipeEditorDraft()
            .copyWith(
              name: '  Suppe ',
              portions: 3,
              recipeUrl: 'https://example.com/suppe',
            )
            .withAddedLines(.ingredients, ['200 g Mehl', 'Salz'])
            .withAddedLines(.steps, ['Kochen']);

        final recipe = draft.newRecipe(now: _now, imageAssetId: 'photo-1');

        expect(recipe.id, '');
        expect(recipe.name, 'Suppe');
        expect(recipe.recipeUrl, 'https://example.com/suppe');
        expect(recipe.imageAssetId, 'photo-1');
        expect(recipe.recipeIngredients, ['200 g Mehl', 'Salz']);
        expect(recipe.recipeInstructions, ['Kochen']);
        expect(recipe.totalPortions, 3);
        expect(recipe.remainingPortions, 3);
        expect(recipe.components, isEmpty);
        expect(recipe.createdAt, _now);
        expect(recipe.updatedAt, _now);
        expect(recipe.recipeEstimate, isNull);
      });

      test('starts without weights: new lines have none until the next '
          'estimate', () {
        final draft = const RecipeEditorDraft()
            .copyWith(name: 'Suppe')
            .withAddedLines(.ingredients, ['1 Zwiebel', '2 Eier']);

        final recipe = draft.newRecipe(now: _now);

        expect(recipe.recipeLineWeights, isEmpty);
        expect(recipe.imageAssetId, isNull);
      });
    });

    group('withLastIngredientsMerged', () {
      test('replaces the last lines by the one typed line', () {
        final draft = const RecipeEditorDraft(
          ingredients: [RecipeEditorLine(text: 'Salz')],
        ).withAddedLines(.ingredients, ['Mehl', 'Zucker']);

        final merged = draft.withLastIngredientsMerged(2, 'Mehl, Zucker');

        expect(merged.ingredients.map((line) => line.text), [
          'Salz',
          'Mehl, Zucker',
        ]);
      });

      test('leaves the steps and the name alone', () {
        final draft = const RecipeEditorDraft(name: 'Brot')
            .withAddedLines(.steps, ['Kneten'])
            .withAddedLines(.ingredients, ['Mehl', 'Zucker']);

        final merged = draft.withLastIngredientsMerged(2, 'Mehl, Zucker');

        expect(merged.name, 'Brot');
        expect(merged.steps.map((line) => line.text), ['Kneten']);
        expect(merged.ingredients.map((line) => line.text), ['Mehl, Zucker']);
      });

      test('a count of all lines leaves only the typed line', () {
        final draft = const RecipeEditorDraft().withAddedLines(.ingredients, [
          'a',
          'b',
          'c',
        ]);

        expect(
          draft
              .withLastIngredientsMerged(3, 'a, b, c')
              .ingredients
              .map((line) => line.text),
          ['a, b, c'],
        );
      });
    });
  });
}
