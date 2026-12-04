import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/cookbook_new/application/recipe_assignment_service.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_view_builder.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/recipe_ai_assignment.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_shelf.dart';

import '../../../../support/prepared_meal_test_data.dart';

const _lines = ['200 g Nudeln', '1 Zwiebel'];
const _steps = ['Alles kochen.'];

RecipeAiAssignment _assignment(
  List<String> lines,
  List<String> steps,
  List<String> symbols,
) => RecipeAiAssignment(
  key: recipeAssignmentKey(lines, steps),
  lines: [for (final symbol in symbols) RecipeLineSymbol(symbol: symbol)],
  steps: [for (final _ in steps) const RecipeStepAssignment(lines: [])],
);

List<ShoppingItemIcon> _symbols(PreparedMeal recipe) => buildRecipeView(
  recipeId: recipe.id,
  templates: AsyncData([recipe]),
  items: const AsyncData([]),
  parser: const TemplateIngredientParser(),
  localeCode: 'de',
  portions: null,
).requireValue!.lines.map((line) => line.symbol).toList();

PreparedMeal _recipe({
  List<String> lines = _lines,
  List<String> steps = _steps,
  RecipeAiAssignment? assignment,
}) => preparedMealTestData(id: 'r1', name: 'Test').copyWith(
  components: const [],
  recipeIngredients: lines,
  recipeInstructions: steps,
  recipeAiAssignment: assignment,
);

void main() {
  group('the symbol of a line', () {
    test('is the one the usable assignment gives', () {
      final recipe = _recipe(
        assignment: _assignment(_lines, _steps, ['pasta', 'vegetable']),
      );

      expect(_symbols(recipe), [
        ShoppingItemIcon.pasta,
        ShoppingItemIcon.vegetable,
      ]);
    });

    test('is the general symbol without an assignment', () {
      expect(_symbols(_recipe()), [
        ShoppingItemIcon.other,
        ShoppingItemIcon.other,
      ]);
    });

    test('is the general symbol when the assignment was made for other '
        'lines', () {
      final recipe = _recipe(
        assignment: _assignment(
          ['200 g Reis', '1 Zwiebel'],
          _steps,
          ['grain', 'vegetable'],
        ),
      );

      expect(_symbols(recipe), [
        ShoppingItemIcon.other,
        ShoppingItemIcon.other,
      ]);
    });

    test('is the general symbol when the assignment was made for other '
        'steps', () {
      final recipe = _recipe(
        assignment: _assignment(_lines, ['Anders.'], ['pasta', 'vegetable']),
      );

      expect(_symbols(recipe), isNotEmpty);
      expect(_symbols(recipe), everyElement(ShoppingItemIcon.other));
    });

    test('is the general symbol for a stored name that is no symbol', () {
      final recipe = _recipe(
        assignment: _assignment(_lines, _steps, ['nonsense', 'vegetable']),
      );

      expect(_symbols(recipe), [
        ShoppingItemIcon.other,
        ShoppingItemIcon.vegetable,
      ]);
    });

    test('of a Vorlage follows its lines as the page shows them', () {
      final base = preparedMealTestData(id: 'r1', name: 'Vorlage');
      final lines = base.assignmentLines;
      expect(lines, isNotEmpty);
      final vorlage = base.copyWith(
        recipeAiAssignment: _assignment(lines, const [], [
          for (final _ in lines) 'pasta',
        ]),
      );

      expect(_symbols(vorlage), isNotEmpty);
      expect(_symbols(vorlage), everyElement(ShoppingItemIcon.pasta));
    });

    test('of a Vorlage is the general symbol when the assignment does not '
        'fit', () {
      final base = preparedMealTestData(id: 'r1', name: 'Vorlage');
      final vorlage = base.copyWith(
        recipeAiAssignment: _assignment(['Ganz anders'], const [], ['pasta']),
      );

      expect(_symbols(vorlage), isNotEmpty);
      expect(_symbols(vorlage), everyElement(ShoppingItemIcon.other));
    });
  });
}
