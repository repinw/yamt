import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/features/inventory/domain/recipe_ai_assignment.dart';
import 'package:yamt/features/inventory/domain/recipe_version.dart';

import '../../cookbook_new/acceptance/version_fixtures.dart';

RecipeVersion _version(
  String id, {
  String name = 'Mit Hähnchenhack',
  List<String?> originals = const [lineHack, lineKohl],
}) {
  final recipe = originalRecipe();
  return RecipeVersion(
    id: id,
    recipeId: recipe.id,
    name: name,
    createdAt: versionNow,
    updatedAt: versionNow,
    portions: 6,
    ingredients: const ['750 g Hähnchenhack', lineKohl],
    originals: originals,
    steps: const ['Das Hack anbraten.'],
    ignoredIngredients: const [lineKuemmel],
    lineWeights: {'750 g Hähnchenhack': aiWeight(750)},
    amountConversions: recipe.recipeIngredientAmountConversions,
    estimate: estimateOf(
      const ['750 g Hähnchenhack', lineKohl],
      6,
      values: const [1200, 200],
    ),
    assignment: const RecipeAiAssignment(
      key: 'k',
      steps: [RecipeStepAssignment(lines: [])],
    ),
  );
}

void main() {
  test('F10: a version survives a JSON round trip with snake_case keys', () {
    final version = _version('v1');

    final json =
        jsonDecode(jsonEncode(version.toJson())) as Map<String, dynamic>;

    expect(
      json.keys,
      containsAll([
        'id',
        'recipe_id',
        'name',
        'created_at',
        'updated_at',
        'portions',
        'ingredients',
        'originals',
        'steps',
        'ignored_ingredients',
        'line_weights',
        'amount_conversions',
        'estimate',
        'assignment',
      ]),
    );
    expect(RecipeVersion.fromJson(json), version);
  });

  test('F10: a version without estimate and assignment round-trips', () {
    final recipe = originalRecipe(hasEstimate: false, stepCount: 0);
    final version = RecipeVersion(
      id: 'v2',
      recipeId: recipe.id,
      name: 'Fassung 1',
      createdAt: versionNow,
      updatedAt: versionNow,
      portions: 4,
      ingredients: recipe.recipeIngredients,
      originals: recipe.recipeIngredients,
      steps: const [],
      ignoredIngredients: const [],
      lineWeights: const {},
      amountConversions: const {},
    );

    final json =
        jsonDecode(jsonEncode(version.toJson())) as Map<String, dynamic>;

    expect(RecipeVersion.fromJson(json), version);
    expect(RecipeVersion.fromJson(json).estimate, isNull);
    expect(RecipeVersion.fromJson(json).assignment, isNull);
  });

  test('F4: the Original line of each line survives a JSON round trip, '
      'null for an added line', () {
    final version = _version('v1', originals: const [null, lineKohl]);

    final json =
        jsonDecode(jsonEncode(version.toJson())) as Map<String, dynamic>;

    expect(json['originals'], [null, lineKohl]);
    expect(RecipeVersion.fromJson(json).originals, [null, lineKohl]);
    expect(RecipeVersion.fromJson(json), version);
  });

  test('F4: versions that differ only in the original of a line differ', () {
    expect(
      _version('v1'),
      isNot(_version('v1', originals: const [lineKohl, lineKohl])),
    );
    expect(
      _version('v1'),
      isNot(_version('v1', originals: const [null, lineKohl])),
    );
  });

  test('F10: value equality tells versions apart by any field', () {
    expect(_version('v1'), _version('v1'));
    expect(_version('v1'), isNot(_version('v1', name: 'Fassung 2')));
    expect(_version('v1'), isNot(_version('v2')));
    expect(_version('v1').hashCode, _version('v1').hashCode);
  });

  test('F8: applyTo gives the recipe the content of the version and keeps '
      'name, photo, link, and line icons of the recipe', () {
    final version = _version('v1');
    final recipe = originalRecipe().copyWith(
      name: 'Hack-Kohl-Pfanne',
      recipeLineIcons: const {
        'zwiebel': ItemIcon(name: 'zwiebel', generation: 1),
      },
    );
    final before = jsonEncode(recipe.toJson());

    final shown = version.applyTo(recipe);

    expect(shown.id, recipe.id);
    expect(shown.name, 'Hack-Kohl-Pfanne');
    expect(shown.imageUrl, recipe.imageUrl);
    expect(shown.recipeUrl, recipe.recipeUrl);
    expect(shown.recipeLineIcons, recipe.recipeLineIcons);
    expect(shown.totalPortions, 6);
    expect(shown.recipeIngredients, version.ingredients);
    expect(shown.recipeInstructions, version.steps);
    expect(shown.ignoredRecipeIngredients, version.ignoredIngredients);
    expect(shown.recipeLineWeights, version.lineWeights);
    expect(shown.recipeIngredientAmountConversions, version.amountConversions);
    expect(shown.recipeEstimate, version.estimate);
    expect(shown.recipeAiAssignment, version.assignment);
    // The recipe itself is not touched.
    expect(jsonEncode(recipe.toJson()), before);
  });
}
