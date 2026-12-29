import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/widgets/ingredients/app_ingredient_rows.dart';
import 'package:yamt/features/cookbook_new/domain/last_time.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_ingredient_row.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_line_states.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_planned_nutrition.dart';
import 'package:yamt/features/cookbook_new/presentation/models/recipe_view.dart';
import 'package:yamt/features/cookbook_new/presentation/recipe_cook_flow.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_ingredient.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_last_time_question.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_section_header.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The ingredients of the recipe page under their heading, which names the
/// portions they are for. While a cooking [run] runs, each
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

    final l10n = AppLocalizations.of(context)!;
    final estimated = run == null ? view.lineNutrition : null;
    final values = ref.watch(recipeRowValuesProvider(recipeId));
    final added = ref.watch(recipeAddedLineStatesProvider(recipeId));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RecipeSectionHeader(
          title: l10n.cookingIngredientsTitle,
          end: l10n.recipeIngredientsPortions(view.portions),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          child: AppIngredientRows(
            ingredients: [
              for (final (index, line) in view.lines.indexed)
                recipeIngredient(
                  l10n,
                  line,
                  index: index,
                  state: stateAt(index, line.ingredient),
                  values: estimated == null
                      ? values[lineIds.elementAtOrNull(index)]
                      : estimatedLineValues(estimated[index]),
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
                          stateAt(index, line.ingredient) == null
                              ? null
                              : index,
                        ),
                ),
              // What the cooking added, after the recipe's lines.
              for (final (at, MapEntry(key: id, value: state))
                  in added.entries.indexed)
                recipeIngredient(
                  l10n,
                  _addedLine(state.text),
                  index: view.lines.length + at,
                  state: state,
                  values: values[id],
                  isAdded: true,
                  onTap: () => openLine(null),
                ),
            ],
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
