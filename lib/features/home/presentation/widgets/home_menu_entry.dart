import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';

/// One destination in the home side menu: an icon tile and a label.
class HomeMenuEntry extends StatelessWidget {
  /// Creates a menu entry.
  const new({
    required this.label,
    required this.onTap,
    this.icon,
    this.symbol,
    this.badge,
    super.key,
  }) : assert(icon != null || symbol != null, 'Needs an icon or a symbol.');

  /// Icon in the tile.
  final IconData? icon;

  /// Drawn symbol in the tile, sized and colored by the icon theme, used
  /// instead of [icon].
  final Widget? symbol;

  /// Name of the destination.
  final String label;

  /// Stands after the label, such as a point for news.
  final Widget? badge;

  /// Opens the destination.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return AppInkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.minTapTarget),
        child: Row(
          children: [
            Container(
              width: AppSizes.homeMenuIconTile,
              height: AppSizes.homeMenuIconTile,
              decoration: BoxDecoration(
                color: colors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: IconTheme.merge(
                data: const IconThemeData(size: AppSizes.homeMenuIcon),
                child: symbol ?? Icon(icon),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Flexible(child: Text(label, style: theme.textTheme.titleSmall)),
            if (badge case final badge?) ...[
              const SizedBox(width: AppSpacing.xs),
              badge,
            ],
          ],
        ),
      ),
    );
  }
}
