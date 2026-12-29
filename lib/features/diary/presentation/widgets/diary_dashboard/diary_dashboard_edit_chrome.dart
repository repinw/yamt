import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_dashboard_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_layout_background.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_dashboard_layout_controller.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_dim.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_frame.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_tile.dart';

/// The outline of a tile in edit mode, and the frame of the selected one.
/// A tile whose content runs to its edge, the food list in "Liste" or a tile
/// without background, gets its outline and frame outside its box, left and
/// right far enough for a clear gap to the content (D34, D38). A tile that
/// draws a card of its own keeps them on its box.
class DiaryDashboardEditChrome extends ConsumerWidget {
  /// Creates the chrome around [child].
  const new({
    required this.wide,
    required this.day,
    required this.tile,
    required this.mode,
    required this.selected,
    required this.dimmed,
    required this.resizable,
    required this.child,
    super.key,
  });

  /// Whether the tile spans the grid.
  final bool wide;

  /// Normalized diary day.
  final DateTime day;

  /// The tile in front.
  final DiaryDashboardTile tile;

  /// The display mode of [tile].
  final String mode;

  /// Whether the tile has the frame of the selected one.
  final bool selected;

  /// Whether a dim layer lies over the tile.
  final bool dimmed;

  /// Whether the frame shows its resize corners.
  final bool resizable;

  /// The tile.
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = FoodLabelColors.of(context);
    final background = ref.watch(
      diaryDashboardLayoutControllerProvider.select(
        (layout) => layout.hasBackground(tile.id),
      ),
    );
    final edgeToEdge =
        !(tile.hasBackground && background) && !tile.drawsCard(mode);
    final reach = edgeToEdge ? AppDashboard.editOutlineReach : 0.0;
    final sideReach = edgeToEdge ? AppDashboard.editOutlineSideReach : 0.0;
    final frameSide = edgeToEdge
        ? AppDashboard.editFrameSideReach
        : AppDashboard.frameGap;
    return Stack(
      fit: wide ? StackFit.loose : StackFit.expand,
      clipBehavior: Clip.none,
      children: [
        child,
        Positioned(
          left: -sideReach,
          top: -reach,
          right: -sideReach,
          bottom: -reach,
          child: IgnorePointer(
            child: DecoratedBox(
              key: DiaryTileEditKeys.outline,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(
                  AppDashboard.tileRadius + sideReach,
                ),
                border: Border.all(
                  color: colors.rule,
                  width: AppDashboard.editOutline,
                ),
              ),
            ),
          ),
        ),
        if (dimmed)
          Positioned.fill(
            child: DiaryDashboardDim(
              buttonOnEdge: tile.buttonOnEdge?.call(ref, day) ?? false,
            ),
          ),
        if (selected)
          Positioned(
            left: -frameSide,
            top: -AppDashboard.frameGap,
            right: -frameSide,
            bottom: -AppDashboard.frameGap,
            child: IgnorePointer(
              child: DiaryDashboardFrame(color: colors.ink, corners: resizable),
            ),
          ),
      ],
    );
  }
}
