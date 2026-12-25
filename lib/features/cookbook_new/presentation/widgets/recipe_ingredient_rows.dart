import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/features/cookbook_new/domain/last_time.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_ingredient_row.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_line_states.dart';
import 'package:yamt/features/cookbook_new/presentation/models/recipe_view.dart';
import 'package:yamt/features/cookbook_new/presentation/recipe_cook_flow.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_ingredient_tile.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_last_time_question.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';

/// The ingredient rows of the recipe page. While a cooking [run] runs, each
/// shows where its line stands in it and opens "Vorbereiten" there on a tap;
/// without one a row opens nothing.
class RecipeIngredientRows extends ConsumerWidget {
  /// Creates the rows of [view].
  const new({required this.view, required this.run, this.lastTime, super.key});

  /// The recipe being shown.
  final RecipeView view;

  /// Its running cooking, `null` without one and for a Vorlage.
  final CookRun? run;

  /// "Wie letztes Mal", while the page shows it without a cooking.
  final LastTimeRecipe? lastTime;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recipeId = view.recipe.id;
    final lineStates = ref.watch(recipeLineStatesProvider(recipeId));
    final run = this.run;
    // While a cooking runs, the page shows its recipe lines in their order.
    final lineIds = [
      for (final line in run?.lines ?? const <CookRunLine>[])
        if (line.origin == CookLineOrigin.recipe) line.id,
    ];
    RecipeLineState? stateAt(int index, String text) =>
        recipeLineStateAt(lineStates, lineIds.elementAtOrNull(index), text);
    final lastTime = run == null ? this.lastTime : null;
    void openLine(int? index) => RecipeCookFlow.openLine(
      context: context,
      ref: ref,
      recipeId: recipeId,
      line: index,
      portions: view.portions,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, line) in view.lines.indexed)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            child: RecipeIngredientTile(
              key: RecipeIngredientTile.tileKey(index),
              line: line,
              state: stateAt(index, line.ingredient),
              isOmittedLastTime: lastTime?.omitted.contains(index) ?? false,
              below: switch ((lastTime, lastTime?.questions[index])) {
                (final last?, final question?) => RecipeLastTimeQuestion(
                  cookingId: last.cookingId,
                  place: index,
                  question: question,
                  cookedPortions: last.cookedPortions,
                ),
                _ => null,
              },
              onTap: run == null
                  ? null
                  : () => openLine(
                      stateAt(index, line.ingredient) == null ? null : index,
                    ),
            ),
          ),
        // What the cooking added, after the recipe's lines.
        for (final (at, state)
            in ref.watch(recipeAddedLineStatesProvider(recipeId)).indexed)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            child: RecipeIngredientTile(
              key: RecipeIngredientTile.tileKey(view.lines.length + at),
              line: _addedLine(state.text),
              state: state,
              isAdded: true,
              onTap: () => openLine(null),
            ),
          ),
      ],
    );
  }
}

// The line [text] that only the cooking has, as written.
RecipeIngredientLine _addedLine(String text) => RecipeIngredientLine(
  ingredient: text,
  row: RecipeIngredientRow(
    text: text,
    requirement: const TemplateIngredientParser().parseRequirement(
      ingredient: text,
      selectedPortions: 1,
      basePortions: 1,
    ),
  ),
  isIgnored: false,
);
