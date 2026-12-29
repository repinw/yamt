import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/utils/no_break_space.dart';
import 'package:yamt/core/widgets/ingredients/app_ingredient_rows.dart';
import 'package:yamt/features/cookbook_new/application/cooking_line_values.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_line_states.dart';
import 'package:yamt/features/cookbook_new/presentation/models/recipe_view.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_ingredient.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The rows of recipe [lines] as the recipe page builds them.
Widget recipeIngredientRows(
  List<RecipeIngredientLine> lines, {
  RecipeLineState? state,
  CookingLineValues? values,
  VoidCallback? onTap,
  bool isAdded = false,
  bool isOmittedLastTime = false,
}) => Builder(
  builder: (context) => AppIngredientRows(
    ingredients: [
      for (final (index, line) in lines.indexed)
        recipeIngredient(
          AppLocalizations.of(context)!,
          line,
          index: index,
          state: state,
          values: values,
          onTap: onTap,
          isAdded: isAdded,
          isOmittedLastTime: isOmittedLastTime,
        ),
    ],
  ),
);

/// What the row [index] of a recipe says as its food.
String recipeRowFood(WidgetTester tester, [int index = 0]) =>
    _textOf(tester, 'ingredient_name_recipe-$index')!;

/// What the row [index] of a recipe says as its amount; null without one.
String? recipeRowAmount(WidgetTester tester, [int index = 0]) =>
    _textOf(tester, 'ingredient_amount_recipe-$index');

/// What the row [index] of a recipe says as its state; null without one.
String? recipeRowState(WidgetTester tester, [int index = 0]) =>
    _textOf(tester, 'ingredient_state_recipe-$index');

String? _textOf(WidgetTester tester, String key) => tester
    .widgetList<Text>(find.byKey(Key(key)))
    .firstOrNull
    ?.data
    ?.replaceAll(noBreakSpace, ' ');
