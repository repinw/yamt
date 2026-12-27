import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/inventory/presentation/widgets/recipe_photo_card.dart';
import 'package:yamt/features/kochmodus/application/cook_run_meal.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_keep_controller.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_view.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_done_meal.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_row_texts.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_step_foot.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_version_card.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The end screen after "In den Vorrat legen": per meal of
/// [KochmodusView.finished] the grams that go into each portion, large, the
/// count with the kcal of one and its fat, carbs and protein, and that it lies
/// in the Vorrat now; below "Jetzt essen", which opens the first meal's page
/// in the Vorrat, and "Zum Kochbuch". Under the meals stands at most one card:
/// "Als Fassung merken?" when this cooking has one, else the photo question for
/// a recipe without an own photo ([RecipePhotoCard]). The page of "Jetzt
/// essen" does not ask it again.
///
/// Both leave the cooking page with a go; nothing waits for the push that
/// opened it.
class KochmodusDoneView extends ConsumerWidget {
  /// Creates the step of [view] for the cooking of [target].
  const new({required this.target, required this.view, super.key});

  /// Key of "Jetzt essen".
  static const eatKey = ValueKey<String>('kochmodus-done-eat');

  /// Key of "Zum Kochbuch".
  static const cookbookKey = ValueKey<String>('kochmodus-done-cookbook');

  /// What the page cooks; actions go to its controller.
  final KochmodusTarget target;

  /// The cooking as it is now.
  final KochmodusView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final keep = ref.watch(kochmodusKeepControllerProvider(target));
    final finished = view.finished;
    if (finished == null) return const SizedBox.shrink();
    final first = finished.meals.firstOrNull;
    final potOf = {
      for (final meal in view.portion.meals)
        cookMealId(view.run, meal.potId): meal.potId,
    };
    final unknownNote = kochmodusUnknownNote(
      l10n,
      view,
      kcal: finished.meals.map((meal) => meal.perServing?.kcal ?? 0).sum,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              padding: AppInsets.pageLarge,
              // The card brings its own space, which is gone with it.
              child: Column(
                children: [
                  Column(
                    spacing: AppSpacing.xxl,
                    children: [
                      for (final meal in finished.meals)
                        KochmodusDoneMealSummary(
                          meal: meal,
                          // As the table of "Fertig gekocht".
                          approximate: kochmodusMealIsApproximate(
                            view,
                            potOf[meal.id],
                          ),
                        ),
                      if (unknownNote != null)
                        Text(
                          unknownNote,
                          textAlign: TextAlign.center,
                          style: textTheme.bodyLarge?.copyWith(
                            color: colors.muted,
                          ),
                        ),
                      if (finished.inCookbook)
                        Text(
                          l10n.kochmodusDoneInCookbook,
                          textAlign: TextAlign.center,
                          style: textTheme.bodyLarge?.copyWith(
                            color: colors.muted,
                          ),
                        ),
                      if (keep != null)
                        KochmodusVersionCard(target: target, keep: keep),
                    ],
                  ),
                  // At most one card: the Fassung goes first.
                  if (keep == null)
                    RecipePhotoCard(
                      recipeId: finished.recipeId,
                      padding: const EdgeInsets.only(top: AppSpacing.xxl),
                    ),
                ],
              ),
            ),
          ),
        ),
        KochmodusStepFoot(
          children: [
            if (first != null)
              FilledButton(
                key: eatKey,
                onPressed: () => context.go(
                  AppRoutes.homeInventoryMealPath(first.id, afterCooking: true),
                ),
                style: KochmodusStepFoot.mainButtonStyle(context),
                child: Text(l10n.kochmodusDoneEat),
              ),
            OutlinedButton(
              key: cookbookKey,
              onPressed: () => context.go(AppRoutes.homeInventoryTemplates),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(AppGraphit.buttonHeight),
              ),
              child: Text(l10n.kochmodusBackToCookbook),
            ),
          ],
        ),
      ],
    );
  }
}
