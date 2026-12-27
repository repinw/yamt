import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/core/widgets/app_kcal_picture.dart';
import 'package:yamt/features/cookbook_new/domain/cookbook_recipe_order.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cookbook_recipe_row.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cookbook_recipe_value_line.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The recipes of the Kochbuch, one row each, or the ways to add one while
/// there is none. A sliver, so only the rows near the screen are built.
class CookbookRecipeList extends StatelessWidget {
  /// Creates the list of [recipes] in their order.
  const new({
    required this.recipes,
    required this.horizontalPadding,
    required this.onOpen,
    required this.onRemove,
    required this.onPlan,
    required this.onToggleFavorite,
    super.key,
  });

  /// The recipes.
  final List<CookbookRecipe> recipes;

  /// The space left and right of the content; the hairlines run through.
  final double horizontalPadding;

  /// Opens a recipe.
  final ValueChanged<PreparedMeal> onOpen;

  /// Removes a recipe.
  final ValueChanged<PreparedMeal> onRemove;

  /// Plans one portion of a recipe for a day.
  final ValueChanged<PreparedMeal> onPlan;

  /// Marks a recipe as a favourite, or takes the mark off.
  final ValueChanged<PreparedMeal> onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    if (recipes.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          child: Text(
            AppLocalizations.of(context)!.cookbookRecipesEmpty,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: FoodLabelColors.of(context).muted),
          ),
        ),
      );
    }
    final l10n = AppLocalizations.of(context)!;
    // One width for all pictures of the list, after its longest kcal; at
    // large text no wider than leaves the name and the heart their room.
    final widest = isLargeText(context)
        ? MediaQuery.sizeOf(context).width -
              horizontalPadding -
              AppSpacing.tight -
              2 * AppSpacing.md -
              AppSizes.minTapTarget -
              AppGraphit.cookbookNameMinWidth
        : double.infinity;
    final pictureWidth = math.max(
      AppGraphit.recipeRowPictureWidth,
      math.min(
        AppKcalPicture.widthFor(context, [
          for (final recipe in recipes)
            ?cookbookKcalText(
              l10n,
              recipe.portionValues,
              isEstimated: recipe.isEstimated,
            ),
        ], barHeight: AppGraphit.recipeRowBarHeight),
        widest,
      ),
    );
    final places = {
      for (final (index, recipe) in recipes.indexed)
        CookbookRecipeRow.rowKey(recipe.meal.id): index,
    };
    return SliverList.builder(
      itemCount: recipes.length,
      // A row keeps its state when the order changes.
      findChildIndexCallback: (key) => places[key],
      itemBuilder: (context, index) {
        final recipe = recipes[index];
        return CookbookRecipeRow(
          key: CookbookRecipeRow.rowKey(recipe.meal.id),
          recipe: recipe,
          pictureWidth: pictureWidth,
          horizontalPadding: horizontalPadding,
          onOpen: () => onOpen(recipe.meal),
          onRemove: () => onRemove(recipe.meal),
          // A recipe without kcal cannot be planned yet.
          onPlan: recipe.portionValues?.kcal == null
              ? null
              : () => onPlan(recipe.meal),
          onToggleFavorite: () => onToggleFavorite(recipe.meal),
        );
      },
    );
  }
}
