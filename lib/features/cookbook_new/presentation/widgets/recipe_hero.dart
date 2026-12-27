import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/app_image_placeholder.dart';
import 'package:yamt/core/widgets/app_syllable_text.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/'
    'recipe_picture_ingredients.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'recipe_head_bar.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'recipe_line_picture.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_picture.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';

/// The head of the recipe page, one layout for every picture kind: the
/// recipe's picture ([RecipePicture]) behind everything, back at the left and
/// the heart, "Planen", and the menu "⋯" with "Bearbeiten" and "Entfernen" at
/// the right on top, and the source and name of the recipe at the bottom over
/// the fade. Ingredients, in one row, and the letter stand in the band of the
/// fade, between the buttons and the text. Text on a picture needs the dark
/// palette in both themes. The buttons that do not fit beside back wrap into a
/// second row, and the head grows with them, with a long name, and with large
/// text.
class RecipeHero extends ConsumerWidget {
  /// Creates the head of [recipe].
  const new({
    required this.recipe,
    required this.onRemove,
    this.onPlan,
    this.onToggleFavorite,
    this.onEdit,
    this.editKey,
    super.key,
  });

  /// Key of the picture with everything on it.
  static const heroKey = ValueKey<String>('recipe-hero');

  /// Key of the picture itself.
  static const pictureKey = ValueKey<String>('recipe-head-picture');

  /// The recipe.
  final PreparedMeal recipe;

  /// Removes the recipe from the Kochbuch; `null` turns the entry off.
  final VoidCallback? onRemove;

  /// Plans the recipe; `null` locks "Planen".
  final VoidCallback? onPlan;

  /// Makes the recipe a favorite or ends it; `null` leaves the heart out, as
  /// for a Vorlage.
  final VoidCallback? onToggleFavorite;

  /// Opens the recipe editor; `null` leaves "Bearbeiten" out.
  final VoidCallback? onEdit;

  /// Key of "Bearbeiten" in the menu.
  final Key? editKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The ingredients and the letter stand in the band of the fade, never
    // behind the buttons or the name.
    final hasNoPhoto =
        RecipePicture.showsIngredients(ref, recipe) ||
        RecipePicture.showsOnlyLetter(recipe);
    final ingredients = hasNoPhoto
        ? ref.watch(recipePictureIngredientsProvider(recipe.id))
        : const <RecipePictureIngredient>[];
    final picture = KeyedSubtree(
      key: pictureKey,
      child: ingredients.isEmpty
          ? RecipePicture(
              recipe: recipe,
              fillsFrame: true,
              isUnderName: !hasNoPhoto,
            )
          : _IngredientRow(ingredients: ingredients),
    );
    return ConstrainedBox(
      key: heroKey,
      constraints: const BoxConstraints(minHeight: AppGraphit.recipeHeroHeight),
      child: Stack(
        // The buttons and the name share the whole height.
        fit: StackFit.passthrough,
        children: [
          Positioned.fill(
            child: hasNoPhoto
                ? const AppImageSurface(
                    fillsFrame: true,
                    child: SizedBox.expand(),
                  )
                : picture,
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.xs),
                child: RecipeHeadBar(
                  isFavorite: recipe.isPinned,
                  onRemove: onRemove,
                  onPlan: onPlan,
                  onToggleFavorite: onToggleFavorite,
                  onEdit: onEdit,
                  editKey: editKey,
                ),
              ),
              _Caption(
                recipe: recipe,
                // A letter alone takes a square; the row takes the width.
                band: !hasNoPhoto
                    ? null
                    : ingredients.isEmpty
                    ? Center(
                        child: SizedBox.square(
                          dimension: AppGraphit.photoShadeFadeHeight,
                          child: picture,
                        ),
                      )
                    : picture,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// The ingredients in one centred row of up to four.
class _IngredientRow extends StatelessWidget {
  const new({required this.ingredients});

  final List<RecipePictureIngredient> ingredients;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final size = math.min(
        constraints.maxWidth / ingredients.length,
        AppGraphit.photoShadeFadeHeight,
      );
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (final ingredient in ingredients)
            RecipeLinePicture(
              line: ingredient.line,
              icon: ingredient.icon,
              chosen: ingredient.chosen,
              size: size,
              surface: false,
            ),
        ],
      );
    },
  );
}

// The source and the name of the recipe on the lower edge of the picture,
// under the fade that holds the [band].
class _Caption extends StatelessWidget {
  const new({required this.recipe, this.band});

  final PreparedMeal recipe;
  final Widget? band;

  @override
  Widget build(BuildContext context) {
    const photo = FoodLabelColors.dark;
    final textTheme = Theme.of(context).textTheme;
    final source = switch (Uri.tryParse(recipe.recipeUrl ?? '')?.host) {
      final host? when host.isNotEmpty => host.replaceFirst('www.', ''),
      _ => null,
    };
    final text = Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.xs,
        AppSpacing.xl,
        AppSpacing.md,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.xs,
        children: [
          if (source != null)
            Text(
              source,
              style: textTheme.labelMedium?.copyWith(color: photo.ink),
            ),
          AppSyllableText(
            recipe.name,
            style: textTheme.headlineMedium?.copyWith(color: photo.ink),
          ),
        ],
      ),
    );
    // The shade starts softly above the text and is strong enough behind all
    // of it, so it reads on a white photo too.
    final shade = photo.paper.withValues(
      alpha: AppGraphit.photoTextShadeOpacity,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Shade(
          from: photo.paper.withValues(alpha: 0),
          to: shade,
          child: SizedBox(height: AppGraphit.photoShadeFadeHeight, child: band),
        ),
        _Shade(
          from: shade,
          to: photo.paper.withValues(alpha: AppGraphit.photoScrimOpacity),
          child: text,
        ),
      ],
    );
  }
}

class _Shade extends StatelessWidget {
  const new({required this.from, required this.to, required this.child});

  final Color from;
  final Color to;
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [from, to],
      ),
    ),
    child: child,
  );
}
