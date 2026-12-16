import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_dashboard_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_tile.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The action bar of the selected tile in edit mode. It hangs on the tile's
/// bottom edge, half outside, so it covers none of the tile's content:
/// swap the view, the tile's settings, and last, hide.
class DiaryDashboardTileActions extends StatelessWidget {
  /// Creates the bar of [tile], following [link].
  const new({
    required this.tile,
    required this.link,
    required this.compact,
    required this.onStyle,
    required this.onSettings,
    required this.onHide,
    super.key,
  });

  /// The selected tile.
  final DiaryDashboardTile tile;

  /// Where the tile is.
  final LayerLink link;

  /// Whether the tile is too narrow for words; then icons only.
  final bool compact;

  /// Opens the view to swap the tile's look; null when it has one look.
  final VoidCallback? onStyle;

  /// Opens the tile's own settings; null when it has none.
  final VoidCallback? onSettings;

  /// Hides the tile.
  final VoidCallback onHide;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    // A tile that resizes keeps its bottom end corner free for the grip,
    // so its bar hangs at the start; `left` is the side the bar sits on.
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final left = (tile.sizes.length > 1) != rtl;
    final actions = [
      if (onStyle != null)
        _Action(
          key: DiaryDashboardKeys.menu(tile.id),
          icon: Icons.swap_horiz_rounded,
          label: l10n.diaryDashboardModesLabel,
          compact: compact,
          onTap: onStyle!,
        ),
      if (onSettings != null)
        _Action(
          key: DiaryDashboardKeys.settings(tile.id),
          icon: Icons.tune_rounded,
          label: l10n.homeSettings,
          compact: compact,
          onTap: onSettings!,
        ),
      _Action(
        key: DiaryDashboardKeys.hideTile(tile.id),
        icon: Icons.visibility_off_rounded,
        label: l10n.diaryDashboardHideTile,
        compact: compact,
        onTap: onHide,
      ),
    ];
    return Positioned(
      left: 0,
      top: 0,
      child: CompositedTransformFollower(
        link: link,
        showWhenUnlinked: false,
        targetAnchor: left ? Alignment.bottomLeft : Alignment.bottomRight,
        // A quarter of the bar lies on the tile, the rest hangs below it.
        followerAnchor: Alignment(left ? -1 : 1, -0.5),
        offset: Offset(
          left ? AppDashboard.actionBarInset : -AppDashboard.actionBarInset,
          0,
        ),
        child: Material(
          color: colors.ink,
          elevation: AppSpacing.xs,
          shape: const StadiumBorder(),
          clipBehavior: Clip.antiAlias,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (index, action) in actions.indexed) ...[
                if (index > 0)
                  SizedBox(
                    width: 1,
                    height: AppDashboard.actionBarIcon,
                    child: ColoredBox(color: colors.muted),
                  ),
                action,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.compact,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String label;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = FoodLabelColors.of(context).paper;
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          height: AppDashboard.actionBarHeight,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: AppSpacing.xs,
              children: [
                Icon(icon, size: AppDashboard.actionBarIcon, color: color),
                if (!compact)
                  ExcludeSemantics(
                    child: Text(
                      label,
                      style: Theme.of(context).textTheme.labelLarge
                          ?.copyWith(color: color),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The line under the edit bar that says what a tap and a hold do, until
/// the user tapped a tile once.
class DiaryDashboardEditHint extends StatelessWidget {
  /// Creates the hint.
  const new({super.key});

  /// Whether the user has tapped a tile in this run of the app.
  static bool seen = false;

  @override
  Widget build(BuildContext context) => Text(
    AppLocalizations.of(context)!.diaryDashboardEditHint,
    textAlign: TextAlign.center,
    style: Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: FoodLabelColors.of(context).muted),
  );
}
