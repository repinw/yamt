import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/core/widgets/app_kcal_picture.dart';
import 'package:yamt/features/cookbook_new/domain/cookbook_recipe_order.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/'
    'cookbook_row_controller.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/'
    'cookbook_sorted_recipes.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cookbook_card.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cookbook_new_template_tile.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cookbook_recipe_value_line.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cookbook_vorlage_picture.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'recipe_picture.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The row of cards of the chosen switch button: the recipes cooked last, the
/// favourites, or "Neue Vorlage" and the Vorlagen. It scrolls sideways.
///
/// All three rows are laid out, so that every card and the line of an empty
/// row are as high as the highest card of the three, at least
/// [AppGraphit.cookbookCardHeight], and the page below does not move when the
/// row changes. A row starts again at its first card when it is chosen anew or
/// gets a new first card.
class CookbookCardRows extends ConsumerWidget {
  /// Creates the rows.
  const new({
    required this.templates,
    required this.horizontalPadding,
    required this.onCreateTemplate,
    required this.onOpen,
    required this.onRemove,
    required this.onPlan,
    super.key,
  });

  /// Key of the sideways scrolling row.
  static const cardsKey = ValueKey<String>('cookbook-cards');

  /// Key of the line of an empty row.
  static const emptyKey = ValueKey<String>('cookbook-row-empty');

  /// Key of the tile that combines a new Vorlage.
  static const createKey = ValueKey<String>('cookbook-new-template');

  /// The Vorlagen.
  final List<PreparedMeal> templates;

  /// Space before the first and after the last card.
  final double horizontalPadding;

  /// Starts combining a new Vorlage.
  final VoidCallback onCreateTemplate;

  /// Opens a recipe or Vorlage.
  final ValueChanged<PreparedMeal> onOpen;

  /// Removes a recipe or Vorlage.
  final ValueChanged<PreparedMeal> onRemove;

  /// Plans a recipe or Vorlage.
  final ValueChanged<PreparedMeal> onPlan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final chosen = ref.watch(cookbookRowControllerProvider);
    final recipes = ref.watch(cookbookCardRecipesProvider);
    // The next card peeks in at the right edge.
    final width = math.min(
      isLargeText(context)
          ? AppGraphit.cookbookCardLargeTextWidth
          : AppGraphit.cookbookCardWidth,
      MediaQuery.sizeOf(context).width - horizontalPadding - AppSpacing.xxxxl,
    );

