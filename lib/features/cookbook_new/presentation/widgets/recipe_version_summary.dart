import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/cookbook_new/domain/cooking_difference.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_controller.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_planned_nutrition.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/shown_recipe.dart';
import 'package:yamt/features/cookbook_new/presentation/recipe_keep_flow.dart';
import 'package:yamt/features/cookbook_new/presentation/recipe_version_flow.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_cooked_date.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_difference_text.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_portions_row.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_values_line.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_values_strip.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_version_row.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// What stands under the recipe's photo: the values of one portion in a strip
/// that joins the photo, a note on where they come from, the version button
/// with the portions, and what the shown Fassung changes against the Original.
/// While the values are made or when they could not be, a sentence stands in
/// their place, as high as they are.
class RecipeVersionSummary extends ConsumerWidget {
  /// Creates the summary of [shown] with its [portion].
  const new({
    required this.shown,
    required this.portion,
    required this.portions,
    super.key,
  });

  /// Key of the line of what differs from the Original.
  static const differenceKey = ValueKey<String>('recipe-difference');

  /// Key of the line of what differs for the running cooking.
  static const cookingDifferenceKey = ValueKey<String>(
    'recipe-cooking-difference',
  );

  /// Key of the values line.
  static const valuesKey = ValueKey<String>('recipe-values');

  /// Key of the note under the values.
  static const noteKey = ValueKey<String>('recipe-values-note');

  /// What the page shows.
  final ShownRecipe shown;

  /// One portion of it; `null` without values.
  final ShownRecipePortion? portion;

  /// The stepper of the portions to cook.
  final RecipePortionsRow portions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final recipeId = shown.saved.id;
    final isEstimating = ref.watch(
      recipeControllerProvider(recipeId)
          .select((draft) => draft.waitsForEstimate(shown)),
    );
    final portion = this.portion;
    final version = shown.version;
    final now = ref.watch(clockProvider)();
    String day(DateTime at) => recipeCookedDate(l10n.localeName, at, now);
    final noteStyle = textTheme.bodySmall?.copyWith(color: colors.muted);

    final textStyle = textTheme.bodyMedium?.copyWith(color: colors.muted);
    final note = switch (shown.lastCook) {
      final last? => l10n.recipeValuesNoteCooked(day(last.cookedAt)),
      null => _note(l10n, portion?.openLines ?? 0),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (portion != null)
          RecipeValuesStrip(
            facts: portion.facts,
            estimated: portion.estimated,
            valuesKey: valuesKey,
          )
        else
          RecipeValuesStrip.message(
            isEstimating
                ? l10n.recipeNutritionEstimating
                : l10n.recipeNutritionFailed,
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.xs,
            AppSpacing.xl,
            AppSpacing.md,
          ),
          // Without values the note's place stays, so nothing below moves when
          // they come.
          child: portion == null
              ? ExcludeSemantics(
                  child: Text(recipeBlankText(note), style: noteStyle),
                )
              : Text(note, key: noteKey, style: noteStyle),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.xs,
            children: [
              RecipeVersionRow(
                name: switch (shown.lastTime) {
                  final last? => l10n.recipeVersionLastTime(
                    day(last.version.createdAt),
                  ),
                  // Else a cooking whose Fassung is gone.
                  null =>
                    version?.name ??
                        (shown.versionId == null
                            ? l10n.recipeVersionOriginal
                            : l10n.recipeVersionTitle),
                },
                portions: portions,
                onPressed: shown.run == null
                    ? () => unawaited(
                        RecipeVersionFlow.open(context, recipeId: recipeId),
                      )
                    : null,
                onKeep: shown.run == null && shown.lastTime != null
                    ? () =>
                          unawaited(RecipeKeepFlow.open(context, shown: shown))
                    : null,
              ),
              if (shown.difference case final difference?)
                Text(
                  recipeDifferenceText(difference, l10n),
                  key: differenceKey,
                  style: textStyle,
                ),
              if (shown.run case final run?)
                if (cookingDifference(
                      shown.recipe,
                      run,
                      omitted: shown.lastTime?.omitted ?? const {},
                    )
                    case final changes when !changes.isEmpty)
                  Text(
                    l10n.recipeChangedForCooking(
                      recipeDifferenceText(changes, l10n),
                    ),
                    key: cookingDifferenceKey,
                    style: textStyle,
                  ),
            ],
          ),
        ),
      ],
    );
  }

  String _note(AppLocalizations l10n, int openLines) {
    if (shown.run == null) return l10n.recipeValuesNoteEstimated;
    return openLines > 0
        ? l10n.recipeValuesNoteCookingOpen(openLines)
        : l10n.recipeValuesNoteCooking;
  }
}
