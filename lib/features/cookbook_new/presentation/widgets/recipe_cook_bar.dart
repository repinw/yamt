import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/cookbook_new/presentation/models/recipe_view.dart';
import 'package:yamt/features/cookbook_new/presentation/recipe_cook_flow.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_bottom_bar.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The bottom bar of the recipe page: "Vorbereiten", "Weiter", or "Kochen"
/// for the cook run [run] of [view], with a note above it while ingredients
/// are still open ([hasOpenLines]).
class RecipeCookBar extends ConsumerWidget {
  /// Creates the bar of [view].
  const new({
    required this.view,
    required this.run,
    required this.isCooking,
    required this.hasOpenLines,
    super.key,
  });

  /// Key of the "Vorbereiten", "Weiter", or "Kochen" button.
  static const cookKey = ValueKey<String>('recipe-cook');

  /// Key of the note that cooking needs every ingredient settled.
  static const openHintKey = ValueKey<String>('recipe-open-hint');

  /// The recipe being shown.
  final RecipeView view;

  /// The recipe's cook run, `null` while it has none (and for a Vorlage).
  final CookRun? run;

  /// Whether the recipe is being put into the pot right now.
  final bool isCooking;

  /// Whether an ingredient is still open.
  final bool hasOpenLines;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final run = this.run;

    return RecipeBottomBar(
      header: hasOpenLines
          ? Text(
              l10n.recipeCookNeedsAllLines,
              key: openHintKey,
              textAlign: TextAlign.center,
              style: textTheme.bodySmall?.copyWith(color: colors.muted),
            )
          : null,
      buttonKey: cookKey,
      label: switch ((view.isVorlage, run)) {
        // A Vorlage goes straight into the pot.
        (true, _) => l10n.cookingCookAction,
        (false, null) => l10n.recipePrepareAction,
        (
          false,
          CookRun(
            needsAssigning: false,
            step: CookRunStep.pots || CookRunStep.assign,
          ),
        ) =>
          l10n.cookingCookAction,
        (false, _) => l10n.cookbookContinueAction,
      },
      onPressed: isCooking || (run == null && view.activeLines.isEmpty)
          ? null
          : () => _cook(context, ref, run),
    );
  }

  void _cook(BuildContext context, WidgetRef ref, CookRun? run) {
    if (view.isVorlage) {
      unawaited(
        RecipeCookFlow.cook(
          context: context,
          ref: ref,
          recipeId: view.recipe.id,
        ),
      );
    } else {
      RecipeCookFlow.open(
        context: context,
        recipeId: view.recipe.id,
        run: run,
        portions: view.portions,
      );
    }
  }
}
