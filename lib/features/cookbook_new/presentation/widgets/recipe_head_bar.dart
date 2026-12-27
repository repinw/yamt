import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'recipe_head_bar_layout.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The buttons of the recipe head: back at the left, and at the right the
/// heart, "Planen", and the menu "⋯" with "Bearbeiten" and "Entfernen", each
/// on its own dark backing, so it reads on every picture.
class RecipeHeadBar extends StatelessWidget {
  /// Creates the bar.
  const new({
    required this.isFavorite,
    required this.onRemove,
    required this.onPlan,
    required this.onToggleFavorite,
    required this.onEdit,
    required this.editKey,
    super.key,
  });

  /// Key of the heart.
  static const favoriteKey = ValueKey<String>('recipe-favorite');

  /// Key of "Planen".
  static const planKey = ValueKey<String>('recipe-plan');

  /// Key of the menu "⋯".
  static const menuKey = ValueKey<String>('recipe-menu');

  /// Key of "Entfernen" in the menu.
  static const removeKey = ValueKey<String>('recipe-remove');

  /// Whether the recipe is a favorite.
  final bool isFavorite;

  /// Removes the recipe from the Kochbuch; `null` turns the entry off.
  final VoidCallback? onRemove;

  /// Plans the recipe; `null` locks "Planen".
  final VoidCallback? onPlan;

  /// Makes the recipe a favorite or ends it; `null` leaves the heart out.
  final VoidCallback? onToggleFavorite;

  /// Opens the recipe editor; `null` leaves "Bearbeiten" out.
  final VoidCallback? onEdit;

  /// Key of "Bearbeiten" in the menu.
  final Key? editKey;

  @override
  Widget build(BuildContext context) {
    const photo = FoodLabelColors.dark;
    const size = Size.square(AppSizes.minTapTarget);
    final l10n = AppLocalizations.of(context)!;
    final backing = photo.paper.withValues(
      alpha: AppGraphit.photoButtonOpacity,
    );
    final buttonStyle = IconButton.styleFrom(
      backgroundColor: backing,
      foregroundColor: photo.ink,
      minimumSize: size,
    );

    return RecipeHeadBarLayout(
      back: IconButton.filled(
        tooltip: MaterialLocalizations.of(context).backButtonTooltip,
        style: buttonStyle,
        onPressed: () => context.pop(),
        icon: const BackButtonIcon(),
      ),
      actions: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.xs,
        children: [
          if (onToggleFavorite case final onToggle?)
            Semantics(
              key: favoriteKey,
              container: true,
              toggled: isFavorite,
              label: l10n.cookbookFavoriteLabel,
              onTap: onToggle,
              excludeSemantics: true,
              child: IconButton.filled(
                style: buttonStyle,
                onPressed: onToggle,
                icon: Icon(
                  isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                ),
              ),
            ),
          Flexible(
            child: FilledButton.icon(
              key: planKey,
              style: FilledButton.styleFrom(
                backgroundColor: backing,
                foregroundColor: photo.ink,
                disabledBackgroundColor: backing,
                disabledForegroundColor: photo.muted,
                minimumSize: size,
                // Narrow, so the word stays beside the heart and "⋯".
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              ),
              onPressed: onPlan,
              icon: const Icon(Icons.event_rounded),
              label: Text(l10n.cookbookRecipePlanAction),
            ),
          ),
          // Its own node: a screen reader reads "Mehr", not "Show menu" as
          // the sign of an [IconButton] would.
          Semantics(
            container: true,
            label: l10n.cookbookRecipeMoreTooltip,
            child: PopupMenuButton<Object?>(
              key: menuKey,
              tooltip: '',
              // The button of the heart, so both look alike.
              style: buttonStyle,
              icon: const Icon(Icons.more_horiz_rounded),
              itemBuilder: (context) => [
                if (onEdit case final onEdit?)
                  PopupMenuItem<Object?>(
                    key: editKey,
                    onTap: onEdit,
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.edit_rounded),
                      title: Text(l10n.recipeEditorEdit),
                    ),
                  ),
                PopupMenuItem<Object?>(
                  key: removeKey,
                  enabled: onRemove != null,
                  onTap: onRemove,
                  child: ListTile(
                    enabled: onRemove != null,
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.delete_outline_rounded),
                    title: Text(l10n.cookbookRemoveAction),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
