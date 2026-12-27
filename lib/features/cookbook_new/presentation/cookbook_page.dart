import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/widgets/app_state_views.dart';
import 'package:yamt/core/widgets/home_shell_tab_top_chrome.dart';
import 'package:yamt/features/cookbook_new/domain/cookbook_overview.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/'
    'cookbook_controller.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/'
    'cookbook_sorted_recipes.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/'
    'recipe_estimates_controller.dart';
import 'package:yamt/features/cookbook_new/presentation/cookbook_favorite_flow.dart';
import 'package:yamt/features/cookbook_new/presentation/'
    'cookbook_remove_flow.dart';
import 'package:yamt/features/cookbook_new/presentation/recipe_plan_flow.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cookbook_sections.dart';
import 'package:yamt/features/inventory/presentation/'
    'inventory_template_create_flow.dart';
import 'package:yamt/features/inventory/presentation/'
    'prepared_meal_detail_flow.dart';
import 'package:yamt/features/kitchen_utensils/presentation/widgets/'
    'kitchen_utensils_button.dart';
import 'package:yamt/features/recipes/application/recipe_last_cook_providers.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/'
    'shopping_header_tool.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Kochbuch tab: meals still in the pot, free cooking, one row of cards with
/// the recipes cooked last, the favourites or the Vorlagen, and all recipes.
/// New recipes start from the lime "Rezept" button of the home bar.
///
/// While cook runs are listed, the page jumps back to the top whenever it
/// shows again (back to the tab or back from a page above it), so "Läuft"
/// stands in view (#980).
class CookbookPage extends ConsumerStatefulWidget {
  /// Creates the Kochbuch page.
  const new({super.key});

  /// Key of the retry button after a load failure.
  static const retryKey = ValueKey<String>('cookbook-retry');

  @override
  ConsumerState<CookbookPage> createState() => _CookbookPageState();
}

class _CookbookPageState extends ConsumerState<CookbookPage> {
  final _scrollController = ScrollController();

  /// Whether the page was in view at the last check; the tab shell and a page
  /// above it both switch the tickers off while the page is covered.
  var _wasVisible = true;

  /// Whether the page showed again and waits for the first settled overview.
  var _jumpDue = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final isVisible = TickerMode.valuesOf(context).enabled;
    if (isVisible && !_wasVisible) {
      _jumpDue = true;
      _jumpToRunsIfDue(ref.read(cookbookControllerProvider));
    }
    _wasVisible = isVisible;
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// Once the page showed again, the jump stays due until the overview has
  /// settled (not loading, with a value), so a run that started while the page
  /// was covered is counted. Then it jumps to the top if runs are listed.
  void _jumpToRunsIfDue(AsyncValue<CookbookOverview> overview) {
    final value = overview.value;
    if (!_jumpDue || overview.isLoading || value == null) {
      return;
    }
    _jumpDue = false;
    if (value.runs.isNotEmpty && _scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = cookbookControllerProvider;
    final overviewAsync = ref.watch(provider);
    // Riverpod pauses only watches while the tab is hidden or covered, not
    // listens. This listen keeps the overview live on purpose, so a run that
    // started while away is in the overview when the page shows again.
    ref.listen(provider, (previous, next) => _jumpToRunsIfDue(next));
    final recipes = ref.watch(cookbookSortedRecipesProvider);
    // Estimates the recipes without a fitting estimate while the page lives.
    ref.watch(recipeEstimatesControllerProvider);

    final body = overviewAsync.when(
      data: (overview) => CookbookSections(
        overview: overview,
        recipes: recipes,
        onContinueMeal: (meal) => unawaited(
          meal.isInPot
              ? context.push(AppRoutes.homeCookedMealPath(meal.id))
              : PreparedMealDetailFlow.open(
                  context: context,
                  ref: ref,
                  meal: meal,
                ),
        ),
        onCreateTemplate: () => unawaited(
          InventoryTemplateCreateFlow.create(context: context, ref: ref),
        ),
        onFreeCooking: () =>
            unawaited(context.push<void>(AppRoutes.homeFreeCooking)),
        onOpenTemplate: (template) =>
            unawaited(context.push(AppRoutes.homeRecipePath(template.id))),
        onOpenRecipe: (recipe) =>
            unawaited(context.push(AppRoutes.homeRecipePath(recipe.id))),
        onToggleFavorite: (recipe) =>
            unawaited(CookbookFavoriteFlow.toggle(context, ref, recipe)),
        onRemove: (template) =>
            unawaited(CookbookRemoveFlow.remove(context, template: template)),
        onPlan: (template) => unawaited(
          RecipePlanFlow.plan(
            context: context,
            ref: ref,
            recipeId: template.id,
            // The Fassung whose values the row shows.
            versionId: ref
                .read(newestRecipeLastCooksProvider)
                .value?[template.id]
                ?.versionId,
          ),
        ),
      ),
      loading: () => const SliverFillRemaining(
        hasScrollBody: false,
        child: AppLoadingView(),
      ),
      error: (error, stackTrace) => SliverFillRemaining(
        hasScrollBody: false,
        child: AppErrorRetryView(
          retryButtonKey: CookbookPage.retryKey,
          message: l10n.cookbookLoadFailed,
          retryLabel: l10n.inventoryRetryAction,
          onRetry: () => ref.read(provider.notifier).retry(),
        ),
      ),
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          HomeShellTabTopChrome(
            title: l10n.homeCookbook,
            tools: const [
              KitchenUtensilsButton(),
              ShoppingHeaderTool(onlyWithOpenEntries: true),
            ],
          ),
          body,
        ],
      ),
    );
  }
}
