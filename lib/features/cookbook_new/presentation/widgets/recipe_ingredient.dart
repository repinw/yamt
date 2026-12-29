import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/core/widgets/ingredients/app_ingredient.dart';
import 'package:yamt/features/cookbook_new/application/cooking_line_values.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_line_states.dart';
import 'package:yamt/features/cookbook_new/presentation/models/recipe_view.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/ingredient_amount_labels.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_line_picture.dart';
import 'package:yamt/features/inventory/domain/ingredient_match_lexicon.dart';
import 'package:yamt/features/inventory/domain/ingredient_match_tokens.dart';
import 'package:yamt/features/inventory/domain/recipe_estimate.dart';
import 'package:yamt/features/recipes/domain/cook_line_measure.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Key of the row of the ingredient at [index] of a recipe.
ValueKey<String> recipeIngredientKey(int index) =>
    ValueKey<String>('recipe-ingredient-$index');

/// What the estimate says of one ingredient line, for its row.
CookingLineValues estimatedLineValues(RecipeLineNutrition line) => (
  facts: NutritionFacts(
    kcal: line.kcal,
    protein: line.protein,
    carbs: line.carbs,
    fat: line.fat,
  ),
  estimated: true,
);

/// The row of [line], the ingredient at [index] of a recipe, with its
/// [values].
///
/// While the recipe has a cook run, [state] says where the line stands in it:
/// "bereit", "im Einkauf", "weggelassen" (struck), "nicht gewogen", or
/// "offen". Under the food stands "statt …" for a swapped line and
/// "Im Rezept …" for another amount than the recipe's. The picture is the
/// drawn icon of its food, or that of the Vorrat item the cook chose for it.
/// Without a cook run the row claims nothing about the Vorrat.
///
/// A line the cooking added ([isAdded]) is in no recipe, so it has no
/// "Im Rezept …". One the last cooking left out is struck and says so
/// ([isOmittedLastTime]). [below] stands under the row, such as a question
/// about its amount. [onTap] opens the line and draws the arrow.
AppIngredient recipeIngredient(
  AppLocalizations l10n,
  RecipeIngredientLine line, {
  required int index,
  RecipeLineState? state,
  CookingLineValues? values,
  VoidCallback? onTap,
  bool isAdded = false,
  bool isOmittedLastTime = false,
  Widget? below,
}) {
  final row = line.row;
  final inRecipe = isAdded
      ? null
      : ingredientAmountLabel(l10n, row.requirement);
  final amount = ingredientAmountLabel(
    l10n,
    _withOwn(row.requirement, state?.own),
  );
  final swappedTo = state?.swappedTo;
  // A line without an amount may start with a measure in words ("1 Prise"),
  // which stands at the right like one; the words after a number that the
  // source wrote with an ending ("1,5 Stange/n") stand there with it.
  final measure = swappedTo != null
      ? null
      : _textMeasure(row.foodName, afterAmount: amount != null);
  final food = swappedTo ?? measure?.food ?? row.foodName;
  return AppIngredient(
    id: 'recipe-$index',
    key: recipeIngredientKey(index),
    name: isOmittedLastTime ? l10n.recipeVersionLastTimeOmitted(food) : food,
    picture: RecipeLinePicture(
      line: swappedTo ?? line.ingredient,
      // The stored icon is that of the recipe's own food.
      icon: swappedTo == null ? line.icon : null,
      chosen: switch (state) {
        RecipeLineAssigned(:final item) => item,
        _ => null,
      },
      fillsFrame: true,
    ),
    amount: switch (state) {
      RecipeLineIgnored(:final guessed?) => l10n.eatPageApprox(
        ingredientStockLabel(l10n, guessed.amount, guessed.unit),
      ),
      _ when amount == null && measure == null => null,
      _ => [?amount, ?measure?.measure].join(' '),
    },
    kcal: values?.facts.kcal,
    fat: values?.facts.fat,
    carbs: values?.facts.carbs,
    protein: values?.facts.protein,
    isEstimated: values?.estimated ?? false,
    isLeftOut: switch (state) {
      null => line.isIgnored || isOmittedLastTime,
      RecipeLineIgnored(:final notCounted) => !notCounted,
      _ => false,
    },
    state: _stateWord(l10n, state),
    notes: [
      if (swappedTo != null) l10n.recipeRowSwapped(row.foodName),
      if (inRecipe != null && amount != inRecipe)
        l10n.recipeRowInRecipe(inRecipe),
      // Without a cooking the row has no state that says it.
      if (state == null && line.isIgnored && !isOmittedLastTime)
        l10n.recipeLineIgnored,
    ],
    opens: onTap != null,
    onTap: onTap,
    below: below,
  );
}

String? _stateWord(AppLocalizations l10n, RecipeLineState? state) =>
    switch (state) {
      null => null,
      RecipeLineAssigned(:final stock?, :final rest?) =>
        l10n.recipeLineStockAndRest(
          ingredientStockLabel(l10n, stock.amount, stock.unit),
          ingredientStockLabel(l10n, rest.amount, rest.unit),
        ),
      RecipeLineAssigned() => l10n.recipeRowReady,
      RecipeLineShopping() => l10n.recipeLineShopping,
      RecipeLineOpen() => l10n.recipeLineOpen,
      RecipeLineIgnored(notCounted: true) => l10n.recipeLineNotCounted,
      RecipeLineIgnored() => l10n.recipeLineIgnored,
    };

// [text] split into the measure it starts with and its food. Behind an
// amount only a measure with an ending is left in the text.
({String measure, String food})? _textMeasure(
  String text, {
  required bool afterAmount,
}) {
  final ended = _endedMeasure(text);
  return ended == null
      ? (afterAmount ? null : cookTextMeasure(text))
      : (measure: ended, food: text.substring(ended.length).trim());
}

// The measure at the start of [food] that is written with an ending, "1
// Prise(n)" or "1,5 Stange/n", if the app knows its word; else `null`.
String? _endedMeasure(String food) {
  final match = _measureWithEnding.firstMatch(food);
  if (match == null) return null;
  final word = match[2]!;
  final isKnown =
      cookTextStartsWithMeasure(word) ||
      fallbackIngredientMatchLexicon.prefixTokens.contains(
        normalizeIngredientMatchText(word).replaceAll(' ', ''),
      );
  return isKnown ? match[1] : null;
}

final _measureWithEnding = RegExp(
  r'^((?:[\d¼½¾⅓⅔⅛.,/]+\s+)?([a-zA-ZäöüÄÖÜß]+)(?:\(n\)|/n))(?=\s+\S)',
);

// [requirement] with the run's own amount [own] instead of the recipe's;
// a line whose text names no amount takes the unit the cook typed it in.
TemplateIngredientRequirement? _withOwn(
  TemplateIngredientRequirement? requirement,
  RecipeLineOwnAmount? own,
) {
  if (own == null) return requirement;
  final unit = requirement?.unit ?? own.unit;
  if (unit == null) return requirement;
  return TemplateIngredientRequirement(
    amount: own.amount,
    unit: unit,
    name: requirement?.name ?? '',
    countMeasureLabel: requirement?.countMeasureLabel,
  );
}
