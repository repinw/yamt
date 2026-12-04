import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_food_label_constants.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/features/cookbook_new/domain/cookbook_overview.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cookbook_template_tile.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Horizontal strip "Ohne Rezept": the tile that starts free cooking, the tile
/// that combines a new Vorlage from the Vorrat, and the saved Vorlagen.
class CookbookTemplateStrip extends StatelessWidget {
  /// Creates the strip.
  const new({
    required this.templates,
    required this.horizontalPadding,
    required this.onFreeCooking,
    required this.onCreate,
    required this.onOpen,
    required this.onRemove,
    required this.onPlan,
    super.key,
  });

  /// Key of the tile that starts free cooking.
  static const freeCookingKey = ValueKey<String>('cookbook-free-cooking');

  /// Key of the tile that combines a new Vorlage.
  static const createKey = ValueKey<String>('cookbook-new-template');

  /// The Vorlagen with their stock flags.
  final List<CookbookEntry> templates;

  /// Space before the first and after the last tile.
  final double horizontalPadding;

  /// Starts free cooking.
  final VoidCallback onFreeCooking;

  /// Starts combining a new Vorlage from the Vorrat.
  final VoidCallback onCreate;

  /// Opens a Vorlage.
  final ValueChanged<CookbookEntry> onOpen;

  /// Removes a Vorlage.
  final ValueChanged<CookbookEntry> onRemove;

  /// Plans one portion of an entry for a day.
  final ValueChanged<CookbookEntry> onPlan;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.sm,
          children: [
            _StartTile(
              key: freeCookingKey,
              icon: Icons.mic_rounded,
              title: l10n.cookbookFreeCookingAction,
              caption: l10n.cookbookFreeCookingLine,
              onTap: onFreeCooking,
            ),
            _StartTile(
              key: createKey,
              icon: Icons.add_rounded,
              title: l10n.cookbookNewTemplateTitle,
              caption: l10n.cookbookNewTemplateCaption,
              onTap: onCreate,
            ),
            for (final entry in templates)
              CookbookTemplateTile(
                key: CookbookTemplateTile.tileKey(entry.meal.id),
                entry: entry,
                onOpen: () => onOpen(entry),
                onRemove: () => onRemove(entry),
                onPlan: () => onPlan(entry),
              ),
          ],
        ),
      ),
    );
  }
}

/// A framed tile at the start of the strip: a round icon, a title, and one
/// line under it.
class _StartTile extends StatelessWidget {
  const new({
    required this.icon,
    required this.title,
    required this.caption,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String title;
  final String caption;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(AppRadius.md);

    return ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: AppGraphit.stripTileMinHeight,
      ),
      child: SizedBox(
        width: AppGraphit.stripStartTileWidth,
        child: AppInkWell(
          onTap: onTap,
          borderRadius: radius,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: colors.muted,
                width: AppFoodLabel.chipOutline,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: AppSpacing.xs,
                children: [
                  CircleAvatar(
                    backgroundColor: colors.tile,
                    foregroundColor: colors.ink,
                    child: Icon(icon),
                  ),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: textTheme.titleSmall?.copyWith(
                      color: colors.ink,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    caption,
                    textAlign: TextAlign.center,
                    style: textTheme.labelSmall?.copyWith(color: colors.muted),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
