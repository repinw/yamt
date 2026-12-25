import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/utils/no_break_space.dart';
import 'package:yamt/features/cookbook_new/domain/cookbook_overview.dart';
import 'package:yamt/features/cookbook_new/presentation/models/recipe_view.dart';
import 'package:yamt/features/cookbook_new/presentation/recipe_cook_flow.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_bottom_bar.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The bottom bar of the recipe page: "Vorbereiten", "Weiter vorbereiten",
/// "Kochen", or "Weiter kochen" with the step ([cookStepNumber]) for the cook
/// run [run] of [view].
class RecipeCookBar extends ConsumerWidget {
  /// Creates the bar of [view].
  const new({
    required this.view,
    required this.run,
    required this.isKnown,
    required this.isCooking,
    super.key,
  });

  /// Key of the button.
  static const cookKey = ValueKey<String>('recipe-cook');

  /// The recipe being shown.
  final RecipeView view;

  /// The recipe's cook run, `null` while it has none (and for a Vorlage).
  final CookRun? run;

  /// Whether the page knows which Fassung it shows. Until then the button
  /// is off: a tap would cook the Original.
  final bool isKnown;

  /// Whether the recipe is being put into the pot right now.
  final bool isCooking;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final run = this.run;

    return RecipeBottomBar(
      buttonKey: cookKey,
      label: switch ((view.isVorlage, run)) {
        // A Vorlage goes straight into the pot.
        (true, _) => l10n.cookingCookAction,
        (false, null) => l10n.recipePrepareAction,
        (
          false,
          CookRun(needsAssigning: true) || CookRun(step: CookRunStep.paused),
        ) =>
          l10n.recipeContinuePreparing,
        (false, CookRun(step: CookRunStep.pots || CookRunStep.assign)) =>
          l10n.cookingCookAction,
        (false, final run?) => switch (cookStepNumber(run)) {
          // "Schritt 3" stays on one line.
          final step? =>
            l10n
                .recipeContinueCookingStep(step)
                .replaceFirst(' $step', '$noBreakSpace$step'),
          null => l10n.recipeContinueCooking,
        },
      },
      onPressed:
          !isKnown || isCooking || (run == null && view.activeLines.isEmpty)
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
        ref: ref,
        recipeId: view.recipe.id,
        run: run,
        portions: view.portions,
      );
    }
  }
}
