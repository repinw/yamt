import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/app_card.dart';
import 'package:yamt/core/widgets/app_macro_line.dart';
import 'package:yamt/features/cookbook_new/domain/cookbook_overview.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_planned_nutrition.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cookbook_entry_ink_well.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cookbook_meal_picture.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Recipe in the Kochbuch grid: square picture, name, and the AI's kcal and
/// macros per portion, as tall as its content. A tap opens the recipe page.
class CookbookRecipeCard extends ConsumerWidget {
  /// Creates the card for [entry].
  const new({
    required this.entry,
    required this.onOpen,
    required this.onRemove,
    required this.onPlan,
    this.isEstimating = false,
    super.key,
  });

  /// Key of the card of the recipe [id].
  static ValueKey<String> cardKey(String id) =>
      ValueKey<String>('cookbook-recipe-$id');

  /// Key of the indicator that the estimate of the recipe [id] is coming.
  static ValueKey<String> estimatingKey(String id) =>
      ValueKey<String>('cookbook-recipe-estimating-$id');

  /// Key of the estimate line of the recipe [id].
  static ValueKey<String> estimateKey(String id) =>
      ValueKey<String>('cookbook-recipe-estimate-$id');

  /// The recipe.
  final CookbookEntry entry;

  /// Opens the recipe.
  final VoidCallback onOpen;

  /// Removes the recipe.
  final VoidCallback onRemove;

  /// Plans one portion of the recipe for a day.
  final VoidCallback onPlan;

  /// Whether the recipe's estimate is running or waiting for its turn; a
  /// small spinner stands where the estimate will be.
  final bool isEstimating;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    return CookbookEntryInkWell(
      onOpen: onOpen,
      onRemove: onRemove,
      onPlan: onPlan,
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.xs,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: CookbookMealPicture(meal: entry.meal),
            ),
            Text(
              entry.meal.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: textTheme.titleSmall?.copyWith(color: colors.ink),
            ),
            _CardEstimate(
              key: estimateKey(entry.meal.id),
              portion: ref.watch(recipePortionProvider(entry.meal.id)),
              isEstimating: isEstimating,
              estimatingKey: estimatingKey(entry.meal.id),
            ),
          ],
        ),
      ),
    );
  }
}

// The AI's kcal and macros per portion, the macro numbers in their colors,
// with a small spinner in their place while [isEstimating]. While cooking,
// each planned line brings its real values, and with every line planned
// there is no "≈". Without either, nothing shows.
class _CardEstimate extends StatelessWidget {
  const new({
    required this.portion,
    required this.isEstimating,
    required this.estimatingKey,
    super.key,
  });

  final RecipePortion? portion;
  final bool isEstimating;
  final Key estimatingKey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final portion = this.portion;
    if (portion == null) {
      return isEstimating
          ? _Estimating(
              key: estimatingKey,
              color: FoodLabelColors.of(context).muted,
            )
          : const SizedBox.shrink();
    }
    final values = portion.values;
    return AppMacroLine(
      kcal: values.kcal,
      protein: values.protein,
      carbs: values.carbs,
      fat: values.fat,
      kcalText: portion.estimated
          ? l10n.cookbookCardEstimate(values.kcal.round())
          : null,
    );
  }
}

// A small spinner where the kcal will stand.
class _Estimating extends StatelessWidget {
  const new({required this.color, super.key});

  final Color color;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: SizedBox.square(
      dimension: AppGraphit.recipeCardSpinner,
      child: CircularProgressIndicator(
        strokeWidth: AppGraphit.recipeCardSpinnerStroke,
        color: color,
      ),
    ),
  );
}
