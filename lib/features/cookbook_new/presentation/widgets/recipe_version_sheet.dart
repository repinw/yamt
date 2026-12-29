import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/app_confirm_question.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/core/widgets/app_sheet.dart';
import 'package:yamt/features/cookbook_new/domain/last_time.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_ingredient_lines.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/shown_recipe.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_cooked_date.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_difference_text.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_values_line.dart';
import 'package:yamt/features/inventory/application/recipe_versions.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/recipe_version.dart';
import 'package:yamt/features/recipes/application/recipe_last_cook_providers.dart';
import 'package:yamt/features/recipes/domain/newest_last_cook.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// What the cook did in the menu "Fassung": chose the Fassung `versionId`
/// (`null` for the Original), or confirmed to delete `delete`.
typedef RecipeVersionChoice = ({String? versionId, RecipeVersion? delete});

/// The menu "Fassung": the Original, "Wie letztes Mal" once the recipe was
/// cooked, then the own Fassungen, the oldest first, each with its name, what
/// it changes, and the values of a portion: of its last cooking, else its
/// estimate. It closes with a [RecipeVersionChoice].
class RecipeVersionSheet extends ConsumerWidget {
  /// Creates the menu of the recipe [recipeId].
  const new({required this.recipeId, super.key});

  /// Key of the entry of the Original.
  static const originalKey = ValueKey<String>('recipe-version-original');

  /// Key of the entry of the Fassung [versionId].
  static ValueKey<String> entryKey(String versionId) =>
      ValueKey<String>('recipe-version-$versionId');

  /// Key of "Fassung löschen" at the Fassung [versionId].
  static ValueKey<String> deleteKey(String versionId) =>
      ValueKey<String>('recipe-version-delete-$versionId');

  /// The recipe.
  final String recipeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final shown = ref.watch(shownRecipeProvider(recipeId)).value;
    final versions = ref.watch(recipeVersionsProvider(recipeId)).value ?? [];
    final lastCooks = [
      for (final last
          in ref.watch(recipeLastCooksProvider).value ??
              const <RecipeLastCook>[])
        if (last.recipeId == recipeId) last,
    ];
    final newest = newestLastCookPerRecipe(lastCooks)[recipeId];
    RecipeLastCook? own(String? versionId) =>
        lastCooks.firstWhereOrNull((last) => last.versionId == versionId);
    return AppSheet(
      title: l10n.recipeVersionTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (shown != null) ...[
            _Entry(
              key: originalKey,
              name: l10n.recipeVersionOriginal,
              line: l10n.recipeLineNutritionPortions(shown.saved.totalPortions),
              recipe: shown.saved,
              lastCook: own(null),
              isShown: shown.versionId == null,
              onTap: () => _close(context, versionId: null),
            ),
            if (newest != null)
              _Entry(
                key: entryKey(lastCookVersionId),
                name: l10n.recipeVersionLastTime(
                  recipeCookedDate(
                    l10n.localeName,
                    newest.cookedAt,
                    ref.watch(clockProvider)(),
                  ),
                ),
                line: recipeDifferenceText(
                  lastTimeRecipe(shown.saved, newest).difference,
                  l10n,
                ),
                recipe: shown.saved,
                lastCook: newest,
                isShown: shown.versionId == lastCookVersionId,
                onTap: () => _close(context, versionId: lastCookVersionId),
              ),
            for (final version in versions) ...[
              _Entry(
                key: entryKey(version.id),
                name: version.name,
                line: recipeDifferenceText(
                  recipeVersionDifference(shown.saved, version),
                  l10n,
                ),
                recipe: version.applyTo(shown.saved),
                lastCook: own(version.id),
                isShown: shown.versionId == version.id,
                onTap: () => _close(context, versionId: version.id),
              ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  key: deleteKey(version.id),
                  onPressed: () => _askToDelete(context, version),
                  child: Text(l10n.recipeVersionDelete),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  void _close(
    BuildContext context, {
    required String? versionId,
    RecipeVersion? delete,
  }) =>
      Navigator.of(context)
          .pop<RecipeVersionChoice>((versionId: versionId, delete: delete));

  Future<void> _askToDelete(BuildContext context, RecipeVersion version) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await askConfirmation(
      context,
      title: l10n.recipeVersionDeleteQuestion(version.name),
      deed: l10n.recipeVersionDelete,
      consequence: l10n.recipeVersionDeleteConsequence,
    );
    if (!confirmed || !context.mounted) return;
    _close(context, versionId: null, delete: version);
  }
}

class _Entry extends StatelessWidget {
  const new({
    required this.name,
    required this.line,
    required this.recipe,
    required this.lastCook,
    required this.isShown,
    required this.onTap,
    super.key,
  });

  final String name;
  final String line;

  // The recipe as this Fassung has it.
  final PreparedMeal recipe;

  // The last cooking whose values it shows.
  final RecipeLastCook? lastCook;

  final bool isShown;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final estimate = recipe.fittingRecipeEstimate;
    final values = switch ((lastCook, estimate)) {
      (final last?, _) => last.perPortion,
      (null, final estimate?) => NutritionFacts(
        kcal: estimate.kcal,
        fat: estimate.fat,
        carbs: estimate.carbs,
        protein: estimate.protein,
      ),
      (null, null) => null,
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.rule)),
      ),
      child: Semantics(
        selected: isShown,
        child: AppInkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.md,
              children: [
                Icon(
                  isShown
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: isShown ? colors.ink : colors.muted,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppSpacing.xxs,
                    children: [
                      Text(
                        name,
                        style: textTheme.titleMedium?.copyWith(
                          color: colors.ink,
                        ),
                      ),
                      Text(
                        line,
                        style: textTheme.bodyMedium?.copyWith(
                          color: colors.muted,
                        ),
                      ),
                      if (values != null)
                        RecipeValuesLine(
                          facts: values,
                          estimated: lastCook?.isEstimated ?? true,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
