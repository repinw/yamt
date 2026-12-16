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
/// the view, settings, stack, hide), and an arrow that points at the tile.
/// It sits below the tile.
class DiaryDashboardTileActions extends StatelessWidget {
  /// Creates the menu of [tile], following [link].
  const new({
    required this.tile,
    required this.link,
    required this.tileLeft,
    required this.tileWidth,
    required this.boardWidth,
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
        key: DiaryTileEditKeys.menuArrow,
        size: const Size(2 * AppDashboard.menuArrow, AppDashboard.menuArrow),
        painter: _ArrowPainter(color: surface),
      ),
    );
    const distance = AppDashboard.frameGap + AppDashboard.menuGap;
    return Positioned(
      left: 0,
      top: 0,
      child: CompositedTransformFollower(
        link: link,
        showWhenUnlinked: false,
        targetAnchor: Alignment.bottomLeft,
        offset: Offset(left - tileLeft, distance),
        child: SizedBox(
          width: width,
          child: Column(
            key: DiaryTileEditKeys.menu,
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              arrow,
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
                          style: Theme.of(context).textTheme.titleSmall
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
                              key: DiaryTileEditKeys.menuView,
                              icon: Icons.swap_horiz_rounded,
                              label: l10n.diaryDashboardModesLabel,
                              onTap: onStyle!,
                            ),
                          if (onSettings != null)
                            _Action(
                              key: DiaryTileEditKeys.menuSettings,
                              icon: Icons.settings_rounded,
                              label: l10n.homeSettings,
                              onTap: onSettings!,
                            ),
                          if (onStack != null)
                            _Action(
                              key: DiaryTileEditKeys.menuStack,
                              icon: Icons.add_box_rounded,
                              label: stackLabel,
                              onTap: onStack!,
                            ),
                          _Action(
                            key: DiaryTileEditKeys.menuHide,
                            icon: Icons.visibility_off_rounded,
                            label: l10n.diaryDashboardHideTile,
                            onTap: onHide,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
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

/// The menu's arrow, a triangle that points up at the tile.
class _ArrowPainter extends CustomPainter {
  const new({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      Path()
        ..moveTo(0, size.height)
        ..lineTo(size.width / 2, 0)
        ..lineTo(size.width, size.height)
        ..close(),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_ArrowPainter old) => old.color != color;
}