    return ConstrainedBox(
      key: cardsKey,
      constraints: const BoxConstraints(
        minHeight: AppGraphit.cookbookCardHeight,
      ),
      child: IntrinsicHeight(
        child: IndexedStack(
          index: chosen.index,
          sizing: StackFit.expand,
          children: [
            for (final row in CookbookRow.values)
              KeyedSubtree(
                key: ValueKey((
                  row,
                  row == chosen,
                  switch (row) {
                    CookbookRow.recent => recipes?.recent.firstOrNull?.meal.id,
                    CookbookRow.favourites =>
                      recipes?.favourites.firstOrNull?.meal.id,
                    CookbookRow.templates => null,
                  },
                )),
                child: switch (row) {
                  CookbookRow.recent => _recipeRow(
                    context,
                    recipes?.recent,
                    emptyLine: l10n.cookbookEmptyLastCookedLine,
                    width: width,
                  ),
                  CookbookRow.favourites => _recipeRow(
                    context,
                    recipes?.favourites,
                    emptyLine: l10n.cookbookEmptyFavoritesLine,
                    width: width,
                  ),
                  CookbookRow.templates => _vorlagenRow(context, width),
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _recipeRow(
    BuildContext context,
    List<CookbookRecipe>? recipes, {
    required String emptyLine,
    required double width,
  }) {
    if (recipes == null) {
      return const SizedBox.shrink();
    }
    if (recipes.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
        child: Align(
          key: emptyKey,
          alignment: Alignment.centerLeft,
          child: Text(
            emptyLine,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: FoodLabelColors.of(context).muted),
          ),
        ),
      );
    }
    final l10n = AppLocalizations.of(context)!;
    final cards = [
      for (final recipe in recipes)
        (
          recipe: recipe,
          kcalText: cookbookKcalText(
            l10n,
            recipe.portionValues,
            isEstimated: recipe.isEstimated,
          ),
        ),
    ];
    final pictureWidth = _pictureWidth(context, [
      for (final card in cards) ?card.kcalText,
    ], cardWidth: width);
    return _SidewaysRow(
      horizontalPadding: horizontalPadding,
      children: [
        for (final (recipe: CookbookRecipe(:meal, :portionValues), :kcalText)
            in cards)
          CookbookCard(
            key: CookbookCard.cardKey(meal.id),
            id: meal.id,
            name: meal.name,
            isVorlage: false,
            picture: RecipePicture(recipe: meal, fillsFrame: true),
            values: portionValues,
            kcalText: kcalText,
            width: width,
            pictureWidth: pictureWidth,
            onOpen: () => onOpen(meal),
            onRemove: () => onRemove(meal),
            // A recipe without kcal cannot be planned yet.
            onPlan: portionValues?.kcal == null ? null : () => onPlan(meal),
          ),
      ],
    );
  }

  Widget _vorlagenRow(BuildContext context, double width) {
    final l10n = AppLocalizations.of(context)!;
    final cards = templates.map((meal) {
      final values = _portionOf(meal);
      return (
        meal: meal,
        values: values,
        kcalText: cookbookKcalText(l10n, values, isEstimated: false),
      );
    }).toList();
    final pictureWidth = _pictureWidth(context, [
      for (final card in cards) ?card.kcalText,
    ], cardWidth: width);
    return _SidewaysRow(
      horizontalPadding: horizontalPadding,
      children: [
        CookbookNewTemplateTile(
          key: createKey,
          width: math.min(
            MediaQuery.textScalerOf(context)
                .scale(AppGraphit.cookbookNewTemplateWidth),
            width,
          ),
          onTap: onCreateTemplate,
        ),
        for (final (:meal, :values, :kcalText) in cards)
          CookbookCard(
            key: CookbookCard.cardKey(meal.id),
            id: meal.id,
            name: meal.name,
            isVorlage: true,
            picture: CookbookVorlagePicture(meal: meal),
            values: values,
            kcalText: kcalText,
            width: width,
            pictureWidth: pictureWidth,
            onOpen: () => onOpen(meal),
            onRemove: () => onRemove(meal),
            onPlan: () => onPlan(meal),
          ),
      ],
    );
  }

  /// One width for the pictures of the cards of a row, after its longest
  /// kcal; at large text no wider than leaves the name of a card of
  /// [cardWidth] its room.
  double _pictureWidth(
    BuildContext context,
    List<String> kcalTexts, {
    required double cardWidth,
  }) => math.max(
    AppGraphit.cookbookCardPictureWidth,
    math.min(
      AppKcalPicture.widthFor(
        context,
        kcalTexts,
        barHeight: AppGraphit.cookbookCardBarHeight,
      ),
      isLargeText(context)
          ? cardWidth - 2 * AppSpacing.xs - AppGraphit.cookbookNameMinWidth
          : double.infinity,
    ),
  );

  /// One portion of a Vorlage; `null` while its kcal are unknown.
  NutritionFacts? _portionOf(PreparedMeal meal) {
    if (meal.totalKcal <= 0) {
      return null;
    }
    final portions = meal.totalPortions < 1 ? 1 : meal.totalPortions;
    return NutritionFacts(
      kcal: meal.totalKcal / portions,
      protein: meal.totalProtein / portions,
      carbs: meal.totalCarbs / portions,
      fat: meal.totalFat / portions,
    );
  }
}

/// Cards side by side, each as high as the row, scrolling sideways.
class _SidewaysRow extends StatelessWidget {
  const new({required this.horizontalPadding, required this.children});

  final double horizontalPadding;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: children,
    ),
  );
}
