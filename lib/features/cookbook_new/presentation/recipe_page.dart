import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/features/cookbook_new/application/recipe_line_icons.dart';
import 'package:yamt/features/cookbook_new/application/recipe_versions.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_version.dart';
import 'package:yamt/features/cookbook_new/domain/step_text_portions.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_controller.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_planned_nutrition.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/shown_recipe.dart';
import 'package:yamt/features/cookbook_new/presentation/cookbook_remove_flow.dart';
import 'package:yamt/features/cookbook_new/presentation/models/recipe_view.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_async_view.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_cook_bar.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_hero.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_ingredient_rows.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_line_nutrition_section.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_portion_nutrition.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_portions_hint.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_portions_row.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_section_header.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_step_list.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_version_summary.dart';
import 'package:yamt/features/recipes/application/cook_run_providers.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// A saved recipe or Vorlage: photo and name, then the values of the shown
/// Fassung, the Fassung with the portions, ingredients, steps, and nutrition
/// table. "Bearbeiten" in the menu changes the recipe in the editor. While it
/// has a cook run, each ingredient shows where it stands in it, the Fassung and
/// portions are fixed, and the recipe stays in the Kochbuch. The main button
/// ([RecipeCookBar]) prepares or cooks. A recipe whose estimate does not fit
/// its lines is estimated in the background while the page says so. Until the
/// cook run and the shown Fassung are known, nothing shows below the photo and
/// the button is off, so nothing moves when they arrive.
class RecipePage extends ConsumerStatefulWidget {
  /// Creates the page of the recipe [recipeId].
  const new({required this.recipeId, super.key});

  /// Key of the main button.
  static const ValueKey<String> cookKey = RecipeCookBar.cookKey;

  /// Key of the portion count.
  static const portionsKey = ValueKey<String>('recipe-portions');

  /// Key of the button that adds a portion.
  static const morePortionsKey = ValueKey<String>('recipe-portions-more');

  /// Key of "Bearbeiten" in the menu.
  static const editKey = ValueKey<String>('recipe-edit');

  /// Key of the retry button after a load failure.
  static const retryKey = ValueKey<String>('recipe-retry');

  /// Key of the note that the recipe is gone.
  static const notFoundKey = ValueKey<String>('recipe-not-found');

  /// The saved recipe.
  final String recipeId;

  @override
  ConsumerState<RecipePage> createState() => _RecipePageState();
}

class _RecipePageState extends ConsumerState<RecipePage> {
  @override
  void initState() {
    super.initState();
    ref.listenManual(shownRecipeProvider(widget.recipeId), (previous, next) {
      final shown = next.value;
      if (shown == null) return;
      _sayWhenGone(previous?.value?.version, shown);
      // Each version of the lines and portions the page shows is estimated
      // once; the page waits for it from the first frame.
      ref
          .read(recipeControllerProvider(widget.recipeId).notifier)
          .estimateIfMissing(shown);
    }, fireImmediately: true);
  }

  // The Fassung [before] left the page while it was open, although the cook
  // did not choose another one: someone else deleted it.
  void _sayWhenGone(RecipeVersion? before, ShownRecipe shown) {
    if (before == null ||
        before.id == lastCookVersionId ||
        shown.version != null ||
        shown.run != null) {
      return;
    }
    // Another cooking or a choice took it off the page: it is still there.
    final versions = ref.read(recipeVersionsProvider(widget.recipeId)).value;
    if (versions?.any((version) => version.id == before.id) ?? true) return;
    ScaffoldMessenger.of(context).showAppSnackBar(
      AppLocalizations.of(context)!.recipeVersionGone(before.name),
      tone: AppSnackBarTone.info,
    );
  }

  @override
  Widget build(BuildContext context) {
    final recipeId = widget.recipeId;
    final l10n = AppLocalizations.of(context)!;
    final viewAsync = ref.watch(recipeViewProvider(recipeId, l10n.localeName));
    final shown = ref.watch(shownRecipeProvider(recipeId));
    ref
      // The lines this page shows get their drawn icons.
      ..watch(recipeLineIconsProvider(recipeId))
      // The menu "Fassung" opens with them, and the page notices when the
      // shown one leaves.
      ..watch(recipeVersionsProvider(recipeId));
    final isCooking = ref.watch(
      recipeControllerProvider(recipeId).select((draft) => draft.isCooking),
    );

    return Scaffold(
      backgroundColor: FoodLabelColors.of(context).paper,
      body: RecipeAsyncView(
        value: viewAsync,
        notFoundKey: RecipePage.notFoundKey,
        retryKey: RecipePage.retryKey,
        data: (view) =>
            _RecipeBody(view: view, shown: shown.value, isCooking: isCooking),
      ),
    );
  }
}

