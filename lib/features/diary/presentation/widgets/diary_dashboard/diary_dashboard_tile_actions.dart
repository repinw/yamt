import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_dashboard_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_tile.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The menu of the selected tile in edit mode, as a phone's home screen
/// shows it for a widget: a card with the tile's name and its actions (swap
/// the view, settings, hide), and an arrow that points at the tile. It sits
/// above the tile, or below the first tiles of the page.
class DiaryDashboardTileActions extends StatelessWidget {
  /// Creates the menu of [tile], following [link].
  const new({
    required this.tile,
    required this.link,
    required this.tileLeft,
    required this.tileWidth,
    required this.boardWidth,
    required this.below,
    required this.onStyle,
    required this.onSettings,
    required this.onStack,
    required this.stackLabel,
    required this.onHide,
    super.key,
  });

  /// The selected tile.
  final DiaryDashboardTile tile;

  /// Where the tile is.
  final LayerLink link;

  /// Distance of the tile from the dashboard's left edge.
  final double tileLeft;

  /// Width of the tile.
  final double tileWidth;

  /// Width of the dashboard, which the menu stays inside.
  final double boardWidth;

  /// Whether the menu sits below the tile, not above it.
  final bool below;

  /// Opens the view to swap the tile's look; null when it has one look.
  final VoidCallback? onStyle;

  /// Opens the tile's own settings; null when it has none.
  final VoidCallback? onSettings;

  /// Opens the list of tiles to lay on this one; null when the tile cannot
  /// carry a stack.
  final VoidCallback? onStack;

  /// Label of the stack action.
  final String stackLabel;

  /// Hides the tile.
  final VoidCallback onHide;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final surface = Color.alphaBlend(
      colors.ink.withValues(alpha: AppDashboard.menuLift),
      colors.card,
    );
    final width = math.min(AppDashboard.menuWidth, boardWidth);
    final center = tileLeft + tileWidth / 2;
    final left = (center - width / 2).clamp(0.0, boardWidth - width);
    const edge = AppDashboard.menuRadius + AppDashboard.menuArrow;
    final arrowAt = (center - left).clamp(edge, width - edge);
    final arrow = Padding(
      padding: EdgeInsets.only(left: arrowAt - AppDashboard.menuArrow),
      child: CustomPaint(
        size: const Size(2 * AppDashboard.menuArrow, AppDashboard.menuArrow),
        painter: _ArrowPainter(color: surface, up: below),
      ),
    );
    const distance = AppDashboard.frameGap + AppDashboard.menuGap;
    return Positioned(
      left: 0,
      top: 0,
      child: CompositedTransformFollower(
        link: link,
        showWhenUnlinked: false,
        targetAnchor: below ? Alignment.bottomLeft : Alignment.topLeft,
        followerAnchor: below ? Alignment.topLeft : Alignment.bottomLeft,
        offset: Offset(left - tileLeft, below ? distance : -distance),
        child: SizedBox(
          width: width,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (below) arrow,
              Material(
                color: surface,
                elevation: AppSpacing.xs,
                borderRadius: BorderRadius.circular(AppDashboard.menuRadius),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: AppDashboard.menuTitleHeight,
                      child: Center(
                        child: Text(
                          tile.label(l10n),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(color: colors.ink),
                        ),
                      ),
                    ),
                    ColoredBox(
                      color: colors.card,
                      child: Row(
                        children: [
                          if (onStyle != null)
                            _Action(
                              key: DiaryDashboardKeys.menu(tile.id),
                              icon: Icons.swap_horiz_rounded,
                              label: l10n.diaryDashboardModesLabel,
                              onTap: onStyle!,
                            ),
                          if (onSettings != null)
                            _Action(
                              key: DiaryDashboardKeys.settings(tile.id),
                              icon: Icons.settings_outlined,
                              label: l10n.homeSettings,
                              onTap: onSettings!,
                            ),
                          if (onStack != null)
                            _Action(
                              icon: Icons.add_box_outlined,
                              label: stackLabel,
                              onTap: onStack!,
                            ),
                          _Action(
                            key: DiaryDashboardKeys.hideTile(tile.id),
                            icon: Icons.visibility_off_outlined,
                            label: l10n.diaryDashboardHideTile,
                            onTap: onHide,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (!below) arrow,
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
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = FoodLabelColors.of(context).ink;
    return Expanded(
      child: Semantics(
        button: true,
        label: label,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: AppDashboard.menuActionHeight,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: AppSpacing.tight,
              children: [
                Icon(icon, size: AppDashboard.menuIcon, color: color),
                ExcludeSemantics(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelMedium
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

/// The menu's arrow, a triangle that points up or down at the tile.
class _ArrowPainter extends CustomPainter {
  const new({required this.color, required this.up});

  final Color color;
  final bool up;

  @override
  void paint(Canvas canvas, Size size) {
    final base = up ? size.height : 0.0;
    canvas.drawPath(
      Path()
        ..moveTo(0, base)
        ..lineTo(size.width / 2, size.height - base)
        ..lineTo(size.width, base)
        ..close(),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_ArrowPainter old) => old.color != color || old.up != up;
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

/// The empty tile at the end of the dashboard in edit mode: a tap opens the
/// list of hidden tiles, and the picked tile lands here.
class DiaryDashboardAddTile extends StatelessWidget {
  /// Creates the tile.
  const new({required this.onTap, super.key});

  /// Opens the list of hidden tiles.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    return Semantics(
      button: true,
      label: AppLocalizations.of(context)!.diaryDashboardAddTile,
      child: GestureDetector(
        key: DiaryDashboardKeys.add,
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppDashboard.tileRadius),
            border: Border.all(
              color: colors.rule,
              width: AppDashboard.editOutline,
            ),
          ),
          child: SizedBox(
            height: AppDashboard.addTileHeight,
            child: Icon(
              Icons.add_rounded,
              size: AppDashboard.menuIcon,
              color: colors.ink,
            ),
          ),
        ),
      ),
    );
  }
}
