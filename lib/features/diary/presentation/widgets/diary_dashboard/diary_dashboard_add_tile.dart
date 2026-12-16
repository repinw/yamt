import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_dashboard_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_add_sheet.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_dim.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_tile.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The empty tile at the end of the dashboard in edit mode: a tap opens the
/// list of hidden tiles, and the picked tile lands here. The tile that was
/// picked pushes it down, so it scrolls itself back into view.
class DiaryDashboardAddTile extends StatelessWidget {
  /// Creates the tile that lists the hidden ones of [tiles].
  const new({required this.tiles, this.dimmed = false, super.key});

  /// The tiles the dashboard offers.
  final List<DiaryDashboardTile> tiles;

  /// Whether a dim layer lies over the tile, because a tile menu is open.
  final bool dimmed;

  Future<void> _open(BuildContext context) async {
    await showDiaryDashboardAddSheet(context, tiles);
    if (!context.mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted) return;
      Scrollable.ensureVisible(
        context,
        alignment: AppDashboard.addTileScrollAlignment,
        duration: AppDashboard.reflow,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    return Semantics(
      button: true,
      label: AppLocalizations.of(context)!.diaryDashboardAddTile,
      child: GestureDetector(
        key: DiaryTileEditKeys.plusTile,
        behavior: HitTestBehavior.opaque,
        onTap: () => unawaited(_open(context)),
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
            child: Stack(
              fit: StackFit.expand,
              children: [
                Icon(
                  Icons.add_rounded,
                  size: AppDashboard.menuIcon,
                  color: colors.ink,
                ),
                if (dimmed) const DiaryDashboardDim(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