class _RecipeBody extends ConsumerWidget {
  const new({required this.view, required this.shown, required this.isCooking});

  final RecipeView view;

  // `null` while it is not known yet what shows.
  final ShownRecipe? shown;

  final bool isCooking;

  // The one way to "Bearbeiten": the recipe, or else the running cooking.
  void _onEdit(BuildContext context, CookRun? run) => unawaited(
    context.push(
      run == null
          ? AppRoutes.homeRecipeEditPath(view.recipe.id)
          : AppRoutes.homeCookRunEditPath(run.id),
    ),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recipe = view.recipe;
    final shown = this.shown;
    final runAsync = ref.watch(recipeCookRunProvider(recipe.id));
    final run = view.isVorlage ? null : runAsync.value;
    // The editor writes recipes, no Vorlage; an unknown run has no page yet.
    final onEdit = view.isVorlage || isCooking || !runAsync.hasValue
        ? null
        : () => _onEdit(context, run);
    // A recipe that is being cooked stays, also while the run is not known.
    final isBeingCooked =
        isCooking || run != null || (!view.isVorlage && !runAsync.hasValue);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Nothing scrolls under the status bar; the photo starts below it.
        Expanded(
          child: SafeArea(
            bottom: false,
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                RecipeHero(
                  recipe: recipe,
                  onEdit: onEdit,
                  editKey: RecipePage.editKey,
                  onRemove: isBeingCooked
                      ? null
                      : () => unawaited(
                          CookbookRemoveFlow.remove(
                            context,
                            template: view.saved,
                            closePage: true,
                          ),
                        ),
                ),
                if (shown != null)
                  _RecipeContent(view: view, shown: shown, run: run),
                const SizedBox(height: AppSpacing.xl),
              ],
            ),
          ),
        ),
        RecipeCookBar(
          view: view,
          run: run,
          isKnown: shown != null,
          isCooking: isCooking,
        ),
      ],
    );
  }
}

// What stands between the photo and the end of the page.
class _RecipeContent extends ConsumerWidget {
  const new({required this.view, required this.shown, required this.run});

  final RecipeView view;
  final ShownRecipe shown;
  final CookRun? run;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final recipe = view.recipe;
    final steps = recipe.recipeInstructions;
    // One watch here: computed in a child's build, it would dirty a sibling.
    final portion = ref.watch(shownRecipePortionProvider(recipe.id));
    final textPortions = stepTextPortions(
      original: shown.saved,
      steps: steps,
      version: shown.version,
      lastTime: shown.lastTime,
      run: run,
    );
    final portions = RecipePortionsRow(
      portions: view.portions,
      onChanged: run == null
          ? (count) => ref
                .read(recipeControllerProvider(recipe.id).notifier)
                .setPortions(count)
          : null,
      countKey: RecipePage.portionsKey,
      moreKey: RecipePage.morePortionsKey,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // A Vorlage has neither Fassungen nor estimated values.
        if (view.isVorlage)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.md,
              AppSpacing.xl,
              0,
            ),
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: portions,
            ),
          )
        else
          RecipeVersionSummary(
            shown: shown,
            portion: portion,
            portions: portions,
          ),
        const SizedBox(height: AppSpacing.xs),
        RecipeIngredientRows(view: view, run: run, lastTime: shown.lastTime),
        // Without steps there is no "Zubereitung" either.
        if (steps.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          RecipeSectionHeader(title: l10n.recipeStepsTitle),
          if (!view.isVorlage && textPortions != view.portions)
            RecipePortionsHint(
              textPortions: textPortions,
              portions: view.portions,
            ),
          RecipeStepList(steps: steps),
        ],
        if (!view.isVorlage) ...[
          RecipePortionNutrition(shown: shown, portion: portion),
          if (view.lineNutrition case final rows? when run == null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.md,
                AppSpacing.xl,
                0,
              ),
              child: RecipeLineNutritionSection(
                rows: rows,
                portions: view.portions,
              ),
            ),
        ],
      ],
    );
  }
}
