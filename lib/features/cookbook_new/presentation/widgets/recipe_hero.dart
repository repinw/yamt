import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/cookbook_meal_picture.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The photo at the top of the recipe page: its source and name over the lower
/// edge, the back button at the left, and the menu "⋯" with "Bearbeiten" and
/// "Entfernen" at the right. Text over a photo needs the dark palette in both
/// themes, so the plain background under a missing photo is dark too; without a
/// picture it is only as tall as its text and buttons.
class RecipeHero extends StatelessWidget {
  /// Creates the header of [recipe].
  const new({
    required this.recipe,
    required this.onRemove,
    this.onEdit,
    this.editKey,
    super.key,
  });

  /// Key of the photo with everything on it.
  static const heroKey = ValueKey<String>('recipe-hero');

  /// Key of the menu "⋯".
  static const menuKey = ValueKey<String>('recipe-menu');

  /// Key of "Entfernen" in the menu.
  static const removeKey = ValueKey<String>('recipe-remove');

  /// The recipe.
  final PreparedMeal recipe;

  /// Removes the recipe from the Kochbuch; `null` turns the entry off.
  final VoidCallback? onRemove;

  /// Opens the recipe editor; `null` leaves "Bearbeiten" out.
  final VoidCallback? onEdit;

  /// Key of "Bearbeiten" in the menu.
  final Key? editKey;

  @override
  Widget build(BuildContext context) {
    const photo = FoodLabelColors.dark;
    final l10n = AppLocalizations.of(context)!;
    final buttonStyle = IconButton.styleFrom(
      backgroundColor: photo.paper.withValues(
        alpha: AppGraphit.photoButtonOpacity,
      ),
      foregroundColor: photo.ink,
    );
    final top = MediaQuery.paddingOf(context).top;
    final hasPicture =
        recipe.imageAssetId != null ||
        (recipe.imageUrl?.isNotEmpty ?? false) ||
        recipe.components.any((component) => component.imageUrl != null);
    // The photo is at least the hero height and grows with a long name or
    // large text; the name stays below the back button.
    return ConstrainedBox(
      key: heroKey,
      constraints: BoxConstraints(
        minHeight: hasPicture ? AppGraphit.recipeHeroHeight + top : 0,
      ),
      child: Stack(
        alignment: AlignmentDirectional.bottomStart,
        children: [
          // The name stands large on the picture, so no initial under it.
          Positioned.fill(
            child: CookbookMealPicture(
              meal: recipe,
              showInitial: false,
              background: photo.card,
              borderRadius: BorderRadius.zero,
            ),
          ),
          Padding(
            padding: EdgeInsets.only(
              top: top + AppSpacing.xs * 2 + kMinInteractiveDimension,
            ),
            child: _Caption(recipe: recipe, isOnPicture: hasPicture),
          ),
          Positioned(
            top: top + AppSpacing.xs,
            left: AppSpacing.xs,
            child: IconButton.filled(
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              style: buttonStyle,
              onPressed: () => context.pop(),
              icon: const BackButtonIcon(),
            ),
          ),
          Positioned(
            top: top + AppSpacing.xs,
            right: AppSpacing.xs,
            child: PopupMenuButton<Object?>(
              key: menuKey,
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

// The source and the name of the recipe on the lower edge of the photo.
class _Caption extends StatelessWidget {
  const new({required this.recipe, required this.isOnPicture});

  final PreparedMeal recipe;
  final bool isOnPicture;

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
          Text(
            recipe.name,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: textTheme.headlineMedium?.copyWith(color: photo.ink),
          ),
        ],
      ),
    );
    if (!isOnPicture) {
      return SizedBox(width: double.infinity, child: text);
    }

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
          child: const SizedBox(height: AppGraphit.photoShadeFadeHeight),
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
