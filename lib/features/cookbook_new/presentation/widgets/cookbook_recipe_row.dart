import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/app_kcal_picture.dart';
import 'package:yamt/core/widgets/app_syllable_text.dart';
import 'package:yamt/features/cookbook_new/domain/cookbook_recipe_order.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cookbook_entry_ink_well.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cookbook_recipe_value_line.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'recipe_picture.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Recipe in the Kochbuch list, under a hairline: its picture with the kcal of
/// one portion in a comparison bar, its name with the macros, and the heart of
/// a favourite. A tap opens the recipe page.
class CookbookRecipeRow extends StatelessWidget {
  /// Creates the row of [recipe].
  const new({
    required this.recipe,
    required this.pictureWidth,
    required this.horizontalPadding,
    required this.onOpen,
    required this.onRemove,
    required this.onPlan,
    required this.onToggleFavorite,
    super.key,
  });

  /// Key of the row of the recipe [id].
  static ValueKey<String> rowKey(String id) =>
      ValueKey<String>('cookbook-recipe-$id');

  /// Key of the picture in the row of the recipe [id].
  static ValueKey<String> pictureKey(String id) =>
      ValueKey<String>('cookbook-recipe-picture-$id');

  /// Key of the heart in the row of the recipe [id].
  static ValueKey<String> heartKey(String id) =>
      ValueKey<String>('cookbook-recipe-heart-$id');

  /// The recipe.
  final CookbookRecipe recipe;

  /// Width of the picture with its kcal bar, one for the whole list.
  final double pictureWidth;

  /// The space left and right of the content; the hairline runs through.
  final double horizontalPadding;

  /// Opens the recipe.
  final VoidCallback onOpen;

  /// Removes the recipe.
  final VoidCallback onRemove;

  /// Plans one portion of the recipe for a day.
  final VoidCallback? onPlan;

  /// Marks the recipe as a favourite, or takes the mark off.
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    final meal = recipe.meal;
    final l10n = AppLocalizations.of(context)!;
    final kcalText = cookbookKcalText(
      l10n,
      recipe.portionValues,
      isEstimated: recipe.isEstimated,
    );
    return CookbookEntryInkWell(
      onOpen: onOpen,
      onRemove: onRemove,
      onPlan: onPlan,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: colors.rule)),
        ),
        child: Padding(
          // The heart brings its own room to the right edge.
          padding: EdgeInsets.fromLTRB(
            horizontalPadding,
            AppSpacing.xs,
            AppSpacing.tight,
            AppSpacing.xs,
          ),
          child: Row(
            spacing: AppSpacing.md,
            children: [
              // The list's width holds, also where its kcal text would
              // widen the piece.
              SizedBox(
                width: pictureWidth,
                child: AppKcalPicture(
                  key: pictureKey(meal.id),
                  picture: RecipePicture(recipe: meal, fillsFrame: true),
                  kcal: kcalText,
                  reference: l10n.commonPerPortion,
                  width: pictureWidth,
                  pictureHeight: AppGraphit.recipeRowPictureHeight,
                  barHeight: AppGraphit.recipeRowBarHeight,
                  radius: AppRadius.md,
                  readsKcal: false,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.tight,
                  children: [
                    AppSyllableText(
                      meal.name,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(color: colors.ink),
                    ),
                    CookbookRecipeValueLine(
                      values: recipe.portionValues,
                      kcalText: kcalText,
                    ),
                  ],
                ),
              ),
              _Heart(
                key: heartKey(meal.id),
                isFavorite: meal.isPinned,
                onTap: onToggleFavorite,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The switch "Favorit": a filled heart in the text color while it is on, an
/// outline in the quiet color while it is off.
class _Heart extends StatelessWidget {
  const new({required this.isFavorite, required this.onTap, super.key});

  final bool isFavorite;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    return Semantics(
      container: true,
      toggled: isFavorite,
      label: AppLocalizations.of(context)!.cookbookFavoriteLabel,
      onTap: onTap,
      excludeSemantics: true,
      child: IconButton(
        style: IconButton.styleFrom(
          minimumSize: const Size.square(AppSizes.minTapTarget),
        ),
        onPressed: onTap,
        icon: Icon(
          isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          color: isFavorite ? colors.ink : colors.muted,
        ),
      ),
    );
  }
}
