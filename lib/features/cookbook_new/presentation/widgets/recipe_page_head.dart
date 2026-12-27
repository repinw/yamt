import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/'
    'recipe_plan_controller.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/'
    'shown_recipe.dart';
import 'package:yamt/features/cookbook_new/presentation/cookbook_favorite_flow.dart';
import 'package:yamt/features/cookbook_new/presentation/cookbook_remove_flow.dart';
import 'package:yamt/features/cookbook_new/presentation/models/recipe_view.dart';
import 'package:yamt/features/cookbook_new/presentation/recipe_plan_flow.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_hero.dart';

/// The head of the recipe page ([RecipeHero]) with what its buttons do.
class RecipePageHead extends ConsumerWidget {
  /// Creates the head of the recipe of [view].
  const new({
    required this.view,
    required this.shown,
    required this.onEdit,
    required this.editKey,
    required this.canRemove,
    super.key,
  });

  /// The recipe or Vorlage.
  final RecipeView view;

  /// The shown Fassung; `null` while it is not known yet.
  final ShownRecipe? shown;

  /// Opens the recipe editor; `null` leaves "Bearbeiten" out.
  final VoidCallback? onEdit;

  /// Key of "Bearbeiten" in the menu.
  final Key editKey;

  /// Whether "Entfernen" can be tapped.
  final bool canRemove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recipeId = view.recipe.id;
    final versionId = shown?.versionId;
    // A recipe without values would count as 0 kcal, so "Planen" waits.
    final canPlan =
        view.isVorlage ||
        (shown != null &&
            ref.watch(recipePlanTargetProvider(recipeId, versionId)) != null);

    return RecipeHero(
      recipe: view.recipe,
      editKey: editKey,
      onEdit: onEdit,
      onPlan: canPlan
          ? () => unawaited(
              RecipePlanFlow.plan(
                context: context,
                ref: ref,
                recipeId: recipeId,
                versionId: versionId,
                onRecipePage: true,
              ),
            )
          : null,
      onToggleFavorite: view.isVorlage
          ? null
          : () => unawaited(
              CookbookFavoriteFlow.toggle(context, ref, view.saved),
            ),
      onRemove: canRemove
          ? () => unawaited(
              CookbookRemoveFlow.remove(
                context,
                template: view.saved,
                closePage: true,
              ),
            )
          : null,
    );
  }
}
