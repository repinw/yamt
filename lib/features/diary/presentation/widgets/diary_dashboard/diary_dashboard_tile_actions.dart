import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_dashboard_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_menu_placement.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_menu_shadow.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_menu_title.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_tile.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The menu of the selected tile in edit mode, as a phone's home screen
/// shows it for a widget: a card with the tile's name and its actions (swap
/// the view, settings, stack, hide), and an arrow that points at the tile.
/// The card is translucent and blurs what lies under it. It follows the tile
/// through [link] and stands where [place] puts it. It belongs in an
/// overlay, so that it is drawn over all tiles and takes taps wherever it
/// stands.
class DiaryDashboardTileActions extends StatelessWidget {
  /// Creates the menu of [tile] at [place].
  const new({
    required this.tile,
    required this.link,
    required this.place,
    required this.onStyle,
    required this.onSettings,
    required this.onStack,
    required this.stackLabel,
    required this.onHide,
    required this.onClose,
    required this.covered,
    super.key,
  });

  /// The selected tile.
  final DiaryDashboardTile tile;

  /// Where the tile is.
  final LayerLink link;

  /// Where the menu stands next to the tile.
  final DiaryMenuPlace place;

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

  /// Closes the menu; the tile stays selected.
  final VoidCallback onClose;

  /// Whether a view, sheet or dialog lies over the dashboard: the menu is
  /// then laid out but neither drawn nor hit, so it never stands over them.
  final bool covered;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    Color lifted(double lift) =>
        Color.alphaBlend(colors.ink.withValues(alpha: lift), colors.card);
    final title = lifted(AppDashboard.menuLift)
        .withValues(alpha: AppDashboard.menuOpacity);
    final actions = lifted(AppDashboard.menuActionsLift)
        .withValues(alpha: AppDashboard.menuOpacity);
    // The arrow has no opacity: beside the dimmed tiles a translucent one
    // looked like the menu's own edge. It has the colour of the title row.
    final arrow = Padding(
      padding: EdgeInsets.only(left: place.arrow - AppDashboard.menuArrow),
      child: CustomPaint(
        key: DiaryTileEditKeys.menuArrow,
        size: const Size(2 * AppDashboard.menuArrow, AppDashboard.menuArrow),
        painter: _ArrowPainter(
          color: lifted(AppDashboard.menuLift),
          up: place.below,
        ),
      ),
    );
    final card = ClipRRect(
      borderRadius: BorderRadius.circular(AppDashboard.menuRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: AppDashboard.menuBlur,
          sigmaY: AppDashboard.menuBlur,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            // The title row spans the card: its "x" stands at the card's end.
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ColoredBox(
                color: title,
                child: DiaryDashboardMenuTitle(
                  title: tile.label(l10n),
                  onClose: onClose,
                ),
              ),
              ColoredBox(
                color: actions,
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
      ),
    );
    final below = place.below;
    return Positioned(
      left: 0,
      top: 0,
      child: CompositedTransformFollower(
        link: link,
        showWhenUnlinked: false,
        targetAnchor: below ? Alignment.bottomLeft : Alignment.topLeft,
        followerAnchor: below ? Alignment.topLeft : Alignment.bottomLeft,
        offset: Offset(
          place.dx,
          (below ? diaryMenuDistance : -diaryMenuDistance) + place.shift,
        ),
        // The menu keeps its size while it is covered, so it stands in its
        // place again when the view or sheet closes.
        child: Visibility(
          visible: !covered,
          maintainState: true,
          maintainAnimation: true,
          maintainSize: true,
          child: SizedBox(
            width: place.width,
            child: Column(
              key: DiaryTileEditKeys.menu,
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: below
                  ? [arrow, DiaryDashboardMenuShadow(child: card)]
                  : [DiaryDashboardMenuShadow(child: card), arrow],
            ),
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
        child: AppInkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppDashboard.menuActionMinHeight,
            ),
            child: Padding(
              // The side padding keeps the labels of two actions apart.
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.tight,
                vertical: AppSpacing.tight,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: AppSpacing.tight,
                children: [
                  Icon(icon, size: AppDashboard.menuIcon, color: color),
                  // The label shrinks as a whole, so a long one never runs into
                  // its neighbour's.
                  ExcludeSemantics(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        maxLines: 1,
                        style: Theme.of(context).textTheme.labelSmall
                            ?.copyWith(color: color),
                      ),
                    ),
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

/// The menu's arrow, a triangle that points up or down at the tile.
class _ArrowPainter extends CustomPainter {
  const new({required this.color, required this.up});

  final Color color;
  final bool up;

  @override
  void paint(Canvas canvas, Size size) {
    final tip = up ? 0.0 : size.height;
    final base = up ? size.height : 0.0;
    canvas.drawPath(
      Path()
        ..moveTo(0, base)
        ..lineTo(size.width / 2, tip)
        ..lineTo(size.width, base)
        ..close(),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_ArrowPainter old) => old.color != color || old.up != up;
}
