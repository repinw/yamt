import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/widgets/app_responsive_viewport.dart';
import 'package:yamt/core/widgets/app_section_header.dart';
import 'package:yamt/features/cookbook_new/domain/cookbook_overview.dart';
import 'package:yamt/features/cookbook_new/domain/cookbook_recipe_order.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cookbook_card_rows.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cookbook_page_button.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cookbook_recipe_list.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cookbook_running_section.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cookbook_sort_button.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cookbook_switch_bar.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Sections of the Kochbuch: "Läuft" when cook runs are running or old meals
/// are in the pot or have open rows, the button "Frei kochen", the switch
/// buttons with their row of cards, and the list of all recipes. A sliver, so
/// that list builds its rows lazily.
class CookbookSections extends StatelessWidget {
  /// Creates the sections of [overview].
  const new({
    required this.overview,
    required this.recipes,
    required this.onContinueMeal,
    required this.onFreeCooking,
    required this.onCreateTemplate,
    required this.onOpenTemplate,
    required this.onOpenRecipe,
    required this.onRemove,
    required this.onPlan,
    required this.onToggleFavorite,
    super.key,
  });

  /// Key of the button that starts free cooking.
  static const freeCookingKey = ValueKey<String>('cookbook-free-cooking');

  /// What the Kochbuch shows above the recipes.
  final CookbookOverview overview;

  /// The recipes in their order; `null` while they load.
  final List<CookbookRecipe>? recipes;

  /// Opens an old meal that is in the pot or still has open rows.
  final ValueChanged<PreparedMeal> onContinueMeal;

  /// Starts free cooking.
  final VoidCallback onFreeCooking;

  /// Starts combining a new Vorlage.
  final VoidCallback onCreateTemplate;

  /// Opens a Vorlage.
  final ValueChanged<PreparedMeal> onOpenTemplate;

  /// Opens the recipe page of a recipe.
  final ValueChanged<PreparedMeal> onOpenRecipe;

  /// Removes a Vorlage or recipe from the Kochbuch.
  final ValueChanged<PreparedMeal> onRemove;

  /// Plans one portion of a Vorlage or recipe for a day.
  final ValueChanged<PreparedMeal> onPlan;

  /// Marks a recipe as a favourite, or takes the mark off.
  final ValueChanged<PreparedMeal> onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final horizontal = responsivePageHorizontalPadding(context);
    final inset = EdgeInsets.symmetric(horizontal: horizontal);

    return SliverPadding(
      padding: EdgeInsets.only(
        top: AppSpacing.md,
        bottom: homeShellPageBottomPadding(context),
      ),
      sliver: SliverMainAxisGroup(
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.xxl,
              children: [
                if (overview.runs.isNotEmpty || overview.openMeals.isNotEmpty)
                  Padding(
                    padding: inset,
                    child: CookbookRunningSection(
                      runs: overview.runs,
                      openMeals: overview.openMeals,
                      onContinueMeal: onContinueMeal,
                    ),
                  ),
                Padding(
                  padding: inset,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: CookbookPageButton(
                      key: freeCookingKey,
                      icon: Icons.mic_rounded,
                      label: l10n.cookbookFreeCookingAction,
                      onPressed: onFreeCooking,
                    ),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.md,
                  children: [
                    Padding(padding: inset, child: const CookbookSwitchBar()),
                    CookbookCardRows(
                      templates: overview.templates,
                      horizontalPadding: horizontal,
                      onCreateTemplate: onCreateTemplate,
                      onOpen: (meal) => meal.recipeIngredients.isEmpty
                          ? onOpenTemplate(meal)
                          : onOpenRecipe(meal),
                      onRemove: onRemove,
                      onPlan: onPlan,
                    ),
                  ],
                ),
                if (recipes case final recipes? when recipes.isNotEmpty)
                  Padding(
                    padding: inset,
                    // Large text moves the sort button under the heading.
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        AppSectionHeader(title: l10n.cookbookAllRecipesTitle),
                        const CookbookSortButton(),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          if (recipes case final recipes?)
            SliverPadding(
              // Close under the heading; without a recipe there is none, and
              // the text stands as a section of its own.
              padding: EdgeInsets.only(
                top: recipes.isEmpty ? AppSpacing.xxl : AppSpacing.xs,
              ),
              sliver: CookbookRecipeList(
                recipes: recipes,
                horizontalPadding: horizontal,
                onOpen: onOpenRecipe,
                onRemove: onRemove,
                onPlan: onPlan,
                onToggleFavorite: onToggleFavorite,
              ),
            ),
        ],
      ),
    );
  }
}
